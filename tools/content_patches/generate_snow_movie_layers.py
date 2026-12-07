"""Paints the four map backgrounds of the 雪姬忍法帖 dungeon as the game's own kind of art: flat side-scrolling layers (BytePlus ModelArk, Seedream 5.5).

A game map is a stack of layers that scroll at different speeds: a sky gradient, a far strip, a middle strip and a near strip, each a soft hand-painted picture
without perspective and without outlines (see the layers of 波之国, extracted into output/imagegen/snow-movie/refs/game-layers/). Every map here gets those four.
The far, middle and near layers are painted on a flat green screen and keyed to transparency later.

python generate_snow_movie_layers.py [name ...]     names like map1_coast-far; no names = all sixteen; existing pictures are kept.
Pictures go to output/imagegen/snow-movie/layers/<map>-<layer>.png (git-ignored).
"""
import os
import sys
from concurrent.futures import ThreadPoolExecutor

from generate_snow_movie_art import ART, data, request

LAYER_SIZE = '2560x1440'
STYLE = ('A layer of a 2D side-scrolling online-game background, soft hand-painted game art exactly like the references: gentle painterly shading, simple shapes, '
         'soft edges, NO black outlines, NO perspective or depth, seen flat from the front, no characters, no text, no watermark. ')
GREEN = ' Paint it on a plain, flat, pure bright-green screen background (like a green screen) with no green anywhere in the scenery itself.'
REFERENCE = {'sky': 'game-layers/bozhiguo-2.png', 'far': 'game-layers/bozhiguo-1.png', 'mid': 'game-layers/grassySoil-2.png', 'near': 'game-layers/grassySoil-6.png'}
KIND = {
    'sky': 'The sky layer: it fills the whole picture, a smooth vertical gradient with a few very soft faint clouds, nothing else. ',
    'far': 'The far layer: a distant panorama strip across the middle of the picture that fades into haze at its bottom edge, flat and soft, lots of empty green space above and below it. ',
    'mid': 'The middle layer: a wide strip of nearer scenery in the lower half of the picture, a little more detailed than the far layer, flat bottom edge, empty green space above it. ',
    'near': 'The near layer: a low strip along the bottom of the picture with foreground details, flat bottom edge, empty green space above it, details only in the lowest fifth. ',
}
MAPS = {
    'map1_coast': {
        'sky': 'Dusk over the sea in the Land of Snow: lilac to soft pink to pale orange near the horizon.',
        'far': 'A frozen grey-blue sea with floating ice and distant snowy cliffs and a far rocky island.',
        'mid': 'Snowy rocky headlands and a few snow-laden pines along the shore, a wrecked wooden boat half buried in snow, a film-set tripod camera and a reflector board.',
        'near': 'Low snow drifts, dry grass tufts sticking out of the snow and a few ice shards.'},
    'map2_tunnel': {
        'sky': 'Pale winter daylight: pale blue at the top fading to white near the bottom.',
        'far': 'A range of far snowy mountains with dark pine forests at their feet.',
        'mid': 'A snow-covered rocky mountainside with a rough stone railway tunnel mouth hung with icicles, a railway embankment and a few pines.',
        'near': 'Snow-covered railway sleepers and rails along the bottom, snowy rocks and low pine branches.'},
    'map3_fortress': {
        'sky': 'The back wall of an ice-and-steel fortress interior: dark steel blue with a faint cold glow, smooth vertical gradient, no objects.',
        'far': 'Far steel girders, big pipes and the silhouettes of barred prison cells, hazy and dark blue.',
        'mid': 'Riveted steel wall panels with barred cells, catwalks, hanging blue lamps and frost on the steel.',
        'near': 'Thick pipes, valves and drifting steam along the bottom, with frosted steel floor plates.'},
    'map4_ice_wall': {
        'sky': 'The inside of a vast ice cave: deep teal blue at the top fading to pale cyan at the bottom, with a faint rainbow glow, no objects.',
        'far': 'A gigantic wall of ice glowing in soft rainbow colours stretching across the picture, hazy.',
        'mid': 'Clusters of tall pale-blue ice crystals and ice pillars, with a big brass-and-steel heat-generator machine with pipes and a glowing orange core in the middle.',
        'near': 'Small ice crystals and mist banks along the bottom of the picture.'},
}
NAMES = {f'{name}-{layer}': (name, layer) for name in MAPS for layer in KIND}


def paint(api_key: str, name: str) -> None:
    target = ART / f'layers/{name}.png'
    if target.exists():
        return
    map_name, layer = NAMES[name]
    target.parent.mkdir(parents=True, exist_ok=True)
    prompt = STYLE + KIND[layer] + MAPS[map_name][layer] + ('' if layer == 'sky' else GREEN) + ' The reference shows the game\'s own layer of this kind; match its look and softness.'
    target.write_bytes(request(api_key, [data(REFERENCE[layer])], prompt, LAYER_SIZE))
    print('Generated', target.name, flush=True)


def main(names: list[str]) -> None:
    unknown = [name for name in names if name not in NAMES]
    if unknown:
        raise SystemExit(f'Unknown layer(s): {unknown}; known: {list(NAMES)}')
    api_key = os.environ['ARK_API_KEY']
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(lambda name: paint(api_key, name), names or list(NAMES)))


if __name__ == '__main__':
    main(sys.argv[1:])
