"""Repaint the 准六道 (+40 on the id) and 六道 (+50) equipment icons: metal for weapons and jewellery, a holy white for clothing.

The old recolour gave every piece of a tier one colour (all pale white, all egg-yolk yellow). The new look is simple:

  weapons, necklace, ring, bracelet   polished metal. The light and dark bands of the original's shading are turned into a chrome-like
                                       ramp with sharp white highlights: cool steel for 准六道, warm white-gold for 六道.
  everything worn (clothes, gloves,    pearl white with soft shadows: cool ice white for 准六道, warm ivory for 六道, a thin lit edge and,
  hat, headband, belt, boots, cloak,   for 六道, a faint golden halo. The saturated parts of the original (trim, gems, bands) stay as a
  bag)                                 pastel of their own hue, so the pieces of a set still differ from each other.

The shapes and shading are the 120 originals', as before. Only the swf files of the two tiers are written.

Run with a Pillow-enabled Python:  python repaint_six_paths_metal_and_holy.py [--preview out.png]   (without --preview it writes the swfs)
"""
import argparse
import colorsys
import struct
import zlib
from pathlib import Path

from PIL import Image

from gen_gear_icons import JPEG3, LOSSLESS2, SOURCE_IDS, SWF_DIR, encode_bitmap, decode_bitmap, original_icon, read_tags, write_tags

QUASI, FINAL = 4, 5                                  # tier steps: the id of a piece is its 120 original's + 10 x step
WEAPONS = frozenset(range(1_010_071, 1_010_075))
JEWELLERY = frozenset({1_080_070, 1_090_070, 1_100_070})
OUTLINE_LUMINANCE = 0.2

# Colour ramps: (position, (r, g, b)). Metal ramps alternate light and dark so a flat shaded surface reads as polished.
STEEL = ((0.0, (40, 48, 70)), (0.2, (96, 108, 134)), (0.42, (184, 196, 216)), (0.58, (240, 245, 252)), (0.68, (118, 132, 158)),
         (0.84, (226, 234, 246)), (1.0, (255, 255, 255)))
WHITE_GOLD = ((0.0, (84, 62, 38)), (0.2, (150, 118, 66)), (0.42, (226, 194, 118)), (0.58, (255, 244, 206)), (0.68, (170, 136, 78)),
              (0.84, (255, 240, 190)), (1.0, (255, 255, 244)))
ICE_WHITE = ((0.0, (66, 76, 116)), (0.4, (160, 176, 214)), (0.72, (234, 241, 255)), (1.0, (255, 255, 255)))
IVORY = ((0.0, (104, 84, 70)), (0.4, (200, 182, 160)), (0.72, (255, 248, 232)), (1.0, (255, 255, 248)))
STYLES = {
    QUASI: dict(metal=STEEL, cloth=ICE_WHITE, outline=(28, 36, 62), rim=(214, 236, 255), badge=((236, 248, 255), (130, 190, 255))),
    FINAL: dict(metal=WHITE_GOLD, cloth=IVORY, outline=(66, 44, 26), rim=(255, 240, 190), badge=((255, 252, 236), (255, 204, 84))),
}
METAL_BANDS = 6                                      # the shading of a metal piece is cut into this many flat bands, like cel shading


def ramp(stops, value: float) -> tuple[float, float, float]:
    value = min(1.0, max(0.0, value))
    for (low, low_colour), (high, high_colour) in zip(stops, stops[1:]):
        if value <= high:
            t = (value - low) / (high - low)
            return tuple(a + (b - a) * t for a, b in zip(low_colour, high_colour))
    return stops[-1][1]


def smoothstep(low: float, high: float, value: float) -> float:
    t = min(1.0, max(0.0, (value - low) / (high - low)))
    return t * t * (3 - 2 * t)


GOLD_HUE = 0.12


def pastel(red: int, green: int, blue: int, luminance: float) -> tuple[float, float, float]:
    """The pixel's own hue, lighter and softer; the warm hues (red, orange, yellow) become gold, which is the trim of a holy piece."""
    hue = colorsys.rgb_to_hsv(red / 255, green / 255, blue / 255)[0]
    if hue < 0.17 or hue > 0.92:
        hue = GOLD_HUE
    r, g, b = colorsys.hsv_to_rgb(hue, 0.5, min(1.0, 0.72 + luminance * 0.3))
    return r * 255, g * 255, b * 255


