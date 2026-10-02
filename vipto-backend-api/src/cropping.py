"""
High-Precision Cropping, Centering, Padding, and Studio Lighting Compositing Module.

Features:
- Aspect-Ratio Preserving Smart Centering & Padding
- High-Quality Lanczos Resampling
- Studio Ambient Occlusion Contact Shadow Generation
- Pure White RGB Compositing (255, 255, 255)
"""

import logging
import numpy as np
import cv2

logger = logging.getLogger(__name__)


def crop_product(
    rgba_image: np.ndarray,
    mask: np.ndarray,
    margin: int = 5
) -> tuple[np.ndarray, np.ndarray, tuple[int, int, int, int]]:
    """Crops image and mask tightly around foreground product bounding box."""
    h, w = mask.shape[:2]
    y_indices, x_indices = np.where(mask > 10)

    if len(y_indices) == 0 or len(x_indices) == 0:
        return rgba_image, mask, (0, 0, w, h)

    ymin = max(0, int(np.min(y_indices)) - margin)
    ymax = min(h, int(np.max(y_indices)) + 1 + margin)
    xmin = max(0, int(np.min(x_indices)) - margin)
    xmax = min(w, int(np.max(x_indices)) + 1 + margin)

    cropped_rgba = rgba_image[ymin:ymax, xmin:xmax]
    cropped_mask = mask[ymin:ymax, xmin:xmax]

    return cropped_rgba, cropped_mask, (xmin, ymin, xmax, ymax)


def center_and_pad(
    rgba_image: np.ndarray,
    target_size: tuple[int, int] = (1000, 1000),
    padding_pct: float = 0.10
) -> np.ndarray:
    """Centers the product on canvas with consistent margin while strictly preserving aspect ratio."""
    target_w, target_h = target_size
    orig_h, orig_w = rgba_image.shape[:2]

    if orig_h == 0 or orig_w == 0:
        raise ValueError("Invalid product image size for centering (0 height or width).")

    max_w = int(round(target_w * (1.0 - 2.0 * padding_pct)))
    max_h = int(round(target_h * (1.0 - 2.0 * padding_pct)))

    scale = min(max_w / orig_w, max_h / orig_h)
    new_w = max(1, int(round(orig_w * scale)))
    new_h = max(1, int(round(orig_h * scale)))

    resized_product = cv2.resize(rgba_image, (new_w, new_h), interpolation=cv2.INTER_LANCZOS4)
    canvas = np.zeros((target_h, target_w, 4), dtype=np.uint8)

    offset_x = (target_w - new_w) // 2
    offset_y = (target_h - new_h) // 2

    canvas[offset_y:offset_y + new_h, offset_x:offset_x + new_w] = resized_product
    return canvas


def apply_white_background(
    rgba_canvas: np.ndarray,
    include_contact_shadow: bool = True,
    shadow_opacity: float = 0.25
) -> np.ndarray:
    """
    Composites RGBA product canvas onto pure white RGB background (255, 255, 255)
    with an optional studio ambient contact shadow to ground the product.
    """
    h, w = rgba_canvas.shape[:2]
    alpha_raw = rgba_canvas[:, :, 3]
    alpha = (alpha_raw.astype(np.float32) / 255.0)[:, :, np.newaxis]
    fg_rgb = rgba_canvas[:, :, :3].astype(np.float32)

    bg_rgb = np.full((h, w, 3), 255.0, dtype=np.float32)

    # Add Studio Ambient Ground Contact Shadow
    if include_contact_shadow:
        y_indices, x_indices = np.where(alpha_raw > 40)
        if len(y_indices) > 0 and len(x_indices) > 0:
            bottom_y = np.max(y_indices)
            center_x = int(np.mean(x_indices))
            box_w = int(np.max(x_indices) - np.min(x_indices))

            shadow_layer = np.zeros((h, w), dtype=np.uint8)
            shadow_w = max(24, int(box_w * 0.78))
            shadow_h = max(6, int(shadow_w * 0.10))

            cv2.ellipse(
                shadow_layer,
                (center_x, min(h - 4, bottom_y + 3)),
                (shadow_w // 2, shadow_h // 2),
                0, 0, 360, 255, -1
            )
            shadow_blur = cv2.GaussianBlur(shadow_layer, (35, 11), 0)
            shadow_norm = (shadow_blur.astype(np.float32) / 255.0) * shadow_opacity
            bg_rgb *= (1.0 - shadow_norm[:, :, np.newaxis])

    composite = (fg_rgb * alpha) + (bg_rgb * (1.0 - alpha))
    return np.clip(composite, 0, 255).astype(np.uint8)
