"""
Storage and Firestore Service for Vipto Backend API.

Handles:
- Automatic image uploading to Cloudinary (folder: vipto_products)
- Cloud Storage fallback
- Direct Firestore product record creation and document mapping (vipto-india)
"""

import os
import io
import json
import logging
import uuid
from datetime import datetime
from typing import Optional, Dict, Any, List
import requests

logger = logging.getLogger(__name__)

CLOUDINARY_CLOUD_NAME = os.environ.get("CLOUDINARY_CLOUD_NAME", "drs7pgm8v")
CLOUDINARY_UPLOAD_PRESET = os.environ.get("CLOUDINARY_UPLOAD_PRESET", "vipto_upload")
CLOUDINARY_FOLDER = os.environ.get("CLOUDINARY_FOLDER", "vipto_products")
FIREBASE_PROJECT_ID = os.environ.get("FIREBASE_PROJECT_ID", "vipto-india")


def upload_product_image_to_cloud(
    image_bytes: bytes,
    filename: Optional[str] = None
) -> str:
    """
    Uploads processed product PNG bytes to Cloudinary CDN and returns the secure URL.
    """
    if not filename:
        filename = f"prod_{uuid.uuid4().hex[:12]}.png"

    try:
        url = f"https://api.cloudinary.com/v1_1/{CLOUDINARY_CLOUD_NAME}/image/upload"
        data = {
            "upload_preset": CLOUDINARY_UPLOAD_PRESET,
            "folder": CLOUDINARY_FOLDER
        }
        files = {
            "file": (filename, image_bytes, "image/png")
        }

        resp = requests.post(url, data=data, files=files, timeout=35)
        if resp.status_code == 200:
            result = resp.json()
            secure_url = result.get("secure_url") or result.get("url")
            if secure_url:
                logger.info("Successfully uploaded image to Cloudinary: %s", secure_url)
                return str(secure_url)

        logger.warning("Cloudinary upload returned status %d: %s", resp.status_code, resp.text)
    except Exception as e:
        logger.error("Cloudinary upload failed: %s", e)

    return ""


def save_product_to_firestore(
    shop_id: str,
    image_url: str,
    metadata: Dict[str, Any],
    price: str = "0",
    quantity: int = 1,
    project_id: str = FIREBASE_PROJECT_ID
) -> Dict[str, Any]:
    """
    Creates a new product document in Firestore 'products' collection.
    Matches the schema expected by Vipto Seller, Buyer, and Admin apps.
    """
    now_iso = datetime.utcnow().isoformat() + "Z"
    clean_shop_id = str(shop_id).strip()

    name = str(metadata.get("name", "New Product")).strip()
    category = str(metadata.get("category", "General Store")).strip()
    color = str(metadata.get("color", "Multi-color")).strip()
    description = str(metadata.get("description", "")).strip()
    tags = metadata.get("tags", [])
    if isinstance(tags, str):
        tags = [t.strip() for t in tags.split(",") if t.strip()]
    elif not isinstance(tags, list):
        tags = []

    clean_price = str(price).replace("₹", "").strip() or "0"

    # Prepare Firestore REST format payload
    firestore_fields = {
        "shopId": {"stringValue": clean_shop_id},
        "shopPhone": {"stringValue": clean_shop_id},
        "sellerId": {"stringValue": clean_shop_id},
        "name": {"stringValue": name},
        "category": {"stringValue": category},
        "color": {"stringValue": color},
        "description": {"stringValue": description},
        "price": {"stringValue": clean_price},
        "quantity": {"integerValue": str(quantity)},
        "qty": {"integerValue": str(quantity)},
        "inStock": {"booleanValue": True},
        "stockStatus": {"stringValue": "in_stock"},
        "imageUrl": {"stringValue": image_url},
        "imageUrls": {
            "arrayValue": {
                "values": [{"stringValue": image_url}] if image_url else []
            }
        },
        "tags": {
            "arrayValue": {
                "values": [{"stringValue": str(t)} for t in tags]
            }
        },
        "imageCount": {"stringValue": "1"},
        "isAiEnhancing": {"booleanValue": False},
        "status": {"stringValue": "active"},
        "createdAt": {"stringValue": now_iso},
        "updatedAt": {"stringValue": now_iso}
    }

    doc_id = None
    created_remotely = False

    try:
        url = f"https://firestore.googleapis.com/v1/projects/{project_id}/databases/(default)/documents/products"
        resp = requests.post(url, json={"fields": firestore_fields}, timeout=20)
        if resp.status_code in (200, 201):
            res_data = resp.json()
            full_name = res_data.get("name", "")
            doc_id = full_name.split("/")[-1] if "/" in full_name else full_name
            created_remotely = True
            logger.info("Successfully created Firestore product record '%s' for shop '%s'", doc_id, clean_shop_id)
        else:
            logger.warning("Firestore REST returned status %d: %s", resp.status_code, resp.text)
    except Exception as e:
        logger.error("Firestore document creation failed: %s", e)

    if not doc_id:
        doc_id = f"prod_{uuid.uuid4().hex[:16]}"

    return {
        "id": doc_id,
        "shopId": clean_shop_id,
        "name": name,
        "category": category,
        "color": color,
        "description": description,
        "price": clean_price,
        "quantity": quantity,
        "imageUrl": image_url,
        "imageUrls": [image_url] if image_url else [],
        "tags": tags,
        "inStock": True,
        "stockStatus": "in_stock",
        "createdAt": now_iso,
        "updatedAt": now_iso,
        "created_in_firestore": created_remotely
    }
