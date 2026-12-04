"""Build the five cloud title banners of the milestone rankings (Effect_PaiHangBang_26..30).

Each reuses an existing cloud of its own colour. The lettering follows the original banners: heavy black-body glyphs, a light-yellow to
orange-red vertical fill with a bright top edge, a dark outline of the cloud's own hue and a soft glow in that hue.
"""
import argparse
import colorsys
import shutil
from dataclasses import dataclass

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

import build_byakugan_rank_title as base

FONT = "C:/Windows/Fonts/simhei.ttf"
SUPERSAMPLE = 8
FATTEN = 7                                   # MaxFilter size at 8x: a touch heavier than the black body, the originals are not blobby
FILL_STOPS = ((255, 246, 170), (255, 196, 60), (243, 112, 22))   # top, middle, bottom
TOP_SHINE = (255, 255, 235)


@dataclass(frozen=True)
class Banner:
    text: str
    symbol: str
    donor_bitmap: int


BANNERS = (
    Banner("宇智波斑", "Effect_PaiHangBang_26", 37),   # red: the 写轮眼 cloud
    Banner("千两豪掷", "Effect_PaiHangBang_27", 28),   # gold
    Banner("青春之忍", "Effect_PaiHangBang_28", 13),   # green
    Banner("登峰仙忍", "Effect_PaiHangBang_29", 10),   # blue
    Banner("黄粱一梦", "Effect_PaiHangBang_30", 22),   # purple
)


def cloud_hue(cloud: Image.Image) -> float:
    """Hue of the cloud's coloured halo (the pixels that are neither near-white nor transparent)."""
    pixels = np.array(cloud).reshape(-1, 4).astype(float)
    coloured = pixels[(pixels[:, 3] > 60) & (pixels[:, :3].max(axis=1) - pixels[:, :3].min(axis=1) > 40)]
    red, green, blue = coloured[:, :3].mean(axis=0) / 255
    return colorsys.rgb_to_hsv(red, green, blue)[0]


def tinted(hue: float, saturation: float, value: float) -> tuple[int, int, int]:
    return tuple(int(channel * 255) for channel in colorsys.hsv_to_rgb(hue, saturation, value))


def gradient(size: tuple[int, int]) -> Image.Image:
    width, height = size
    rows = np.linspace(0, 1, height)
    stops = np.array(FILL_STOPS, dtype=float)
    position = rows * (len(stops) - 1)
    low = np.minimum(position.astype(int), len(stops) - 2)
    fraction = (position - low)[:, None]
    colours = stops[low] * (1 - fraction) + stops[low + 1] * fraction
    return Image.fromarray(np.repeat(colours[:, None, :], width, axis=1).astype(np.uint8)).convert("RGBA")


def glyph_mask(text: str, size: tuple[int, int]) -> Image.Image:
    """The lettering fitted into `size` at 8x, fattened to the original's weight."""
    big = (size[0] * SUPERSAMPLE, size[1] * SUPERSAMPLE)
    font = ImageFont.truetype(FONT, big[1])
    mask = Image.new("L", big, 0)
    draw = ImageDraw.Draw(mask)
    left, top, right, bottom = draw.textbbox((0, 0), text, font=font)
    scale = min(big[0] / (right - left), big[1] / (bottom - top))
    font = ImageFont.truetype(FONT, int(big[1] * scale * 0.92))
    left, top, right, bottom = draw.textbbox((0, 0), text, font=font)
    draw.text(((big[0] - (right - left)) // 2 - left, (big[1] - (bottom - top)) // 2 - top), text, font=font, fill=255)
    return mask.filter(ImageFilter.MaxFilter(FATTEN))


def lettering(text: str, size: tuple[int, int], hue: float) -> tuple[Image.Image, Image.Image]:
    """(glow layer, lettering layer) at `size`."""
    mask = glyph_mask(text, size)
    big = mask.size
    outline_mask = mask.filter(ImageFilter.MaxFilter(SUPERSAMPLE + 1))
    layer = Image.new("RGBA", big, (0, 0, 0, 0))
    shadow = ImageChops.offset(outline_mask, 0, SUPERSAMPLE // 2)
    layer.paste(Image.new("RGBA", big, tinted(hue, 0.7, 0.12) + (255,)), mask=shadow)
    layer.paste(Image.new("RGBA", big, tinted(hue, 0.85, 0.30) + (255,)), mask=outline_mask)
    body = gradient(big)
    shine = Image.new("RGBA", big, TOP_SHINE + (0,))
    shine.putalpha(Image.fromarray((np.clip(1 - np.linspace(0, 1, big[1]) / 0.28, 0, 1) * 150).astype(np.uint8)[:, None].repeat(big[0], axis=1)))
    body.alpha_composite(shine)
    layer.paste(body, mask=mask)
    halo = outline_mask.filter(ImageFilter.GaussianBlur(SUPERSAMPLE * 1.6)).point(lambda value: int(value * 0.9))
    glow = Image.new("RGBA", big, tinted(hue, 0.55, 1.0) + (0,))
    glow.putalpha(halo)
    return glow.resize(size, Image.Resampling.LANCZOS), layer.resize(size, Image.Resampling.LANCZOS)


def build_banner(banner: Banner) -> Image.Image:
    cloud = base.cloud_banner(banner.donor_bitmap)
    hue = cloud_hue(cloud)
    result = base.clear_lettering(cloud)
    x0, y0, x1, y1 = base.TEXT_BOX
    glow, text = lettering(banner.text, (x1 - x0, y1 - y0), hue)
    result.alpha_composite(glow, (x0, y0))
    result.alpha_composite(text, (x0, y0))
    return result


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--preview", help="write all banners, enlarged, to this png")
    parser.add_argument("--apply", action="store_true")
    arguments = parser.parse_args()
    banners = [build_banner(banner) for banner in BANNERS]
    if arguments.preview:
        zoom = 4
        sheet = Image.new("RGBA", (141 * zoom, 28 * zoom * len(banners)), (30, 30, 30, 255))
        for index, image in enumerate(banners):
            sheet.alpha_composite(image.resize((image.width * zoom, image.height * zoom), Image.Resampling.LANCZOS), (0, index * 28 * zoom))
        sheet.save(arguments.preview)
    swf = base.SWF.read_bytes()
    for banner, image in zip(BANNERS, banners):
        swf = base.add_symbol(swf, image, banner.symbol)
    if arguments.apply:
        shutil.copyfile(base.SWF, base.SWF.with_suffix(".swf.before-milestone-titles.bak"))
        base.SWF.write_bytes(swf)
    print("written" if arguments.apply else "validated", len(swf))


if __name__ == "__main__":
    main()
