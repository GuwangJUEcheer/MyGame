"""Paints the textures of the snow dungeon's ground tiles (BytePlus ModelArk, Seedream 5.5); build_snow_tiles.py cuts them into the tile set.

  top    the surface of a ledge: a snow cap on packed ice, seen from the side, on pure green above the snow line
  under  the underside of a ledge: dark blue ice with hanging icicles, on pure green below
  fill   packed ice blocks, to fill the ground under a ledge

python generate_snow_tiles.py [name ...]     existing pictures are kept. The key is read from ARK_API_KEY.
Pictures go to output/imagegen/snow-movie/tiles/<name>.png (git-ignored).
"""
import os
import sys
from concurrent.futures import ThreadPoolExecutor

from generate_snow_movie_art import ART, request

SIZE = '2304x1728'
STYLE = ('Hand-painted cartoon game tileset art in a clean, bright, slightly chunky side-scrolling platformer style, no characters, no text, no watermark. ')
TEXTURES = {
    'top': STYLE + 'A wide horizontal strip of the top of a floating ledge made of snow and ice, seen straight from the side: a thick white snow cap with a gently bumpy upper line, '
                   'soft pale-blue shadows in the snow, and below it packed pale-blue ice with a few thin cracks. The strip runs the whole width of the picture, left to right, '
                   'and looks the same at both ends so it can repeat; it is about one quarter of the picture high and sits in the middle. Everything above the snow line is pure flat green.',
    'under': STYLE + 'A wide horizontal strip of the underside of a floating ledge of ice, seen straight from the side: deep blue-white ice with short hanging icicles of different '
                     'lengths along the bottom edge, running the whole width of the picture, left to right, looking the same at both ends so it can repeat; about one fifth of the '
                     'picture high, in the middle. Everything below the icicles is pure flat green.',
    'fill': STYLE + 'A flat seamless texture of packed blocks of pale-blue and white ice with thin cracks and a few frozen snow patches, filling the whole picture edge to edge, '
                    'no border, no perspective, the same at all four edges so it can repeat.',
}


def paint(api_key: str, name: str) -> None:
    target = ART / f'tiles/{name}.png'
    if target.exists():
        return
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(request(api_key, [], TEXTURES[name], SIZE))
    print('Generated', target.name, flush=True)


def main(names: list[str]) -> None:
    unknown = [name for name in names if name not in TEXTURES]
    if unknown:
        raise SystemExit(f'Unknown texture(s): {unknown}; known: {list(TEXTURES)}')
    api_key = os.environ['ARK_API_KEY']
    with ThreadPoolExecutor(3) as pool:
        list(pool.map(lambda name: paint(api_key, name), names or list(TEXTURES)))


if __name__ == '__main__':
    main(sys.argv[1:])
