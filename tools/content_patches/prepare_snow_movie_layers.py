"""Turns the painted green-screen layers of the 雪姬忍法帖 maps (generate_snow_movie_layers.py) into game-ready layer pictures.

For each map: sky, far, mid, near.
  sky   stays opaque, scaled to a tileable strip
  far / mid / near   the green that touches the picture's border becomes transparent (green inside the scenery is only de-spilled),
                     the empty rows around the scenery are cropped, and the picture is scaled and made to repeat seamlessly left to right
Pictures go to output/imagegen/snow-movie/ready/<map>-<layer>.png (git-ignored).

python prepare_snow_movie_layers.py [--preview sheet.png]
"""
from __future__ import annotations

import argparse
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ART = Path(__file__).resolve().parents[2] / 'output/imagegen/snow-movie'
MAPS = ('map1_coast', 'map2_tunnel', 'map3_fortress', 'map4_ice_wall')
LAYERS = ('sky', 'far', 'mid', 'near')
TILE_WIDTH = {'sky': 1024, 'far': 1600, 'mid': 1600, 'near': 1280}   # width of one repeat, in game pixels
SEAM = 0.12                      # share of the width over which the two ends are blended
GREEN_DISTANCE = 70              # colour distance from the screen's own green that still counts as screen


MARKER = (255, 0, 255)


def screen_colour(picture: Image.Image) -> np.ndarray:
    """The flat green of the picture: the median of the greenest points along its border."""
    width, height = picture.size
    points = [(x, y) for x in range(0, width, 8) for y in (0, height - 1)] + [(x, y) for y in range(0, height, 8) for x in (0, width - 1)]
    colours = np.array([picture.getpixel(point) for point in points], dtype=np.float32)
    greenness = colours[:, 1] - np.maximum(colours[:, 0], colours[:, 2])
    return np.median(colours[np.argsort(greenness)[-max(1, len(points) // 10):]], axis=0)


def background_mask(picture: Image.Image) -> np.ndarray:
    """Pixels that look like the green screen and are connected to the border: a flood fill from the border points that are screen-coloured
    (a picture's scenery may touch the border too, and a fill that starts inside it would eat it)."""
    flooded = picture.copy()
    width, height = picture.size
    green = screen_colour(picture)
    seeds = [(x, y) for x in range(0, width, 40) for y in (0, height - 1)] + [(x, y) for y in range(0, height, 40) for x in (0, width - 1)]
    for seed in seeds:
        near_green = np.linalg.norm(np.array(flooded.getpixel(seed), dtype=np.float32) - green) < GREEN_DISTANCE
        if near_green and flooded.getpixel(seed) != MARKER:
            ImageDraw.floodfill(flooded, seed, MARKER, thresh=GREEN_DISTANCE)
    return np.all(np.asarray(flooded) == MARKER, axis=2)


def keyed(path: Path) -> Image.Image:
    picture = Image.open(path).convert('RGB')
    gone = Image.fromarray((background_mask(picture) * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3))     # eat the fringe
    alpha = np.asarray(Image.eval(gone, lambda value: 255 - value).filter(ImageFilter.GaussianBlur(0.8)), dtype=np.float32)
    rgb = np.asarray(picture, dtype=np.float32).copy()
    spill = np.clip(rgb[..., 1] - np.maximum(rgb[..., 0], rgb[..., 2]), 0, None)
    rgb[..., 1] -= spill * 0.85                                              # de-spill: green may not exceed red or blue
    return Image.fromarray(np.dstack([np.clip(rgb, 0, 255), alpha]).astype(np.uint8), 'RGBA')


def cropped(picture: Image.Image) -> Image.Image:
    box = picture.getchannel('A').point(lambda value: 255 if value > 40 else 0).getbbox()
    return picture.crop((0, box[1], picture.width, box[3]))


def seamless(picture: Image.Image) -> Image.Image:
    """The right end is blended into the left one, so repeating the picture shows no seam."""
    array = np.asarray(picture, dtype=np.float32)
    width = array.shape[1]
    blend = max(2, int(width * SEAM))
    head, tail = array[:, :blend], array[:, width - blend:]
    weight = np.linspace(0, 1, blend)[None, :, None]
    array = array[:, :width - blend].copy()
    array[:, :blend] = head * weight + tail * (1 - weight)
    return Image.fromarray(np.clip(array, 0, 255).astype(np.uint8), picture.mode)


def ready(map_name: str, layer: str) -> Image.Image:
    path = ART / f'layers/{map_name}-{layer}.png'
    if layer == 'sky':
        sky = Image.open(path).convert('RGB')
        return seamless(sky.resize((TILE_WIDTH['sky'] * 2, round(sky.height * TILE_WIDTH['sky'] * 2 / sky.width)), Image.Resampling.LANCZOS))\
            .resize((TILE_WIDTH['sky'], round(sky.height * TILE_WIDTH['sky'] / sky.width)), Image.Resampling.LANCZOS)
    picture = cropped(keyed(path))
    scale = TILE_WIDTH[layer] / (picture.width * (1 - SEAM))
    return seamless(picture).resize((TILE_WIDTH[layer], round(picture.height * scale)), Image.Resampling.LANCZOS)


def write_all() -> dict[tuple[str, str], Image.Image]:
    target = ART / 'ready'
    target.mkdir(exist_ok=True)
    result = {}
    for map_name in MAPS:
        for layer in LAYERS:
            picture = ready(map_name, layer)
            picture.save(target / f'{map_name}-{layer}.png')
            result[(map_name, layer)] = picture
            print(map_name, layer, picture.size)
    return result


def write_preview(sheet: Path, pictures: dict) -> None:
    """Each map: the four layers stacked on top of each other, repeated twice, over a checkerboard."""
    rows = []
    for map_name in MAPS:
        canvas = Image.new('RGBA', (2 * 1600, 700), (255, 0, 255, 255))
        sky = pictures[(map_name, 'sky')].convert('RGBA')
        for x in range(0, canvas.width, sky.width):
            canvas.alpha_composite(sky.resize((sky.width, 700)), (x, 0))
        for layer, bottom in (('far', 560), ('mid', 640), ('near', 700)):
            picture = pictures[(map_name, layer)]
            for x in range(0, canvas.width, picture.width):
                canvas.alpha_composite(picture, (x, bottom - picture.height))
        rows.append(canvas.resize((canvas.width // 3, canvas.height // 3)))
    full = Image.new('RGB', (rows[0].width, sum(row.height for row in rows)))
    for index, row in enumerate(rows):
        full.paste(row.convert('RGB'), (0, index * rows[0].height))
    full.save(sheet)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--preview', type=Path)
    arguments = parser.parse_args()
    pictures = write_all()
    if arguments.preview:
        write_preview(arguments.preview, pictures)


if __name__ == '__main__':
    main()
