"""Paints one picture per new elemental jutsu with BytePlus ModelArk (Seedream 4.0): python generate_elemental_jutsu_art.py [stem ...]

Seedream cannot make transparent pictures or a 16-frame sheet, so each jutsu is ONE effect on a flat magenta background (keyed out later by
add_elemental_jutsu.py) and the frames are animated by code. Finished pictures are skipped. The key is read from ARK_API_KEY, never written to disk.
"""
import base64
import json
import os
import sys
import urllib.request

from build_effect_reference_library import references_for
from prepare_elemental_jutsu_art import ART, EFFECTS

ENDPOINT = 'https://ark.ap-southeast.bytepluses.com/api/v3/images/generations'
MODEL = 'seedream-4-0-250828'
PROMPT = (
    'A single game skill effect for the Naruto ninjutsu {name}: {design}. '
    'Match the rendering style of the reference images exactly: luminous additive-blend spell VFX, glowing particles and sparkles, thin light rings and light streaks, '
    'soft bloom, a white-hot bright core fading into the element colour, semi-transparent energy with soft edges, a limited palette for the one element. '
    'NOT cartoon, NOT cel-shaded, NO outlines, NO painted faces or animals, NO solid realistic objects, NOT pixel art, NOT 3D render. '
    'ONE single effect centred in the picture, fully inside the picture, at about 60 percent of the picture width, with generous empty margin all round. '
    'The whole background is pure solid black, never white and never grey, with nothing on it: no ground, no smoke, no text, no letters, no numbers, no frame, no grid, no watermark. '
    'No character, no person.'
)
# the game's own effects, as style references: the biggest pictures of the element from the reference library
# (build_effect_reference_library.py), a different skill each; the five elements in the order of EFFECTS, four jutsu each
ELEMENT_ORDER = ('fire', 'water', 'wind', 'thunder', 'wood')
REFERENCES_PER_JUTSU = 3


def reference_images(element: int) -> list[str]:
    pictures = references_for(ELEMENT_ORDER[element], REFERENCES_PER_JUTSU)
    return ['data:image/png;base64,' + base64.b64encode(path.read_bytes()).decode() for path in pictures]

def request_image(prompt: str, api_key: str, element: int) -> bytes:
    body = {'model': MODEL, 'image': reference_images(element), 'sequential_image_generation': 'disabled', 'prompt': prompt, 'size': '2048x2048', 'response_format': 'b64_json', 'watermark': False}
    request = urllib.request.Request(ENDPOINT, data=json.dumps(body).encode(),
                                     headers={'Authorization': f'Bearer {api_key}', 'Content-Type': 'application/json'})
    with urllib.request.urlopen(request, timeout=300) as response:
        return base64.b64decode(json.load(response)['data'][0]['b64_json'])


def main(stems: list[str]) -> None:
    api_key = os.environ['ARK_API_KEY']
    (ART / 'singles').mkdir(parents=True, exist_ok=True)
    for index, (stem, (_, name, design)) in enumerate(EFFECTS.items()):
        target = ART / 'singles' / f'{stem}.png'
        if (stems and stem not in stems) or target.exists():
            continue
        prompt = PROMPT.format(name=name, design=design.split('; about')[0])
        target.write_bytes(request_image(prompt, api_key, index // 4))
        print('Generated', target.name, flush=True)


if __name__ == '__main__':
    main(sys.argv[1:])






