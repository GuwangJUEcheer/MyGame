"""Paints the five map backgrounds of the 木叶崩溃 arc with BytePlus ModelArk (Seedream 4.0), using backgrounds painted for the earlier story arcs as style
references: python generate_konoha_crush_backgrounds.py [stem ...]   Finished pictures are skipped; the key is read from ARK_API_KEY.
"""
import base64
import json
import os
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / 'output/imagegen/konoha-crush'
STORY_ARCS = ROOT / 'output/imagegen/story-arcs/originals'
ENDPOINT = 'https://ark.ap-southeast.bytepluses.com/api/v3/images/generations'
MODEL = 'seedream-4-0-250828'
# the backgrounds painted for the earlier story arcs that suit each scene best, used as style references (image to image)
STYLE_REFERENCES = {
    'konoha-main-gate': ('konoha-ruins', 'hokage-rock', 'defence-line'),
    'collapsed-street': ('konoha-ruins', 'defence-line', 'rain-tower'),
    'hokage-building': ('hokage-rock', 'konoha-ruins', 'chunin-arena'),
    'four-purple-flame': ('forest-of-death', 'orochimaru-lair', 'chunin-arena', 'valley-end'),
    'shukaku-rampage': ('wasteland-dojo', 'valley-end', 'crow-ruins'),
}

# stem -> what the picture shows
SCENES = {
    'konoha-main-gate': 'the great red wooden main gate of the Hidden Leaf Village with its tall village wall and green trees, at dusk, black smoke and falling embers rising behind it, an invasion just beginning',
    'collapsed-street': 'a street of the Hidden Leaf Village in ruins during an invasion: collapsed wooden shops and houses, rubble, small fires, drifting smoke, orange dusk sky',
    'hokage-building': 'the red rooftop of the Hokage Building of the Hidden Leaf Village under a huge dark violet barrier dome, roof tiles in the foreground, the burning village far below, dramatic sky',
    'four-purple-flame': 'a dark forest at night seen straight from the front: in the middle distance four tall dark pillars stand in a row joined by a wall of translucent purple-violet flame, eerie purple glow on the trees behind, and in the foreground only a plain flat dirt path running left to right',
    'shukaku-rampage': 'a devastated forest and hills torn by a giant sandstorm: huge sand dunes, snapped trees, deep claw marks in the ground, dusty yellow sky',
}
PROMPT = (
    'A wide painted 2D side-scrolling action game background of {scene}. '
    'Match the painting style, colours and level of detail of the reference images exactly: a hand-painted anime landscape from the Naruto world. '
    'A flat straight-on side view, NOT from above, NOT isometric, with NO stage, NO curtains, NO seats and NO frame: a flat horizontal ground line and a clear flat band of plain ground across the lower third where characters can walk, distant scenery behind it. '
    'No characters, no people, no text, no letters, no UI, no frame, no watermark.'
)


def reference_images(scene_stem: str) -> list[str]:
    return ['data:image/png;base64,' + base64.b64encode((STORY_ARCS / f'{stem}.png').read_bytes()).decode() for stem in STYLE_REFERENCES[scene_stem]]


def request_image(prompt: str, api_key: str, scene_stem: str) -> bytes:
    body = {'model': MODEL, 'image': reference_images(scene_stem), 'sequential_image_generation': 'disabled', 'prompt': prompt,
            'size': '2304x1536', 'response_format': 'b64_json', 'watermark': False}
    request = urllib.request.Request(ENDPOINT, data=json.dumps(body).encode(),
                                     headers={'Authorization': f'Bearer {api_key}', 'Content-Type': 'application/json'})
    with urllib.request.urlopen(request, timeout=300) as response:
        return base64.b64decode(json.load(response)['data'][0]['b64_json'])


def main(stems: list[str]) -> None:
    api_key = os.environ['ARK_API_KEY']
    (ART / 'originals').mkdir(parents=True, exist_ok=True)
    for stem, scene in SCENES.items():
        target = ART / 'originals' / f'{stem}.png'
        if (stems and stem not in stems) or target.exists():
            continue
        target.write_bytes(request_image(PROMPT.format(scene=scene), api_key, stem))
        print('Generated', target.name, flush=True)


if __name__ == '__main__':
    main(sys.argv[1:])



