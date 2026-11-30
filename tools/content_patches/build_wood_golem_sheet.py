"""Builds the 木人's 16-pose sprite sheet (4 x 4 cells of 256 px) from the five pictures Seedream painted (generate_wood_golem_art.py):
standing, walking, the overhead smash, the flinch and the fall. The black background is removed from the border inwards (so the dark body stays) and only the body's one connected piece is kept (no specks).

  cells 0-3 stand (breathing)   4-7 move   8-11 attack   12 hit   13-15 fall

python build_wood_golem_sheet.py   writes tools/client_src/art/wood_golem/wood-golem.png
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
PAINTED = ROOT / 'output/imagegen/wood-golem/originals'
SHEET = ROOT / 'tools/client_src/art/wood_golem/wood-golem.png'
CELL, COLUMNS = 256, 4
FOOT_X, FOOT_Y = CELL // 2, 230          # where add_four_war_zone.sheet_art anchors the feet
BODY_HEIGHT = 215                        # the standing golem's height in a cell
THIN_LINE, JOIN_GAP = 9, 15               # black thinner than THIN_LINE pixels is a line of the body; pieces within JOIN_GAP of the body are body, farther ones are specks
BACKGROUND_BELOW = 9                     # the painted black is 5 or less, the dark outlines of the body are 12 or more: below 9, joined to the border, is background


def flood(mask: Image.Image, seeds) -> np.ndarray:
    """The pieces of the mask (255) that the seed points belong to, as a boolean array."""
    work = mask.copy()
    for seed in seeds:
        if work.getpixel(seed) == 255:
            ImageDraw.floodfill(work, seed, 128)
    return np.asarray(work) == 128


def as_mask(flags: np.ndarray) -> Image.Image:
    return Image.fromarray((flags * 255).astype(np.uint8))


def cut_out(path: Path) -> Image.Image:
    picture = Image.open(path).convert('RGB')
    width, height = picture.size
    dark = as_mask(np.asarray(picture).max(axis=2) < BACKGROUND_BELOW)
    border = [(x, y) for x in range(width) for y in (0, height - 1)] + [(x, y) for y in range(height) for x in (0, width - 1)]
    outside = flood(dark, border)
    # only broad black counts as background: deep shadows and lines of the body that reach the edge are thin, and an opening removes them
    broad = np.asarray(as_mask(outside).filter(ImageFilter.MinFilter(THIN_LINE)).filter(ImageFilter.MaxFilter(THIN_LINE))) > 0
    body = ~(outside & broad)
    rows, columns = np.nonzero(body)
    nearest = np.argmin((rows - rows.mean()) ** 2 + (columns - columns.mean()) ** 2)
    joined = flood(as_mask(body).filter(ImageFilter.MaxFilter(JOIN_GAP)), [(int(columns[nearest]), int(rows[nearest]))])
    alpha = as_mask(body & joined).filter(ImageFilter.GaussianBlur(1.2))
    result = picture.convert('RGBA')
    result.putalpha(alpha)
    return result.crop(result.getchannel('A').point(lambda value: 255 if value > 40 else 0).getbbox())


def matched_colour(figure: Image.Image, reference: Image.Image) -> Image.Image:
    """The figure with its average colour brought to the reference's (the model paints some poses lighter)."""
    def average(picture):
        pixels = np.asarray(picture)
        return pixels[..., :3][pixels[..., 3] > 128].mean(axis=0)
    gain = average(reference) / average(figure)
    pixels = np.asarray(figure).astype(np.float32)
    pixels[..., :3] = np.clip(pixels[..., :3] * gain, 0, 255)
    return Image.fromarray(pixels.astype(np.uint8), 'RGBA')


def place(figure: Image.Image, scale: float, *, lift=0, shift=0, turn=0.0, stretch=1.0, opacity=1.0) -> Image.Image:
    """One cell: the figure at this scale standing on the foot point (feet at its bottom edge), lifted/shifted/turned/stretched."""
    width = min(CELL - 6, max(1, round(figure.width * scale)))
    fitted = width / figure.width
    size = (width, max(1, round(figure.height * fitted * stretch)))
    piece = figure.resize(size, Image.Resampling.LANCZOS)
    cell = Image.new('RGBA', (CELL, CELL), (0, 0, 0, 0))
    cell.alpha_composite(piece, (FOOT_X - size[0] // 2 + shift, FOOT_Y - size[1] - lift))
    if turn:
        cell = cell.rotate(turn, center=(FOOT_X + shift, FOOT_Y), resample=Image.Resampling.BICUBIC)
    if opacity < 1:
        cell.putalpha(cell.getchannel('A').point(lambda value: round(value * opacity)))
    return cell


def build() -> Image.Image:
    stand, walk, attack, hit, fallen = (cut_out(PAINTED / f'{name}.png') for name in ('mokujin-2', 'pose-walk', 'pose-attack', 'pose-hit', 'pose-fallen'))
    walk, attack, hit, fallen = (matched_colour(figure, stand) for figure in (walk, attack, hit, fallen))
    scale = BODY_HEIGHT / stand.height
    mirrored = walk.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    cells = [
        *(place(stand, scale, stretch=breath) for breath in (1.0, 1.012, 1.022, 1.012)),
        place(walk, scale), place(stand, scale, lift=3), place(mirrored, scale), place(stand, scale, lift=3),
        place(stand, scale, stretch=0.96), place(attack, scale, shift=4), place(attack, scale, shift=10, stretch=1.03), place(stand, scale, shift=4),
        place(hit, scale, shift=-8),
        place(hit, scale, shift=-14, turn=8), place(fallen, scale, opacity=1.0), place(fallen, scale, opacity=0.9),
    ]
    sheet = Image.new('RGBA', (CELL * COLUMNS, CELL * COLUMNS), (0, 0, 0, 0))
    for index, cell in enumerate(cells):
        sheet.alpha_composite(cell, ((index % COLUMNS) * CELL, (index // COLUMNS) * CELL))
    return sheet


if __name__ == '__main__':
    build().save(SHEET)
    print('wrote', SHEET)
