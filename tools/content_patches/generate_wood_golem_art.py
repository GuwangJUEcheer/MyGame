"""Paints the 木人 (the giant wooden golem of 千手柱间) with BytePlus ModelArk (Seedream 4.0), from a frame of the anime as the style and design reference
(image to image): python generate_wood_golem_art.py [attempts]   The key is read from ARK_API_KEY. The reference picture is kept out of git (output/).
"""
import base64
import json
import os
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / 'output/imagegen/wood-golem'
REFERENCE = ART / 'refs/anime-mokujin.jpg'
ENDPOINT = 'https://ark.ap-southeast.bytepluses.com/api/v3/images/generations'
MODEL = 'seedream-4-0-250828'
PROMPT = (
    'The giant wooden golem "Mokujin" of the Naruto anime, exactly as in the reference picture: a huge muscular humanoid made of dark green-brown wood, '
    'a stern gruff face with a heavy brow, a broad nose and small tusks, carved cracks and cross-hatched bark lines all over its skin, '
    'spiky hair of sharp bark shards, both hands pressed together in front of its chest in the ram seal, a wide hunched powerful stance. '
    'Draw it FULL BODY, from the head down to the feet, standing, seen straight from the front, filling the picture. '
    'Same flat anime cel shading, thick dark outlines and muted dark green colours as the reference. '
    'Plain pure black background, nothing else: no dragon, no ground, no trees, no leaves, no text, no watermark.'
)


def image_data(path: Path) -> str:
    return 'data:image/jpeg;base64,' + base64.b64encode(path.read_bytes()).decode()


def request_image(api_key: str) -> bytes:
    body = {'model': MODEL, 'image': [image_data(REFERENCE)], 'sequential_image_generation': 'disabled', 'prompt': PROMPT,
            'size': '1728x2304', 'response_format': 'b64_json', 'watermark': False}
    request = urllib.request.Request(ENDPOINT, data=json.dumps(body).encode(),
                                     headers={'Authorization': f'Bearer {api_key}', 'Content-Type': 'application/json'})
    with urllib.request.urlopen(request, timeout=300) as response:
        return base64.b64decode(json.load(response)['data'][0]['b64_json'])


# The standing picture chosen from the first attempts (originals/mokujin-2.png) is the design reference of every pose.
CHOSEN = ART / 'originals/mokujin-2.png'
POSES = {
    'walk': 'taking a heavy walking step forward with its right leg, arms hanging loose and swinging, body leaning slightly forward, hands NOT pressed together',
    'attack': 'swinging a huge overhead smash: both fists clasped together raised high above its head ready to slam down, body arched back, mouth open roaring',
    'hit': 'flinching from a blow: head thrown back, body recoiling backwards, one arm up in front of its face',
    'fallen': 'collapsing backwards, toppling over, arms flung out, off balance, falling to the ground',
}
POSE_PROMPT = (
    'The same giant wooden golem "Mokujin" as in the first reference picture (keep its face, spiky bark hair, cracked bark skin, colours and thick-outlined '
    'anime cel shading exactly), drawn FULL BODY seen from the front, in this pose: {pose}. '
    'The wood is DARK GREEN-GREY like the reference (never orange, never light brown). '
    'The background is plain PURE BLACK (never white, never grey), nothing else: no ground, no floor, no shadow, no trees, no leaves, no text, no watermark.'
)


def request_pose(api_key: str, pose: str) -> bytes:
    images = [image_data(CHOSEN.with_suffix('.png')).replace('image/jpeg', 'image/png'), image_data(REFERENCE)]
    body = {'model': MODEL, 'image': images, 'sequential_image_generation': 'disabled', 'prompt': POSE_PROMPT.format(pose=pose),
            'size': '1728x2304', 'response_format': 'b64_json', 'watermark': False}
    request = urllib.request.Request(ENDPOINT, data=json.dumps(body).encode(),
                                     headers={'Authorization': f'Bearer {api_key}', 'Content-Type': 'application/json'})
    with urllib.request.urlopen(request, timeout=300) as response:
        return base64.b64decode(json.load(response)['data'][0]['b64_json'])


def paint_poses(api_key: str) -> None:
    for name, pose in POSES.items():
        target = ART / 'originals' / f'pose-{name}.png'
        if not target.exists():
            target.write_bytes(request_pose(api_key, pose))
            print('Generated', target.name, flush=True)


def main(attempts: int) -> None:
    api_key = os.environ['ARK_API_KEY']
    (ART / 'originals').mkdir(parents=True, exist_ok=True)
    if CHOSEN.exists():
        paint_poses(api_key)
        return
    for number in range(1, attempts + 1):
        target = ART / 'originals' / f'mokujin-{number}.png'
        if not target.exists():
            target.write_bytes(request_image(api_key))
            print('Generated', target.name, flush=True)


if __name__ == '__main__':
    main(int(sys.argv[1]) if len(sys.argv) > 1 else 2)
