"""The 基础精华 icon: the 六道精华 orb recoloured from lilac to yellow-green (hue shifted, saturation raised), 34x34, into movie_expansion/essence_icon/15022016.png."""
from __future__ import annotations

import colorsys
from pathlib import Path

import numpy as np
from PIL import Image

OUT = Path(__file__).resolve().parents[1] / "essence_icon"
SIX_PATHS_ICON, BASIC_ICON = OUT / "15022015.png", OUT / "15022016.png"
TARGET_HUE, SATURATION_GAIN = 85 / 360, 1.8


def recoloured(picture: Image.Image) -> Image.Image:
    pixels = np.asarray(picture.convert("RGBA"), dtype=np.float32) / 255
    result = pixels.copy()
    for y in range(pixels.shape[0]):
        for x in range(pixels.shape[1]):
            _, saturation, value = colorsys.rgb_to_hsv(*pixels[y, x, :3])
            result[y, x, :3] = colorsys.hsv_to_rgb(TARGET_HUE, min(1.0, saturation * SATURATION_GAIN), value)
    return Image.fromarray((result * 255).round().astype(np.uint8), "RGBA")


if __name__ == "__main__":
    recoloured(Image.open(SIX_PATHS_ICON)).save(BASIC_ICON)
    preview = Image.new("RGB", (272, 272), (60, 60, 70))
    big = Image.open(BASIC_ICON).resize((272, 272), Image.NEAREST)
    preview.paste(big, (0, 0), big)
    preview.save(OUT / "preview_basic.png")
