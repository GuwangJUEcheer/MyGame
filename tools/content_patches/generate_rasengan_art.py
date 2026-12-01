"""Paints the 仙法 rasengan effects (BytePlus ModelArk, Seedream 5.5) from the anime pictures the owner supplied (image to image).

python generate_rasengan_art.py [picture ...]     no names = every picture; existing pictures are kept (delete one to paint it again).
  big_ball      仙法·超大玉螺旋丸: the huge swirling blue-white sphere        (refs: ref-a, ref-c)
  shuriken      仙法螺旋手里剑 in flight: the glowing white-blue shuriken      (refs: ref-d, ref-b)
  dome          the hit: a translucent blue-white hemisphere around the target with needles inside      (refs: ref-a)
  dome_burst    the end of the hit: the needles shooting out of the hemisphere      (refs: ref-a)
The key is read from ARK_API_KEY. Pictures go to output/imagegen/rasengan/originals/<name>.png on pure black (git-ignored);
the references are in output/imagegen/rasengan/refs/ (ref-a.webp is converted to ref-a.png on first use).
"""
import base64
import json
import os
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image

ART = Path(__file__).resolve().parents[2] / 'output/imagegen/rasengan'
ENDPOINT = 'https://ark.ap-southeast.bytepluses.com/api/v3/images/generations'
MODEL = 'dola-seedream-5-5-261028'
THREADS = 4
SIZE = '2048x2048'

LOOK = ('Naruto anime special-effect style: clean, simple, cartoon-like but luminous, TRANSLUCENT blue-white energy (light sky blue, white-hot core, '
        'a few thin dark-blue swirl lines like the reference). NO characters, NO people, NO text, NO watermark, NO ground, NO background scenery. '
        'The effect alone, centred, on a plain pure BLACK background.')
PICTURES = {
    # name: (references, what to paint)
    'big_ball': (('ref-a.png', 'ref-c.png'),
                 'A huge perfectly round sphere of swirling chakra wind, like the big blue ball in the first reference: pale translucent sky-blue with a bright white glow '
                 'in the middle, thin dark swirl lines curving around it, and a faint ring of white wind streaks around it as in the second reference. '),
    'shuriken': (('ref-d.png', 'ref-b.png'),
                 'The spinning wind shuriken in flight, drawn like the first reference: a big FAT, THICK, solid glowing white-hot pinwheel, two wide curved blades twisted '
                 'together into an S-shaped swirl around a blinding white core (like a yin-yang swirl), the blades broad and heavy, not thin; only the outer edge fades '
                 'into a soft translucent pale blue glow. The second reference only shows its glow. '),
    'dome': (('ref-a.png',),
             'A translucent half-sphere dome of blue-white chakra standing on the ground like a bubble, big enough to swallow a whole person, pale see-through sky-blue '
             'glass-like surface with bright rim light as the sphere in the reference, and inside it hundreds of thin white needles flying in every direction. '
             'Seen from the front, the flat bottom of the half-sphere at the lower edge of the picture. '),
    'big_ball_small': (('big_ball.png',),
                       'The same swirling blue-white chakra sphere as the reference, drawn in the same style, but SMALL: a third of its size, just forming, centred, with a few '
                       'white wind streaks being drawn inward toward it. '),
    'big_ball_mid': (('big_ball.png',),
                     'The same swirling blue-white chakra sphere as the reference, drawn in the same style, but two thirds of its size and still growing, centred, white wind '
                     'streaks spiralling inward toward it. '),
    'big_ball_burst': (('big_ball.png',),
                       'The moment the sphere of the reference hits its target and explodes: a huge blinding white flash in the middle, a bright translucent blue-white shockwave ring '
                       'expanding outward, thin white wind streaks radiating in every direction, same style and colours as the reference, centred. '),
    'dome_small': (('dome.png',),
                   'The same translucent half-sphere dome as the reference, in the same style, but SMALL, a third of its size, just rising from a bright white flash on the ground, '
                   'a few needles inside, flat bottom at the lower edge. '),
    'dome_mid': (('dome.png',),
                 'The same translucent half-sphere dome as the reference, in the same style, but two thirds of its size and still growing, with needles inside it, flat bottom '
                 'at the lower edge. '),
    'dome_burst': (('ref-a.png',),
                   'The end of a chakra explosion: a fading translucent blue-white half-sphere dome whose surface is cracking open while hundreds of thin white needles '
                   'shoot out of it in every direction, leaving thin streaks. Pale and see-through, as the sphere in the reference. Flat bottom of the half-sphere at the lower edge. '),
}


def reference(name: str) -> str:
    path = ART / 'refs' / name
    if not path.exists() and (ART / 'originals' / name).exists():
        path = ART / 'originals' / name         # an already painted picture is a reference too
    if not path.exists():
        Image.open(path.with_suffix('.webp')).convert('RGB').save(path)
    return 'data:image/png;base64,' + base64.b64encode(path.read_bytes()).decode()


def request(api_key: str, images: list[str], prompt: str, size: str = SIZE) -> bytes:
    body = {'model': MODEL, 'image': images, 'prompt': prompt,
            'size': size, 'response_format': 'b64_json', 'watermark': False}
    call = urllib.request.Request(ENDPOINT, data=json.dumps(body).encode(),
                                  headers={'Authorization': f'Bearer {api_key}', 'Content-Type': 'application/json'})
    for attempt in range(3):          # the service sometimes fails once and works on the next call
        try:
            with urllib.request.urlopen(call, timeout=300) as response:
                return base64.b64decode(json.load(response)['data'][0]['b64_json'])
        except OSError:
            if attempt == 2:
                raise


def paint(api_key: str, name: str) -> None:
    target = ART / f'originals/{name}.png'
    if target.exists():
        return
    references, what = PICTURES[name]
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(request(api_key, [reference(ref) for ref in references], what + LOOK))
    print('Generated', target.name, flush=True)


def main(names: list[str]) -> None:
    unknown = [name for name in names if name not in PICTURES]
    if unknown:
        raise SystemExit(f'Unknown picture(s): {unknown}; known: {list(PICTURES)}')
    api_key = os.environ['ARK_API_KEY']
    with ThreadPoolExecutor(THREADS) as pool:
        list(pool.map(lambda name: paint(api_key, name), names or list(PICTURES)))


if __name__ == '__main__':
    main(sys.argv[1:])
