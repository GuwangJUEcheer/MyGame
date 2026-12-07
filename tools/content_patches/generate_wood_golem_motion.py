"""Paints the extra 木人 poses that make its animations continuous (BytePlus ModelArk, Seedream 4.0), in the style of the poses already painted
by generate_wood_golem_art.py: every request carries the chosen standing picture, the anime frame and the nearest existing pose as references.

python generate_wood_golem_motion.py [pose ...]     no names = every pose; existing pictures are kept (delete one to paint it again).
The key is read from ARK_API_KEY. Pictures go to output/imagegen/wood-golem/originals/motion-<pose>.png (git-ignored).
"""
import base64
import json
import os
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from generate_wood_golem_art import ART, CHOSEN, ENDPOINT, MODEL, POSE_PROMPT, REFERENCE, image_data

ORIGINALS = ART / 'originals'
THREADS = 3

# name: (what the golem does, the existing picture closest to it, which is shown to the painter as a style and proportion reference)
POSES = {
    'stand_in': ('standing in the ram-seal stance of the first reference, breathing IN: chest swelled, shoulders raised a little, head slightly up, '
                 'hands pressed together in front of its chest', CHOSEN),
    'stand_out': ('standing in the ram-seal stance of the first reference, breathing OUT: shoulders lowered and a little slumped, head slightly lowered, '
                  'knees slightly bent, hands pressed together in front of its chest', CHOSEN),
    'walk_left': ('taking a heavy walking step forward with its LEFT leg (left leg forward, right leg behind), arms hanging loose and swinging opposite to the legs, '
                  'body leaning slightly forward, hands NOT pressed together', ORIGINALS / 'pose-walk.png'),
    'walk_pass_a': ('in the middle of a heavy walking stride: both legs close together passing each other, the right foot lifted off the ground, body at its highest, '
                    'arms hanging loose, hands NOT pressed together', ORIGINALS / 'pose-walk.png'),
    'walk_pass_b': ('in the middle of a heavy walking stride: both legs close together passing each other, the left foot lifted off the ground, body leaning a little '
                    'the other way, arms hanging loose, hands NOT pressed together', ORIGINALS / 'pose-walk.png'),
    'attack_crouch': ('winding up for an overhead smash: body crouching low and leaning back, knees bent, both fists clasped together pulled back low beside its hip, '
                      'jaw clenched', ORIGINALS / 'pose-attack.png'),
    'attack_slam': ('the moment of impact of an overhead smash: body bent far forward, both clasped fists slammed down at ground level in front of its feet, '
                    'head lowered forward, mouth open roaring', ORIGINALS / 'pose-attack.png'),
    'attack_recover': ('recovering after a smash: body straightening up, the clasped fists swinging back up in front of its chest, breathing heavily, '
                       'mouth slightly open', ORIGINALS / 'pose-attack.png'),
    'sweep_back': ('winding up a wide horizontal arm sweep: torso twisted, one huge arm drawn far back behind its body, the other arm forward, '
                   'weight on the back leg', ORIGINALS / 'pose-attack.png'),
    'sweep_mid': ('in the middle of a wide horizontal arm sweep: one huge arm swinging across in front of its body at waist height, torso turning, '
                  'leaning forward', ORIGINALS / 'pose-attack.png'),
    'sweep_end': ('at the end of a wide horizontal arm sweep: the arm fully extended to the side at shoulder height, body twisted, off balance and leaning '
                  'into the swing. Draw the golem SMALLER in the picture so that the whole body and the outstretched arm with its hand are completely inside the '
                  'picture with empty black space all around, nothing touching or cut by the edge, no stick or weapon', ORIGINALS / 'pose-attack.png'),
    'hit_back': ('after being struck a second time: body bent forward holding its chest with one hand, head down, shoulders hunched', ORIGINALS / 'pose-hit.png'),
    'die_stagger': ('staggering backwards after a heavy blow: body leaning far back, knees buckling, arms swinging up, mouth open', ORIGINALS / 'pose-hit.png'),
    'die_kneel': ('dropping to its knees: one knee on the ground, head hanging low, both arms hanging limply, body slumped', ORIGINALS / 'pose-fallen.png'),
    'die_lying': ('lying flat on its back on the ground, motionless and defeated, arms spread out, the whole body horizontal', ORIGINALS / 'pose-fallen.png'),
}


def png_data(path: Path) -> str:
    return image_data(path).replace('image/jpeg', 'image/png')


def paint(api_key: str, name: str) -> None:
    target = ORIGINALS / f'motion-{name}.png'
    if target.exists():
        return
    pose, nearest = POSES[name]
    images = [png_data(CHOSEN), image_data(REFERENCE)] + ([png_data(nearest)] if nearest != CHOSEN else [])
    prompt = POSE_PROMPT.format(pose=pose) + (
        ' The second reference is the anime frame; the third shows an already painted pose of this same golem whose drawing style, proportions and colours '
        'must be matched exactly.' if len(images) == 3 else '')
    body = {'model': MODEL, 'image': images, 'sequential_image_generation': 'disabled', 'prompt': prompt,
            'size': '1728x2304', 'response_format': 'b64_json', 'watermark': False}
    request = urllib.request.Request(ENDPOINT, data=json.dumps(body).encode(),
                                     headers={'Authorization': f'Bearer {api_key}', 'Content-Type': 'application/json'})
    with urllib.request.urlopen(request, timeout=300) as response:
        target.write_bytes(base64.b64decode(json.load(response)['data'][0]['b64_json']))
    print('Generated', target.name, flush=True)


def main(names: list[str]) -> None:
    api_key = os.environ['ARK_API_KEY']
    unknown = [name for name in names if name not in POSES]
    if unknown:
        raise SystemExit(f'Unknown pose(s): {unknown}; known: {list(POSES)}')
    with ThreadPoolExecutor(THREADS) as pool:
        list(pool.map(lambda name: paint(api_key, name), names or list(POSES)))


if __name__ == '__main__':
    main(sys.argv[1:])