def luminance_range(image: Image.Image) -> tuple[float, float]:
    values = sorted(0.299 * r + 0.587 * g + 0.114 * b for r, g, b, a in image.getdata() if a > 128)
    return values[len(values) // 50], values[-len(values) // 50 - 1]


def repaint(image: Image.Image, source_id: int, step: int) -> Image.Image:
    style = STYLES[step]
    metal = source_id in WEAPONS or source_id in JEWELLERY
    low, high = luminance_range(image)
    out = image.copy()
    source, target = image.load(), out.load()
    width, height = image.size
    for y in range(height):
        for x in range(width):
            red, green, blue, alpha = source[x, y]
            if alpha == 0:
                continue
            luminance = (0.299 * red + 0.587 * green + 0.114 * blue) / 255
            if luminance < OUTLINE_LUMINANCE:
                target[x, y] = (*style["outline"], alpha)
                continue
            form = min(1.0, max(0.0, (0.299 * red + 0.587 * green + 0.114 * blue - low) / max(1.0, high - low)))
            if metal:
                streak = ((x + y) / (width + height)) * 0.3           # a soft diagonal light across the piece
                banded = round(min(1.0, form * 0.8 + streak) * METAL_BANDS) / METAL_BANDS
                colour = ramp(style["metal"], banded)
                tint = 0.22 if source_id in WEAPONS else 0.42         # a hint of the original's own colour
            else:
                colour = ramp(style["cloth"], form ** 1.3)
                tint = 0.6
            saturation = colorsys.rgb_to_hsv(red / 255, green / 255, blue / 255)[1]
            weight = tint * smoothstep(0.38, 0.75, saturation)
            accent = pastel(red, green, blue, form)
            target[x, y] = (*(round(c + (a - c) * weight) for c, a in zip(colour, accent)), alpha)
    rim_light(out, image, style["rim"], style["outline"])
    sparkle(out, (width - 6, 5), style["badge"])
    return out


def rim_light(out: Image.Image, base: Image.Image, colour, outline) -> None:
    """A thin lit edge on the upper left."""
    width, height = base.size
    src, dst = base.load(), out.load()
    for y in range(height):
        for x in range(width):
            if src[x, y][3] < 128:
                continue
            if (y == 0 or src[x, y - 1][3] < 128) or (x == 0 or src[x - 1, y][3] < 128):
                r, g, b, a = dst[x, y]
                if (r, g, b) == outline:
                    continue
                dst[x, y] = (*(round(c + (t - c) * 0.6) for c, t in zip((r, g, b), colour)), a)


def sparkle(out: Image.Image, centre, colours) -> None:
    """A small four-point star in the upper right: the mark of the tier."""
    bright, tint = colours
    cx, cy = centre
    put = out.load()
    arms = {(0, 0): bright}
    for step, colour in ((1, bright), (2, tint)):
        for dx, dy in ((step, 0), (-step, 0), (0, step), (0, -step)):
            arms[(dx, dy)] = colour
    for (dx, dy), colour in arms.items():
        x, y = cx + dx, cy + dy
        if 0 <= x < out.width and 0 <= y < out.height:
            put[x, y] = (*colour, 255)


def write_swf(source_id: int, step: int, preview: Image.Image) -> None:
    source_name, target_name = f"{source_id:08d}", f"{source_id + 10 * step:08d}"
    raw = (SWF_DIR / f"ZhuangBei_{source_name}_info.swf").read_bytes()
    header, tags = read_tags(zlib.decompress(raw[8:]))
    rebuilt = []
    for code, data in tags:
        if code in (JPEG3, LOSSLESS2):
            data = encode_bitmap(code, decode_bitmap(code, data)[0], preview)
        elif code in (76, 82):
            data = data.replace(source_name.encode(), target_name.encode())
        rebuilt.append((code, data))
    body = write_tags(header, rebuilt)
    swf = b"CWS" + raw[3:4] + struct.pack("<I", len(body) + 8) + zlib.compress(body, 9)
    (SWF_DIR / f"ZhuangBei_{target_name}_info.swf").write_bytes(swf)


def preview_sheet(results: dict, path: Path) -> None:
    scale, cell = 4, 34 * 4 + 4
    columns = 14
    rows = ((len(SOURCE_IDS) + columns - 1) // columns) * 3
    sheet = Image.new("RGBA", (columns * cell, rows * cell), (54, 58, 72, 255))
    for number, source in enumerate(SOURCE_IDS):
        column, block = number % columns, number // columns
        for row, image in enumerate((original_icon(source), results[(source, QUASI)], results[(source, FINAL)])):
            sheet.alpha_composite(image.resize((34 * scale,) * 2, Image.NEAREST), (column * cell + 2, (block * 3 + row) * cell + 2))
    sheet.save(path)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--preview", type=Path)
    path = parser.parse_args().preview
    results = {(source, step): repaint(original_icon(source), source, step) for source in SOURCE_IDS for step in STYLES}
    if path:
        preview_sheet(results, path)
        print("preview", path)
        return
    for (source, step), image in results.items():
        write_swf(source, step, image)
    print("wrote", len(results), "icons")


if __name__ == "__main__":
    main()
