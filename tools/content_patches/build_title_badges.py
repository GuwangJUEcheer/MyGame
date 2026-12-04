"""Rank-title badges made the way the old ones look, without redrawing anything with an image model.

The old banners are baked 141x26 bitmaps (no font, no vector text, no filters), so the lettering style is MEASURED from them
(see measure_old_lettering in match_title_font.py's notes): glyph box, per-row fill colour, outline colour. Clouds, sparkles and halo are
the old banner's own pixels; only the old lettering is wiped (the haze of each row is interpolated across it) and the new title is drawn on top.
"""
from __future__ import annotations

import argparse
import colorsys
import sys
from dataclasses import dataclass
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
import match_title_font as old_art  # noqa: E402

SUPERSAMPLE = 8
TEXT_LEFT, TEXT_RIGHT, TEXT_TOP, TEXT_BOTTOM = 42.0, 96.5, 6.0, 19.0      # median glyph box of the old banners, in banner pixels
WIPE_FEATHER = 4
WIPE_LEFT, WIPE_RIGHT = 42, 97                                              # columns where the old lettering and its outline are removed (the background there is transparent)
# Measured from the original bitmaps (十大影忍, 十大瞳术, 传说忍者), not estimated from screenshots:
#  - the face colour is sampled row by row (sampled_face_ramp): bright yellow above, gold, then orange below;
#  - strokes are ~2 px wide with a 1 px outline: near-black on the top/left side, dark red-brown (about 45,0,0) on the bottom/right side (that is the drop shadow);
#  - the left column of a stroke is about 20 levels brighter than the right one; the old 十 has 2 px strokes in both directions, which Noto Sans SC reaches at weight 800 (2.0 / 1.9 px at this size).
# The characters of the three banners whose face runs bright yellow above, gold, then orange below (十 大 of 十大影忍 / 十大瞳术, 传 说 of 传说忍者).
# Characters that run the other way (影 忍 术 者) are left out: mixing the two directions averages the contrast away.
FACE_CHARACTERS = ((7, 0), (7, 1), (37, 0), (37, 1), (28, 0), (28, 1))
FONT_WEIGHT = 800
OUTLINE_TOP_LEFT, OUTLINE_BOTTOM_RIGHT, OUTLINE_OPACITY = (10, 8, 0), (46, 0, 0), 0.95
RIM_LIGHT, RIM_LIGHT_LEVEL, RIM_SHADE_LEVEL = (255, 250, 170), 55, 18      # lit top-left rim colour and strength, shaded bottom-right strength (percent)
SOLID_SHARE = 0.4
FONTS = {
    "noto": (ROOT / "www/fonts/NotoSansSC-VF.ttf", FONT_WEIGHT),          # the project's own font
    "dengb": (Path("C:/Windows/Fonts/Dengb.ttf"), None),
    "qihei": (Path("C:/Windows/Fonts/QiheiLenovo-60S.ttf"), None),
}


@dataclass(frozen=True)
class Badge:
    text: str
    donor_bitmap: int          # the old banner whose clouds, sparkles and halo colour this badge keeps


def wipe_old_lettering(banner: Image.Image) -> Image.Image:
    """Clear the lettering columns of the old banner; the cut fades out over WIPE_FEATHER pixels so no edge shows against the cloud glow."""
    pixels = np.array(banner).astype(float)
    columns = np.arange(pixels.shape[1])
    erase = np.clip(np.minimum(columns - (WIPE_LEFT - WIPE_FEATHER), (WIPE_RIGHT + WIPE_FEATHER) - columns) / WIPE_FEATHER, 0, 1)
    pixels[..., 3] *= (1 - erase)[None, :]
    return Image.fromarray(pixels.astype(np.uint8))


def solid_colour(pixels: list) -> np.ndarray:
    """Mean of the brightest SOLID_SHARE of a row's face pixels: the stroke colour itself, not the edge pixels that blend into the outline."""
    ordered = sorted(pixels, key=lambda pixel: int(pixel.sum()), reverse=True)
    return np.mean(ordered[:max(3, int(len(ordered) * SOLID_SHARE))], axis=0)


