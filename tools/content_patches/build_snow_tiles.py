"""The snow-and-ice ground tile set `snowice`: its pictures (cut from the model's textures, generate_snow_tiles.py) and its Tile record.

A ledge is a row of pieces. The record is the one of the 中界之谷 set (same sizes, anchors and foothold marks), so a map laid out with the old set is laid out the same here:

  edU   the two caps of a ledge's top (0 left, 1 right)        edD   the two caps of its underside
  enH0  the top strip: a snow cap on ice, 120x61, four pieces   enH1  the underside strip with icicles, 120x25, four pieces
  bsc   an ice-block filler, 120x61, five pieces

The four pieces of a strip are consecutive quarters of one 480-pixel strip that closes on itself, so laid in turn (0 1 2 3 0 1 ...) they join without a seam;
the fillers are one seamless block picture.

python build_snow_tiles.py [--preview sheet.png]     writes a picture of a sample ledge over a sky-blue ground
"""
from __future__ import annotations

import argparse
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack
from prepare_snow_movie_layers import GREEN_DISTANCE, background_mask

ART = Path(__file__).resolve().parents[2] / 'output/imagegen/snow-movie'
TILE_SET, SOURCE_SET = 'snowice', 'zhongjiezhigu'
TILE_W, TOP_H, UNDER_H, PERIOD = 120, 61, 25, 480
CAP_TOP, CAP_UNDER = (112, 57), (109, 26)
CAP_RADIUS = 16
SEAM = 0.25
FILL_VARIANTS, STRIP_VARIANTS = 5, 4


def keyed(name: str) -> Image.Image:
    """A texture on flat green as a picture with alpha: the green that touches the border is removed, the rest is de-spilled."""
    picture = Image.open(ART / f'tiles/{name}.png').convert('RGB')
    gone = Image.fromarray((background_mask(picture) * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3))
    alpha = np.asarray(gone.point(lambda value: 255 - value).filter(ImageFilter.GaussianBlur(0.8)), dtype=np.float32)
    rgb = np.asarray(picture, dtype=np.float32).copy()
    spill = np.clip(rgb[..., 1] - np.maximum(rgb[..., 0], rgb[..., 2]), 0, None)
    rgb[..., 1] -= spill * 0.85
    return Image.fromarray(np.dstack([np.clip(rgb, 0, 255), alpha]).astype(np.uint8), 'RGBA')


def solid(picture: Image.Image, level: int = 128) -> np.ndarray:
    return np.asarray(picture.getchannel('A')) > level


def closed_strip(picture: Image.Image, width: int, height: int) -> Image.Image:
    """The picture's solid band made to close on itself and scaled to width x height."""
    mask = solid(picture)
    rows, columns = np.nonzero(mask)
    band = picture.crop((columns.min(), rows.min(), columns.max() + 1, rows.max() + 1))
    return seamless(band).resize((width, height), Image.Resampling.LANCZOS)


def seamless(picture: Image.Image) -> Image.Image:
    """The right end is blended into the left one, so repeating the picture shows no seam."""
    array = np.asarray(picture, dtype=np.float32)
    total = array.shape[1]
    blend = max(2, int(total * SEAM))
    weight = np.linspace(0, 1, blend)[None, :, None]
    array = array[:, :total - blend].copy()
    array[:, :blend] = np.asarray(picture, dtype=np.float32)[:, :blend] * weight + np.asarray(picture, dtype=np.float32)[:, total - blend:] * (1 - weight)
    return Image.fromarray(np.clip(array, 0, 255).astype(np.uint8), picture.mode)


def flat_bottom(picture: Image.Image) -> Image.Image:
    """The picture cut above its lowest wavy edge, so the band ends in a straight line (and the next row joins it cleanly)."""
    mask = solid(picture)
    lowest = [np.nonzero(mask[:, column])[0].max() for column in range(mask.shape[1]) if mask[:, column].any()]
    return picture.crop((0, 0, picture.width, int(min(lowest)) - 2))


