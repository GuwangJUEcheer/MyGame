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
# Measured on the old banners: the face is bright (about 245, 235, 65 at its brightest); the body runs from orange above to yellow below,
# the top-left rim of every stroke is lit pale yellow and the bottom-right rim is a darker orange; the outline is a dark shade of the cloud's hue at ~75 % opacity.
# The old lettering also runs from orange on the left to pure gold on the right, so the face blends two vertical gradients across the title.
ORANGE_STOPS = ((0.0, (236, 138, 40)), (0.5, (247, 178, 46)), (1.0, (252, 214, 70)))
GOLD_STOPS = ((0.0, (250, 196, 48)), (0.5, (255, 226, 58)), (1.0, (255, 242, 112)))
GOLD_SHARE_LEFT, GOLD_SHARE_RIGHT = 0.20, 0.95
RIM_LIGHT, RIM_SHADE = (255, 243, 130), (196, 92, 22)
OUTLINE_VALUE, OUTLINE_OPACITY = 0.12, 0.95
FONTS = {
    "noto600": (ROOT / "www/fonts/NotoSansSC-VF.ttf", 600),          # the project's own font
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


def vertical_ramp(stops, height: int) -> np.ndarray:
    positions, colours = zip(*stops)
    return np.stack([np.interp(np.linspace(0, 1, height), positions, [colour[i] for colour in colours]) for i in range(3)], axis=1)


def fill_gradient(size: tuple[int, int]) -> Image.Image:
    """Orange-to-yellow downwards, and from mostly orange on the left to mostly pure gold on the right."""
    width, height = size
    gold_share = np.linspace(GOLD_SHARE_LEFT, GOLD_SHARE_RIGHT, width)[None, :, None]
    orange, gold = vertical_ramp(ORANGE_STOPS, height)[:, None, :], vertical_ramp(GOLD_STOPS, height)[:, None, :]
    return Image.fromarray((orange * (1 - gold_share) + gold * gold_share).astype(np.uint8)).convert("RGBA")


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
    """Outline, gradient face with lit and shaded rims, and a soft glow of the cloud's hue, as one RGBA layer covering the glyph box plus margin."""
    margin = 4
    mask = glyph_mask(text, font_key)
    big = (mask.width + 2 * margin * SUPERSAMPLE, mask.height + 2 * margin * SUPERSAMPLE)
    body = Image.new("L", big, 0)
    body.paste(mask, (margin * SUPERSAMPLE, margin * SUPERSAMPLE))
    outline = body.filter(ImageFilter.MaxFilter(SUPERSAMPLE + 3))
    tint = lambda saturation, value: tuple(int(c * 255) for c in colorsys.hsv_to_rgb(hue, saturation, value))
    layer = Image.new("RGBA", big, tint(0.65, 0.95) + (0,))
    layer.putalpha(outline.filter(ImageFilter.GaussianBlur(SUPERSAMPLE * 1.2)).point(lambda v: int(v * 0.22)))
    layer.paste(Image.new("RGBA", big, tint(1.0, OUTLINE_VALUE) + (255,)), mask=outline.point(lambda v: int(v * OUTLINE_OPACITY)))
    face = Image.new("RGBA", big, (0, 0, 0, 0))
    face.paste(fill_gradient(mask.size), (margin * SUPERSAMPLE, margin * SUPERSAMPLE))
    reach = SUPERSAMPLE // 2
    lit = ImageChops.subtract(body, ImageChops.offset(body, reach, reach))          # strokes' top-left rim
    shaded = ImageChops.subtract(body, ImageChops.offset(body, -reach, -reach))     # strokes' bottom-right rim
    face.paste(Image.new("RGBA", big, RIM_SHADE + (255,)), mask=shaded)
    face.paste(Image.new("RGBA", big, RIM_LIGHT + (255,)), mask=lit)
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
    sheet = Image.new("RGBA", (width + 190, (height + 10) * len(rows) + 10), (24, 24, 32, 255))
    draw = ImageDraw.Draw(sheet)
    for index, (label, image) in enumerate(rows):
        y = 10 + index * (height + 10)
        draw.text((8, y + height // 2 - 10), label, font=label_font, fill=(230, 230, 230, 255))
        sheet.alpha_composite(image.resize((width, height), Image.Resampling.LANCZOS), (180, y))
    sheet.save(path)


BADGES = (
    Badge("六道后裔", 7),    # blue-lavender cloud
    Badge("宇智波斑", 37),   # red
    Badge("千两豪掷", 28),   # gold
    Badge("青春之忍", 13),   # green
    Badge("登峰仙忍", 10),   # blue
    Badge("黄粱一梦", 22),   # purple
)
FONT_KEY = "noto600"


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
        badge = Badge("宇智波斑", 37)
        rows = [("旧 十大影忍", old[7]), ("旧 十大瞳术", old[37])]
        rows += [(f"新 {key}", build(badge, key)) for key in FONTS]
        side_by_side(rows, arguments.sample)


if __name__ == "__main__":
    main()
