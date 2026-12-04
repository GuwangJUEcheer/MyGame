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
LETTERING_MARGIN = 9                                                          # pixels around the glyph box that the lettering layer (outline and near glow) may use
TEXT_LEFT, TEXT_RIGHT, TEXT_TOP, TEXT_BOTTOM = 42.0, 96.5, 6.0, 19.0      # median glyph box of the old banners, in banner pixels
WIPE_FEATHER = 4
WIPE_LEFT, WIPE_RIGHT = 42, 97                                              # columns where the old lettering and its outline are removed (the background there is transparent)
# Measured from the original bitmaps (十大影忍, 十大瞳术, 传说忍者), not estimated from screenshots:
#  - the face colour is sampled per character position from 传说忍者 (sampled_character_bands);
#  - strokes are ~2 px wide with a 1 px outline: near-black on the top/left side, dark red-brown (about 45,0,0) on the bottom/right side (that is the drop shadow);
#  - the left column of a stroke is about 20 levels brighter than the right one; the old 十 has 2 px strokes in both directions, which Noto Sans SC reaches at weight 800 (2.0 / 1.9 px at this size).
# The face colours of every character position are taken from 传说忍者 (the style reference): its first two characters run bright yellow above, gold, orange below,
# its last two run the other way, orange above and yellow below. Each character gets the colour bands of the same position, six bands from its top to its bottom.
STYLE_BANNER = 28
BANDS = 6
# The warm backlight of 传说忍者, measured on its bitmap outside the lettering (alpha 0-255):
#  - near glow, yellow (239,225,23), opacity 63 two pixels from a stroke, 36 at three, 17 at four, 5 at five: a gaussian of sigma ~2.1 px, about 0.38 at the stroke edge;
#  - fog over the band between the clouds, yellow-green gold (225,210,22), opacity ~40 at the top and bottom rows, stronger in the middle.
NEAR_GLOW_COLOUR, NEAR_GLOW_SIGMA, NEAR_GLOW_GAIN = (239, 225, 23), 2.6, 1.4
FOG_COLOUR, FOG_FLOOR, FOG_PEAK = (205, 208, 28), 0.0, 0.24
FOG_SIGMA_X, FOG_SIGMA_Y = 30, 6.0
FOG_LEFT, FOG_RIGHT, FOG_FEATHER = 30, 111, 8
# Orange-red hot spots inside the strokes, measured on 传说忍者 / 十大影忍 / 十大瞳术 (face pixels with R >= 200, G <= 125, B <= 80, mean about 233,113,22):
# per character position (centre x, centre y as fractions of the character cell, radius x, radius y, strength). They sit mostly in the upper half of the last two characters.
HOTSPOTS = ((0.46, 0.67, 0.16, 0.16, 0.55), (0.29, 0.82, 0.16, 0.14, 0.50), (0.55, 0.12, 0.26, 0.16, 0.75), (0.62, 0.26, 0.26, 0.20, 0.95))
FONT_WEIGHT = 800
OUTLINE_TOP_LEFT, OUTLINE_BOTTOM_RIGHT, OUTLINE_OPACITY = (10, 8, 0), (46, 0, 0), 0.95
RIM_LIGHT, RIM_LIGHT_LEVEL, RIM_SHADE_LEVEL = (252, 244, 90), 30, 18      # lit top-left rim colour and strength, shaded bottom-right strength (percent)
FONTS = {
    "noto": (ROOT / "www/fonts/NotoSansSC-VF.ttf", FONT_WEIGHT),          # the project's own font
    "dengb": (Path("C:/Windows/Fonts/Dengb.ttf"), None),
    "qihei": (Path("C:/Windows/Fonts/QiheiLenovo-60S.ttf"), None),
}


@dataclass(frozen=True)
class Badge:
    text: str
    donor_bitmap: int          # the old banner whose clouds, sparkles and halo colour this badge keeps
    hot: tuple[int, int, int]  # the orange-red of this badge's hot spots (the old ones are about 233, 113, 22)


def wipe_old_lettering(banner: Image.Image) -> Image.Image:
    """Clear the lettering columns of the old banner; the cut fades out over WIPE_FEATHER pixels so no edge shows against the cloud glow."""
    pixels = np.array(banner).astype(float)
    columns = np.arange(pixels.shape[1])
    erase = np.clip(np.minimum(columns - (WIPE_LEFT - WIPE_FEATHER), (WIPE_RIGHT + WIPE_FEATHER) - columns) / WIPE_FEATHER, 0, 1)
    pixels[..., 3] *= (1 - erase)[None, :]
    return Image.fromarray(pixels.astype(np.uint8))