def top_strip() -> Image.Image:
    """The 480x61 strip of snow caps on ice."""
    band = closed_strip(flat_bottom(keyed('top')), PERIOD // 2, TOP_H)
    strip = Image.new('RGBA', (PERIOD, TOP_H))
    strip.paste(band, (0, 0))
    strip.paste(band, (PERIOD // 2, 0))
    return strip


def under_strip() -> Image.Image:
    """The 480x25 strip of ice blocks and icicles: the bottom of the model's strip, from its first icicle row on."""
    picture = keyed('under')
    mask = solid(picture, 200)
    # the sky above the blocks is not green: only the part from a little above the first row with a gap in it (the icicles) is cut
    gap_rows = [row for row in range(mask.shape[0] // 3, mask.shape[0]) if mask[row].mean() < 0.9 and mask[row].any()]
    first = gap_rows[0]
    band = picture.crop((0, max(0, first - 150), picture.width, min(picture.height, int(np.nonzero(mask.any(axis=1))[0].max()) + 1)))
    band = closed_strip(band, PERIOD // 2, UNDER_H)
    strip = Image.new('RGBA', (PERIOD, UNDER_H))
    strip.paste(band, (0, 0))
    strip.paste(band, (PERIOD // 2, 0))
    return strip


def fill_block() -> Image.Image:
    """One seamless 120x61 block of packed ice."""
    picture = Image.open(ART / 'tiles/fill.png').convert('RGBA')
    centre = picture.crop((picture.width // 4, picture.height // 4, picture.width * 3 // 4, picture.height * 3 // 4))
    wide = seamless(centre)
    tall = seamless(wide.transpose(Image.Transpose.TRANSPOSE)).transpose(Image.Transpose.TRANSPOSE)
    return tall.resize((TILE_W, TOP_H), Image.Resampling.LANCZOS)


def rounded(picture: Image.Image, *, left: bool, bottom: bool = False) -> Image.Image:
    """The picture with the corners of its outer end rounded (left or right end; the lower corners only, for the underside)."""
    mask = Image.new('L', picture.size, 255)
    draw = ImageDraw.Draw(mask)
    width, height = picture.size
    radius = CAP_RADIUS
    corners = ((0, height - 2 * radius, 2 * radius, height),) if bottom else ((0, 0, 2 * radius, 2 * radius), (0, height - 2 * radius, 2 * radius, height))
    for box in corners:
        x0, y0, x1, y1 = box
        draw.rectangle((x0, y0, x1, y1), fill=0)
        draw.pieslice((x0, y0, x1, y1), 0, 360, fill=255)
        # the square half toward the body stays opaque
        draw.rectangle((radius, y0, x1, y1), fill=255)
    if not left:
        mask = mask.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    result = picture.copy()
    result.putalpha(Image.fromarray(np.minimum(np.asarray(result.getchannel('A')), np.asarray(mask))))
    return result


def pictures() -> dict[str, Image.Image]:
    """Every piece of the set by class name."""
    top, under, block = top_strip(), under_strip(), fill_block()
    made = {}
    for variant in range(STRIP_VARIANTS):
        made[f'Tile_{TILE_SET}_enH0_{variant}'] = top.crop((variant * TILE_W, 0, (variant + 1) * TILE_W, TOP_H))
        made[f'Tile_{TILE_SET}_enH1_{variant}'] = under.crop((variant * TILE_W, 0, (variant + 1) * TILE_W, UNDER_H))
    for variant in range(FILL_VARIANTS):
        made[f'Tile_{TILE_SET}_bsc_{variant}'] = block.copy()
    cap = top.crop((0, 0, CAP_TOP[0], CAP_TOP[1])).resize(CAP_TOP, Image.Resampling.LANCZOS)
    made[f'Tile_{TILE_SET}_edU_0'] = rounded(cap, left=True)
    made[f'Tile_{TILE_SET}_edU_1'] = rounded(cap, left=False)
    cap_under = under.crop((0, 0, CAP_UNDER[0], CAP_UNDER[1])).resize(CAP_UNDER, Image.Resampling.LANCZOS)
    made[f'Tile_{TILE_SET}_edD_0'] = rounded(cap_under, left=True, bottom=True)
    made[f'Tile_{TILE_SET}_edD_1'] = rounded(cap_under, left=False, bottom=True)
    return made


def swf() -> bytes:
    return bundles.compile_swf(f'Tile_{TILE_SET}', pictures())


def tile_record(root):
    """The tile set's record: the 中界之谷 set's anchors and foothold marks for the five piece kinds that are used, pointing at the new pictures."""
    record = story.clone(unpack(fields(root['Tile'])[SOURCE_SET]))
    kept = ('bsc', 'edD', 'edU', 'enH0', 'enH1')
    record.dynamic[:] = [(kind, value) for kind, value in record.dynamic if kind in kept]
    for kind in kept:
        for variant, piece in fields(fields(record)[kind]).items():
            class_name = f'Tile_{TILE_SET}_{kind}_{variant}'
            put(piece, 'value', obj(swfName=f'Tile_{TILE_SET}', className=class_name))
    return record


def write_preview(sheet: Path) -> None:
    """A ledge of eight strip pieces with caps and underside, and a block of filler under it, over a pale-blue ground."""
    made = pictures()
    canvas = Image.new('RGBA', (1300, 420), (150, 200, 235, 255))
    base_y = 150
    for variant, x in enumerate(range(100, 100 + 9 * TILE_W, TILE_W)):
        canvas.alpha_composite(made[f'Tile_{TILE_SET}_enH0_{variant % 4}'], (x, base_y - TOP_H))
        canvas.alpha_composite(made[f'Tile_{TILE_SET}_enH1_{variant % 4}'], (x, base_y))
    canvas.alpha_composite(made[f'Tile_{TILE_SET}_edU_0'], (100 - 56, base_y - CAP_TOP[1]))
    canvas.alpha_composite(made[f'Tile_{TILE_SET}_edD_0'], (100 - 53, base_y))
    right = 100 + 9 * TILE_W
    canvas.alpha_composite(made[f'Tile_{TILE_SET}_edU_1'], (right - 56, base_y - CAP_TOP[1]))
    canvas.alpha_composite(made[f'Tile_{TILE_SET}_edD_1'], (right - 53, base_y))
    for row in range(3):
        for column in range(10):
            canvas.alpha_composite(made[f'Tile_{TILE_SET}_bsc_0'], (60 + column * TILE_W, 250 + row * TOP_H - (0 if row else 0)))
    canvas.convert('RGB').resize((2600, 840), Image.Resampling.LANCZOS).save(sheet)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--preview', type=Path)
    arguments = parser.parse_args()
    if arguments.preview:
        write_preview(arguments.preview)
    else:
        print(len(pictures()), 'pieces')


if __name__ == '__main__':
    main()
