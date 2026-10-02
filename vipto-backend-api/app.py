"""
Vipto Core Backend API - Multi-Product Image Processing & Cataloging Application.

Usage:
    python app.py
"""

import sys
import os
import json
import logging
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

from src.image_pipeline import ViptoProductPipeline

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
    handlers=[logging.StreamHandler(sys.stdout)]
)
logger = logging.getLogger("vipto-api")


def main():
    print("=" * 70)
    print("   VIPTO BACKEND API - FAST MULTI-PRODUCT CATALOGING PIPELINE")
    print("=" * 70)

    base_dir = Path(__file__).parent.resolve()
    input_dir = base_dir / "input"
    output_dir = base_dir / "output"

    input_dir.mkdir(parents=True, exist_ok=True)
    output_dir.mkdir(parents=True, exist_ok=True)

    # If input is empty, copy from sibling vipto-backend/input if available
    source_input = base_dir.parent / "vipto-backend" / "input"
    if source_input.exists() and not list(input_dir.iterdir()):
        for f in source_input.iterdir():
            if f.is_file():
                dest = input_dir / f.name
                dest.write_bytes(f.read_bytes())
                logger.info("Copied test image '%s' to input/ directory.", f.name)

    supported_exts = {".jpg", ".jpeg", ".png", ".bmp", ".webp", ".tiff"}
    input_files = [f for f in input_dir.iterdir() if f.is_file() and f.suffix.lower() in supported_exts]

    if not input_files:
        print(f"No input images found in '{input_dir.name}/'. Please place images in '{input_dir.resolve()}'.")
        return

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
        matting_model="isnet-general-use",
        max_workers=5
    )

    print(f"\nDiscovered {len(input_files)} input image(s) to process in '{input_dir.name}/':\n")
    for idx, f in enumerate(input_files, start=1):
        print(f"  [{idx}] {f.name}")
    print()

    total_products_processed = 0

    for img_path in input_files:
        print("-" * 70)
        print(f"--> Processing: {img_path.name}")
        print("-" * 70)
        try:
            result = pipeline.process(img_path, output_dir)
            total_products_processed += result["product_count"]

            print(f"\n[OK] SUCCESS! Detected and processed {result['product_count']} product(s) in {result['elapsed_seconds']}s:")
            print(f"    - Input Resolution: {result['original_size'][0]}x{result['original_size'][1]} px")
            print(f"    - Saved to:         {output_dir.name}/")

            for prod in result["products"]:
                p_idx = prod["product_index"]
                img_f = Path(prod["image_file"]).name
                json_f = Path(prod["json_file"]).name
                meta = prod["metadata"]
                tech = prod["technical_details"]

                print(f"\n      * Product #{p_idx}:")
                print(f"          - Image File:    {img_f}")
                print(f"          - Metadata File: {json_f}")
                print(f"          - Name:          {meta.get('name')}")
                print(f"          - Category:      {meta.get('category')}")
                print(f"          - Color:         {meta.get('color')}")
                print(f"          - Tags (4):      {meta.get('tags', [])}")
                print(f"          - Description:   {meta.get('description')}")
                print(f"          - Rotation:      {tech.get('rotation_angle_deg', 0)} deg corrected")
            print()

        except Exception as e:
            logger.error("Error processing %s: %s", img_path.name, e, exc_info=True)

    print("=" * 70)
    print(f"Pipeline complete! Total {total_products_processed} individual product(s) processed.")
    print(f"Output files stored in: {output_dir.resolve()}")
    print("=" * 70)


if __name__ == "__main__":
    main()
