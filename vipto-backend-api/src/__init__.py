"""
Vipto Backend API - 10/10 Multi-Product Image Enhancement & Vision Cataloging Pipeline.
"""

from src.background_removal import remove_background
from src.detection import separate_product_instances, detect_product_bounding_boxes_ai
from src.orientation import detect_and_correct_rotation
from src.cropping import crop_product, center_and_pad, apply_white_background
from src.enhancement import enhance_quality
from src.metadata_extraction import extract_product_metadata
from src.image_pipeline import ViptoProductPipeline
from src.storage_service import upload_product_image_to_cloud, save_product_to_firestore

__all__ = [
    "remove_background",
    "separate_product_instances",
    "detect_product_bounding_boxes_ai",
    "detect_and_correct_rotation",
    "crop_product",
    "center_and_pad",
    "apply_white_background",
    "enhance_quality",
    "extract_product_metadata",
    "ViptoProductPipeline",
    "upload_product_image_to_cloud",
    "save_product_to_firestore"
]