def sampled_face_ramp() -> np.ndarray:
    """The face colour of the old lettering row by row (top to bottom of the glyph box), from the face pixels of FACE_CHARACTERS in that row."""
    images = old_art.old_banner_images()
    rows = int(round(TEXT_BOTTOM - TEXT_TOP))
    cell = (TEXT_RIGHT - TEXT_LEFT) / 4
    pools = [[] for _ in range(rows)]
    for bitmap, index in FACE_CHARACTERS:
        pixels = np.array(images[bitmap]).astype(int)
        face = (pixels[..., 3] >= 250) & (pixels[..., :3].sum(axis=2) > 300) & (pixels[..., 2] < 190)
        left, right = int(TEXT_LEFT + index * cell), int(TEXT_LEFT + (index + 1) * cell)
        for row in range(rows):
            y = int(TEXT_TOP) + row
            pools[row] += [pixels[y, x, :3] for x in range(left, right) if face[y, x]]
    ramp = np.array([solid_colour(pool) if len(pool) >= 3 else [np.nan] * 3 for pool in pools])
    valid = ~np.isnan(ramp[:, 0])
    return np.stack([np.interp(np.arange(rows), np.nonzero(valid)[0], ramp[valid, channel]) for channel in range(3)], axis=1)


def fill_gradient(size: tuple[int, int]) -> Image.Image:
    """The sampled ramp stretched over the glyph height, the same in every character."""
    ramp = sampled_face_ramp().astype(np.uint8)[:, None, :]
    return Image.fromarray(ramp, "RGB").resize(size, Image.Resampling.BICUBIC).filter(ImageFilter.GaussianBlur(SUPERSAMPLE // 3)).convert("RGBA")


def glyph_mask(text: str, font_key: str) -> Image.Image:
    """The four characters, each centred in its own equal cell of the measured glyph box, at 8x."""
    path, weight = FONTS[font_key]
    cell_width = (TEXT_RIGHT - TEXT_LEFT) / len(text) * SUPERSAMPLE
    height = (TEXT_BOTTOM - TEXT_TOP) * SUPERSAMPLE
    font = ImageFont.truetype(str(path), int(round(cell_width * 1.02)))
    if weight:
        font.set_variation_by_axes([weight])
    mask = Image.new("L", (int(round(cell_width * len(text))), int(round(height))), 0)
    draw = ImageDraw.Draw(mask)
    for index, character in enumerate(text):
        left, top, right, bottom = draw.textbbox((0, 0), character, font=font)
        draw.text((index * cell_width + (cell_width - (right - left)) / 2 - left, (height - (bottom - top)) / 2 - top), character, font=font, fill=255)
    return mask


def lettering_layers(text: str, font_key: str, hue: float) -> Image.Image:
    """1 px outline (near-black top/left, dark red-brown bottom/right), face from the sampled colour field with a lit left/top and shaded right/bottom rim, and a faint glow of the cloud's hue."""
    margin = 4
    mask = glyph_mask(text, font_key)
    big = (mask.width + 2 * margin * SUPERSAMPLE, mask.height + 2 * margin * SUPERSAMPLE)
    body = Image.new("L", big, 0)
    body.paste(mask, (margin * SUPERSAMPLE, margin * SUPERSAMPLE))
    reach = SUPERSAMPLE
    outline = body.filter(ImageFilter.MaxFilter(2 * reach + 1))
    shadow_side = ImageChops.lighter(ImageChops.lighter(ImageChops.offset(body, reach, 0), ImageChops.offset(body, 0, reach)), ImageChops.offset(body, reach, reach))
    tint = tuple(int(c * 255) for c in colorsys.hsv_to_rgb(hue, 0.65, 0.95))
    layer = Image.new("RGBA", big, tint + (0,))
    layer.putalpha(outline.filter(ImageFilter.GaussianBlur(SUPERSAMPLE * 1.2)).point(lambda v: int(v * 0.22)))
    layer.paste(Image.new("RGBA", big, OUTLINE_TOP_LEFT + (255,)), mask=outline.point(lambda v: int(v * OUTLINE_OPACITY)))
    layer.paste(Image.new("RGBA", big, OUTLINE_BOTTOM_RIGHT + (255,)), mask=ImageChops.multiply(shadow_side, outline).point(lambda v: int(v * OUTLINE_OPACITY)))
    face = Image.new("RGBA", big, (0, 0, 0, 0))
    face.paste(fill_gradient(mask.size), (margin * SUPERSAMPLE, margin * SUPERSAMPLE))
    rim = SUPERSAMPLE // 2                                   # the strokes are only ~1.2 px wide at this size, a full-pixel rim would cover them
    lit = ImageChops.subtract(body, ImageChops.offset(body, rim, rim)).point(lambda v: min(255, v))
    shaded = ImageChops.subtract(body, ImageChops.offset(body, -rim, -rim))
    face.paste(Image.new("RGBA", big, RIM_LIGHT + (255,)), mask=lit.point(lambda v: v * RIM_LIGHT_LEVEL // 100))
    face.paste(Image.new("RGBA", big, (0, 0, 0, 255)), mask=shaded.point(lambda v: v * RIM_SHADE_LEVEL // 100))
    layer.paste(face, mask=body)
    return layer.resize((big[0] // SUPERSAMPLE, big[1] // SUPERSAMPLE), Image.Resampling.LANCZOS)


def cloud_hue(banner: Image.Image) -> float:
    pixels = np.array(banner).reshape(-1, 4).astype(float)
    coloured = pixels[(pixels[:, 3] > 60) & (pixels[:, :3].max(axis=1) - pixels[:, :3].min(axis=1) > 40)]
    return colorsys.rgb_to_hsv(*(coloured[:, :3].mean(axis=0) / 255))[0]


def build(badge: Badge, font_key: str) -> Image.Image:
    donor = old_art.old_banner_images()[badge.donor_bitmap]
    banner = wipe_old_lettering(donor)
    layer = lettering_layers(badge.text, font_key, cloud_hue(donor))
    margin = 4
    banner.alpha_composite(layer, (int(round(TEXT_LEFT)) - margin, int(round(TEXT_TOP)) - margin))
    return banner


def side_by_side(rows: list[tuple[str, Image.Image]], path: Path, zoom: int = 6) -> None:
    label_font = ImageFont.truetype("C:/Windows/Fonts/msyh.ttc", 15)
    width, height = 141 * zoom, 26 * zoom
    sheet = Image.new("RGBA", (width + 190 + 160, (height + 10) * len(rows) + 10), (24, 24, 32, 255))
    draw = ImageDraw.Draw(sheet)
    for index, (label, image) in enumerate(rows):
        y = 10 + index * (height + 10)
        draw.text((8, y + height // 2 - 10), label, font=label_font, fill=(230, 230, 230, 255))
        sheet.alpha_composite(image.resize((width, height), Image.Resampling.LANCZOS), (180, y))
        sheet.alpha_composite(image, (190 + width, y + height // 2 - 13))                  # the badge at its real size in the game
    sheet.save(path)


BADGES = (
    Badge("六道后裔", 7),    # blue-lavender cloud
    Badge("宇智波斑", 37),   # red
    Badge("千两豪掷", 28),   # gold
    Badge("青春之忍", 13),   # green
    Badge("登峰仙忍", 10),   # blue
    Badge("黄粱一梦", 22),   # purple
)
FONT_KEY = "noto"


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sample", type=Path, help="font comparison of one title beside the old banners")
    parser.add_argument("--six", type=Path, help="all six badges beside three old banners")
    arguments = parser.parse_args()
    if arguments.six:
        old = old_art.old_banner_images()
        rows = [("旧 十大影忍", old[7]), ("旧 十大瞳术", old[37]), ("旧 传说忍者", old[28])]
        rows += [(f"新 {badge.text}", build(badge, FONT_KEY)) for badge in BADGES]
        side_by_side(rows, arguments.six, zoom=5)
    if arguments.sample:
        old = old_art.old_banner_images()
        rows = [("旧 十大影忍", old[7]), ("旧 十大瞳术", old[37]), ("旧 传说忍者", old[28]), ("新 宇智波斑", build(Badge("宇智波斑", 37), FONT_KEY))]
        side_by_side(rows, arguments.sample)


if __name__ == "__main__":
    main()
