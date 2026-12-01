"""Paints a full-body 须佐能乎 for the avatar effect (BytePlus ModelArk, Seedream 4.0), in the style of the game's own purple 须佐 (image to image).

python generate_susanoo_art.py <form> [pose ...]   form: stage (须佐一/二阶段) or complete (完全体须佐能乎); no pose = all of them.
Existing pictures are kept (delete one to paint it again). The key is read from ARK_API_KEY. Pictures go to output/imagegen/susanoo/originals/<form>-<pose>.png.
"""
import base64
import json
import os
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ART = Path(__file__).resolve().parents[2] / 'output/imagegen/susanoo'
ENDPOINT = 'https://ark.ap-southeast.bytepluses.com/api/v3/images/generations'
MODEL = 'seedream-4-0-250828'
THREADS = 3

FORMS = {
    'stage': ('a towering armoured samurai spirit warrior built of glowing translucent purple chakra, ribbed armour plates over a ribcage, broad shoulders with '
              'pointed shoulder guards, a horned helmet face with glowing eyes, two big armoured arms and clenched fists, a long purple blade held in one hand, '
              'legs and feet visible', 'stage-ref.png'),
    'complete': ('a towering armoured samurai spirit warrior built of glowing translucent purple chakra, a heavily armoured body with tall feather-like plate wings '
                 'behind its back, a long purple katana in one hand and a small gourd with a bow at the waist, flowing robe, legs and feet visible', 'complete-ref.png'),
}
POSES = {
    'stand': 'standing upright, seen from the front-side, calm and menacing, sword held low beside its leg',
    'stand_b': 'standing upright, chest slightly raised as it breathes in, sword held low beside its leg',
    'walk_a': 'taking a heavy stride forward with its right leg, sword held low, body leaning slightly forward',
    'walk_b': 'taking a heavy stride forward with its left leg, sword held low, body leaning slightly forward',
    'attack_wind': 'winding up a slash: the sword drawn back behind its head with both hands, body twisted back',
    'attack_cut': 'at the moment of a huge horizontal sword slash: the blade fully extended forward at waist height, body lunging forward',
    'stab_wind': 'crouching with the sword pulled back at its hip, tip pointing forward, ready to thrust',
    'stab_thrust': 'lunging forward with a straight sword thrust, the blade fully extended forward, front leg bent',
    'hit': 'recoiling from a blow: head thrown back, body leaning backwards, one arm raised',
    'dead': 'collapsing backwards onto the ground, arms flung out, fading away',
}
PROMPT = (
    'The 须佐能乎 (Susanoo) of the Naruto anime: {form}. Keep exactly the glowing translucent purple colour, soft outer glow, thin outlines and cel-shaded anime '
    'style of the reference picture, but draw it as a clean, sharp, high-detail FULL BODY figure from the helmet down to the feet, whole figure completely inside the '
    'picture with empty black margins all around, in this pose: {pose}. '
    'Plain pure BLACK background, nothing else: no ground, no floor, no text, no watermark, no other characters.'
)


def image_data(path: Path) -> str:
    return 'data:image/png;base64,' + base64.b64encode(path.read_bytes()).decode()


def paint(api_key: str, form: str, pose: str) -> None:
    target = ART / f'originals/{form}-{pose}.png'
    if target.exists():
        return
    description, reference = FORMS[form]
    images = [image_data(ART / 'refs' / reference)]
    stand = ART / f'originals/{form}-stand.png'
    if pose != 'stand' and stand.exists():
        images.append(image_data(stand))
    prompt = PROMPT.format(form=description, pose=POSES[pose])
    if len(images) == 2:
        prompt += ' The second reference is the same figure standing: keep its face, armour, proportions and colours exactly.'
    body = {'model': MODEL, 'image': images, 'sequential_image_generation': 'disabled', 'prompt': prompt,
            'size': '2304x1728' if pose in ('attack_cut', 'stab_thrust', 'dead') else '1728x2304', 'response_format': 'b64_json', 'watermark': False}
    request = urllib.request.Request(ENDPOINT, data=json.dumps(body).encode(),
                                     headers={'Authorization': f'Bearer {api_key}', 'Content-Type': 'application/json'})
    with urllib.request.urlopen(request, timeout=300) as response:
        target.write_bytes(base64.b64decode(json.load(response)['data'][0]['b64_json']))
    print('Generated', target.name, flush=True)


def main(form: str, names: list[str]) -> None:
    if form not in FORMS:
        raise SystemExit(f'form must be one of {list(FORMS)}')
    unknown = [name for name in names if name not in POSES]
    if unknown:
        raise SystemExit(f'Unknown pose(s): {unknown}; known: {list(POSES)}')
    api_key = os.environ['ARK_API_KEY']
    with ThreadPoolExecutor(THREADS) as pool:
        list(pool.map(lambda name: paint(api_key, form, name), names or list(POSES)))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