def solid_colour(pixels: list) -> np.ndarray:
    """Mean of the brightest half of some face pixels: the stroke colour itself, not the edge pixels that blend into the outline."""
    ordered = sorted(pixels, key=lambda pixel: int(pixel.sum()), reverse=True)
    return np.mean(ordered[:max(2, len(ordered) // 2)], axis=0)


def sampled_character_bands() -> list[np.ndarray]:
    """For each of the four character positions of the style banner: BANDS colours from the top of the character to its bottom (face pixels only)."""
    pixels = np.array(old_art.old_banner_images()[STYLE_BANNER]).astype(int)
    face = (pixels[..., 3] >= 250) & (pixels[..., :3].sum(axis=2) > 300) & (pixels[..., 2] < 190)
    cell = (TEXT_RIGHT - TEXT_LEFT) / 4
    positions = []
    for index in range(4):
        left, right = int(TEXT_LEFT + index * cell), int(TEXT_LEFT + (index + 1) * cell)
        rows = [y for y in range(int(TEXT_TOP) - 1, int(TEXT_BOTTOM) + 1) if face[y, left:right].sum() >= 2]
        top, bottom = min(rows), max(rows) + 1
        bands = []
        for band in range(BANDS):
            lower, upper = top + (bottom - top) * band / BANDS, top + (bottom - top) * (band + 1) / BANDS
            pool = [pixels[y, x, :3] for y in range(int(lower), int(np.ceil(upper))) for x in range(left, right) if face[y, x]]
            bands.append(solid_colour(pool) if len(pool) >= 2 else None)
        known = [i for i, colour in enumerate(bands) if colour is not None]
        positions.append(np.stack([np.interp(range(BANDS), known, [bands[i][c] for i in known]) for c in range(3)], axis=1))
    return positions


def fill_gradient(size: tuple[int, int], hot: tuple[int, int, int]) -> Image.Image:
    """Each character cell gets the colour bands the style banner has at that position, then its orange-red hot spot in `hot`."""
    width, height = size
    field = np.zeros((height, width, 3))
    bands = sampled_character_bands()
    centres = (np.arange(BANDS) + 0.5) / BANDS * height
    rows, columns = np.mgrid[0:height, 0:width]
    for index, colours in enumerate(bands):
        left, right = int(round(width * index / 4)), int(round(width * (index + 1) / 4))
        column = np.stack([np.interp(np.arange(height), centres, colours[:, c]) for c in range(3)], axis=1)
        field[:, left:right] = column[:, None, :]
        centre_x, centre_y, radius_x, radius_y, strength = HOTSPOTS[index]
        distance = ((columns - (left + centre_x * (right - left))) / (radius_x * (right - left))) ** 2 + ((rows - centre_y * height) / (radius_y * height)) ** 2
        weight = (strength * np.exp(-distance))[..., None]
        field = np.where(((columns >= left) & (columns < right))[..., None], field * (1 - weight) + np.array(hot) * weight, field)
    return Image.fromarray(field.astype(np.uint8), "RGB").filter(ImageFilter.GaussianBlur(SUPERSAMPLE // 3)).convert("RGBA")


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


def lettering_layers(text: str, font_key: str, hue: float, hot: tuple[int, int, int], near_glow: bool = True) -> Image.Image:
    """1 px outline (near-black top/left, dark red-brown bottom/right), face from the sampled colour field with a lit left/top and shaded right/bottom rim, and a faint glow of the cloud's hue."""
    margin = LETTERING_MARGIN
    mask = glyph_mask(text, font_key)
    big = (mask.width + 2 * margin * SUPERSAMPLE, mask.height + 2 * margin * SUPERSAMPLE)
    body = Image.new("L", big, 0)
    body.paste(mask, (margin * SUPERSAMPLE, margin * SUPERSAMPLE))
    reach = SUPERSAMPLE
    outline = body.filter(ImageFilter.MaxFilter(2 * reach + 1))
    shadow_side = ImageChops.lighter(ImageChops.lighter(ImageChops.offset(body, reach, 0), ImageChops.offset(body, 0, reach)), ImageChops.offset(body, reach, reach))
    layer = Image.new("RGBA", big, NEAR_GLOW_COLOUR + (0,))
    layer.putalpha(body.filter(ImageFilter.GaussianBlur(SUPERSAMPLE * NEAR_GLOW_SIGMA)).point(lambda v: min(255, int(v * NEAR_GLOW_GAIN)) if near_glow else 0))
    layer.paste(Image.new("RGBA", big, OUTLINE_TOP_LEFT + (255,)), mask=outline.point(lambda v: int(v * OUTLINE_OPACITY)))
    layer.paste(Image.new("RGBA", big, OUTLINE_BOTTOM_RIGHT + (255,)), mask=ImageChops.multiply(shadow_side, outline).point(lambda v: int(v * OUTLINE_OPACITY)))
    face = Image.new("RGBA", big, (0, 0, 0, 0))
    face.paste(fill_gradient(mask.size, hot), (margin * SUPERSAMPLE, margin * SUPERSAMPLE))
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


def fog_band(size: tuple[int, int]) -> Image.Image:
    """The warm fog: brightest at the middle of the title and spreading out softly (an ellipse of sigma FOG_SIGMA_X by FOG_SIGMA_Y over a faint floor), so no edge shows."""
    width, height = size
    columns, rows = np.arange(width)[None, :], np.arange(height)[:, None]
    spread = np.exp(-(((columns - (TEXT_LEFT + TEXT_RIGHT) / 2) / FOG_SIGMA_X) ** 2 + ((rows - (TEXT_TOP + TEXT_BOTTOM) / 2) / FOG_SIGMA_Y) ** 2) / 2)
    ends = np.clip(np.minimum(columns - FOG_LEFT, FOG_RIGHT - columns) / FOG_FEATHER, 0, 1)
    alpha = ((FOG_FLOOR + (FOG_PEAK - FOG_FLOOR) * spread) * ends * 255).astype(np.uint8)
    fog = Image.new("RGBA", size, FOG_COLOUR + (0,))
    fog.putalpha(Image.fromarray(alpha))
    return fog


def build(badge: Badge, font_key: str, backlight: bool = True) -> Image.Image:
    donor = old_art.old_banner_images()[badge.donor_bitmap]
    banner = wipe_old_lettering(donor)
    if backlight:
        banner.alpha_composite(fog_band(banner.size))
    layer = lettering_layers(badge.text, font_key, cloud_hue(donor), badge.hot, near_glow=backlight)
    banner.alpha_composite(layer, (int(round(TEXT_LEFT)) - LETTERING_MARGIN, int(round(TEXT_TOP)) - LETTERING_MARGIN))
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
    Badge("六道后裔", 7, (232, 118, 40)),    # blue-lavender cloud, warm orange
    Badge("宇智波斑", 37, (222, 62, 24)),    # red cloud, red-orange
    Badge("千两豪掷", 28, (240, 128, 12)),   # gold cloud, amber orange
    Badge("青春之忍", 13, (236, 104, 14)),   # green cloud, orange
    Badge("登峰仙忍", 10, (238, 92, 30)),    # blue cloud, orange-red
    Badge("黄粱一梦", 22, (226, 76, 52)),    # purple cloud, coral
)
FONT_KEY = "noto"


def lettering_crop(image: Image.Image, zoom: int) -> Image.Image:
    """The lettering area enlarged pixel for pixel (no smoothing), to compare the colour layers stroke by stroke."""
    return image.crop((40, 3, 99, 22)).resize((59 * zoom, 19 * zoom), Image.Resampling.NEAREST)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sample", type=Path, help="one new badge beside the style banner (傳说忍者), plus a pixel zoom next to it")
    parser.add_argument("--six", type=Path, help="all six badges beside three old banners")
    arguments = parser.parse_args()
    old = old_art.old_banner_images()
    if arguments.sample:
        new = build(BADGES[1], FONT_KEY)
        side_by_side([("旧 传说忍者", old[28]), ("新 宇智波斑 无背光", build(BADGES[1], FONT_KEY, backlight=False)), ("新 宇智波斑 背光", new)], arguments.sample)
        zoom = 14
        sheet = Image.new("RGBA", (59 * zoom + 20, 19 * zoom * 2 + 30), (24, 24, 32, 255))
        for row, image in enumerate((old[28], new)):
            sheet.alpha_composite(lettering_crop(image, zoom), (10, 10 + row * (19 * zoom + 10)))
        sheet.save(arguments.sample.with_name(arguments.sample.stem + "-pixels.png"))
    if arguments.six:
        rows = [("旧 传说忍者", old[28])] + [(f"新 {badge.text}", build(badge, FONT_KEY)) for badge in BADGES]
        side_by_side(rows, arguments.six, zoom=5)


if __name__ == "__main__":
    main()
