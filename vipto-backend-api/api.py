"""
FastAPI Production REST Service for Vipto Multi-Product Image Processing & Vision Cataloging.

Run locally or on any free host (Render, Railway, Hugging Face):
    python api.py
    # or
    uvicorn api:app --host 0.0.0.0 --port 8000
"""

import io
import json
import zipfile
import base64
import logging
from pathlib import Path
from PIL import Image

from typing import Optional
from fastapi import FastAPI, UploadFile, File, Form, Response, Query
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import uvicorn

from src.image_pipeline import ViptoProductPipeline
from src.storage_service import upload_product_image_to_cloud, save_product_to_firestore

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(name)s: %(message)s")
logger = logging.getLogger("vipto-rest-api")

app = FastAPI(
    title="Vipto 10/10 Studio Catalog API",
    description="Lightweight sub-2-second API to detect, separate, crop, straighten, ground with studio contact shadows, and extract 5-key vision catalog metadata for multiple products in a photo.",
    version="2.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

import gc
import threading

pipeline = ViptoProductPipeline(
    target_size=(1000, 1000),
    padding_pct=0.10,
    min_angle_threshold=0.5,
    crop_margin=5,
    sharpen=True,
    contrast_correction=True,
    vibrancy_boost=0.06,
    noise_reduction=False,
    include_contact_shadow=True,
    shadow_opacity=0.25,
    decontaminate_edges=True,
    min_product_area_pct=0.002,
    matting_model="u2netp",
    max_workers=2
)


@app.on_event("startup")
def startup_warmup():
    def _warmup():
        try:
            logger.info("Pre-warming lightweight AI models on startup...")
            from src.background_removal import get_rembg_session
            get_rembg_session("u2netp")
            from src.detection import _get_ai_detector
            _get_ai_detector()
            logger.info("AI models pre-warmed successfully!")
        except Exception as e:
            logger.warning("Startup pre-warmup warning: %s", e)

    threading.Thread(target=_warmup, daemon=True).start()


@app.get("/health")
def health():
    return {
        "status": "healthy",
        "service": "vipto-backend-api",
        "version": "2.0.0",
        "matting_model": "u2netp"
    }


@app.post("/upload-multi")
@app.post("/upload")
@app.post("/process/firestore")
@app.post("/process/multi")
async def upload_multi_product_endpoint(
    file: UploadFile = File(...),
    shop_id: Optional[str] = Form(None),
    shop_phone: Optional[str] = Form(None),
    seller_id: Optional[str] = Form(None),
    price: str = Form("0"),
    quantity: int = Form(1),
    save_to_firestore: bool = Form(True),
    include_shadow: bool = Form(True)
):
    """
    Production Multi-Product Upload & Auto-Cataloging Endpoint:
    1. Accepts an uploaded image containing any number of products (1, 2, 5, 10+).
    2. Detects, separates, crops, straightens, enhances, and grounds with pure white (#FFFFFF) background.
    3. Generates 5-key structured e-commerce catalog metadata per product via Gemini Vision.
    4. Automatically uploads each separated product image to Cloudinary CDN.
    5. Creates individual product documents in Firestore ('products' collection) with exact 1:1 image-to-metadata mapping.
    6. Returns structured JSON with all created products and URLs.
    """
    content = await file.read()
    try:
        pil_img = Image.open(io.BytesIO(content)).convert("RGB")
    except Exception as e:
        return JSONResponse(status_code=400, content={"error": f"Invalid image file: {e}"})

    effective_shop_id = (shop_id or shop_phone or seller_id or "vipto_store").strip()

    products = pipeline.process_image(pil_img)

    if not products:
        return JSONResponse(status_code=422, content={"error": "No products detected in the image."})

    processed_products = []

    for prod in products:
        p_idx = prod["product_index"]
        img_bytes = prod["image_bytes"]
        metadata = prod["metadata"]
        tech_meta = prod["technical_metadata"]

        # 1. Upload to Cloud Storage (Cloudinary)
        cdn_url = upload_product_image_to_cloud(img_bytes)

        # 2. Store in Firestore if requested
        doc_record = {}
        if save_to_firestore and effective_shop_id:
            doc_record = save_product_to_firestore(
                shop_id=effective_shop_id,
                image_url=cdn_url,
                metadata=metadata,
                price=price,
                quantity=quantity
            )

        product_id = doc_record.get("id") or f"prod_{p_idx}"

        processed_products.append({
            "product_index": p_idx,
            "id": product_id,
            "shopId": effective_shop_id,
            "name": metadata.get("name", "Product"),
            "category": metadata.get("category", "General Store"),
            "color": metadata.get("color", "Multi-color"),
            "description": metadata.get("description", ""),
            "tags": metadata.get("tags", []),
            "price": price,
            "quantity": quantity,
            "imageUrl": cdn_url,
            "imageUrls": [cdn_url] if cdn_url else [],
            "inStock": True,
            "stockStatus": "in_stock",
            "technical_details": tech_meta,
            "created_in_firestore": doc_record.get("created_in_firestore", False)
        })

    gc.collect()

    return JSONResponse(content={
        "status": "SUCCESS",
        "product_count": len(processed_products),
        "shop_id": effective_shop_id,
        "products": processed_products
    })


@app.post("/process")
async def process_image_endpoint(
    file: UploadFile = File(...),
    include_shadow: bool = Query(True, description="Add ground contact shadow")
):
    """
    Smart endpoint:
    - If 1 product detected -> returns PNG with metadata in response headers.
    - If multiple products detected -> returns ZIP archive with all PNGs + metadata.json.
    """
    content = await file.read()
    try:
        pil_img = Image.open(io.BytesIO(content)).convert("RGB")
    except Exception as e:
        return JSONResponse(status_code=400, content={"error": f"Invalid image file: {e}"})

    products = pipeline.process_image(pil_img)

    if not products:
        return JSONResponse(status_code=422, content={"error": "No products detected in the image."})

    if len(products) == 1:
        prod = products[0]
        return Response(
            content=prod["image_bytes"],
            media_type="image/png",
            headers={
                "X-Product-Count": "1",
                "X-Product-Name": str(prod["metadata"].get("name")),
                "X-Product-Category": str(prod["metadata"].get("category")),
                "X-Product-Color": str(prod["metadata"].get("color")),
                "X-Rotation-Angle": str(prod["technical_metadata"].get("rotation_angle_deg", 0)),
                "Access-Control-Expose-Headers": "X-Product-Count, X-Product-Name, X-Product-Category, X-Product-Color, X-Rotation-Angle"
            }
        )

    zip_buffer = io.BytesIO()
    meta_list = []
    with zipfile.ZipFile(zip_buffer, "w", zipfile.ZIP_DEFLATED) as zf:
        for p in products:
            idx = p["product_index"]
            zf.writestr(f"product_{idx}.png", p["image_bytes"])
            meta_list.append({
                "product_index": idx,
                "metadata": p["metadata"],
                "technical_details": p["technical_metadata"]
            })

        zf.writestr("metadata.json", json.dumps({"product_count": len(products), "products": meta_list}, indent=2))

    return Response(
        content=zip_buffer.getvalue(),
        media_type="application/zip",
        headers={
            "Content-Disposition": 'attachment; filename="vipto_catalog_products.zip"',
            "X-Product-Count": str(len(products)),
            "Access-Control-Expose-Headers": "X-Product-Count"
        }
    )


@app.post("/process/json")
async def process_image_json(
    file: UploadFile = File(...)
):
    """
    JSON endpoint: Returns base64-encoded PNGs and 5-key metadata for all detected products in a single JSON payload.
    """
    content = await file.read()
    try:
        pil_img = Image.open(io.BytesIO(content)).convert("RGB")
    except Exception as e:
        return JSONResponse(status_code=400, content={"error": f"Invalid image file: {e}"})

    products = pipeline.process_image(pil_img)

    payload = {
        "status": "SUCCESS",
        "product_count": len(products),
        "products": []
    }

    for p in products:
        b64_str = base64.b64encode(p["image_bytes"]).decode("utf-8")
        payload["products"].append({
            "product_index": p["product_index"],
            "metadata": p["metadata"],
            "technical_details": p["technical_metadata"],
            "image_base64": f"data:image/png;base64,{b64_str}"
        })

    return JSONResponse(content=payload)


@app.post("/process/zip")
async def process_image_zip(
    file: UploadFile = File(...)
):
    """
    ZIP endpoint: Always returns a ZIP archive containing all separated product PNGs + metadata.json.
    """
    content = await file.read()
    try:
        pil_img = Image.open(io.BytesIO(content)).convert("RGB")
    except Exception as e:
        return JSONResponse(status_code=400, content={"error": f"Invalid image file: {e}"})

    products = pipeline.process_image(pil_img)

    zip_buffer = io.BytesIO()
    meta_list = []
    with zipfile.ZipFile(zip_buffer, "w", zipfile.ZIP_DEFLATED) as zf:
        for p in products:
            idx = p["product_index"]
            zf.writestr(f"product_{idx}.png", p["image_bytes"])
            meta_list.append({
                "product_index": idx,
                "metadata": p["metadata"],
                "technical_details": p["technical_metadata"]
            })

        zf.writestr("metadata.json", json.dumps({"product_count": len(products), "products": meta_list}, indent=2))

    return Response(
        content=zip_buffer.getvalue(),
        media_type="application/zip",
        headers={
            "Content-Disposition": 'attachment; filename="vipto_catalog_products.zip"',
            "X-Product-Count": str(len(products)),
            "Access-Control-Expose-Headers": "X-Product-Count"
        }
    )


if __name__ == "__main__":
    uvicorn.run("api:app", host="0.0.0.0", port=8000, reload=False)
