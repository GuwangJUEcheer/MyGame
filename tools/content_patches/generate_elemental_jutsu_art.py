"""Paints one picture per new elemental jutsu with BytePlus ModelArk (Seedream 4.0): python generate_elemental_jutsu_art.py [stem ...]

Seedream cannot make transparent pictures or a 16-frame sheet, so each jutsu is ONE effect on a flat magenta background (keyed out later by
add_elemental_jutsu.py) and the frames are animated by code. Finished pictures are skipped. The key is read from ARK_API_KEY, never written to disk.
"""
import base64
import json
import os
import sys
import urllib.request

from prepare_elemental_jutsu_art import ART, EFFECTS

ENDPOINT = 'https://ark.ap-southeast.bytepluses.com/api/v3/images/generations'
MODEL = 'seedream-4-0-250828'
PROMPT = (
    'A single game skill effect illustration for the Naruto ninjutsu {name}: {design}. '
    'Original Naruto anime ninjutsu effect style, bold glowing cel-shaded energy, saturated colours, crisp smooth shapes, high resolution, '
    'NOT pixel art, NOT 3D, NOT photoreal. ONE single effect centred in the picture with generous empty margin all round. '
    'The whole background is one flat uniform bright magenta colour with no gradient, no ground, no smoke, no text, no letters, no numbers, '
    'no frame, no grid, no watermark. No character, no person. The effect itself contains no magenta or pink.'
)


def request_image(prompt: str, api_key: str) -> bytes:
    body = {'model': MODEL, 'prompt': prompt, 'size': '2048x2048', 'response_format': 'b64_json', 'watermark': False}
    request = urllib.request.Request(ENDPOINT, data=json.dumps(body).encode(),
                                     headers={'Authorization': f'Bearer {api_key}', 'Content-Type': 'application/json'})
    with urllib.request.urlopen(request, timeout=300) as response:
        return base64.b64decode(json.load(response)['data'][0]['b64_json'])


def main(stems: list[str]) -> None:
    api_key = os.environ['ARK_API_KEY']
    (ART / 'singles').mkdir(parents=True, exist_ok=True)
    for stem, (_, name, design) in EFFECTS.items():
        target = ART / 'singles' / f'{stem}.png'
        if (stems and stem not in stems) or target.exists():
            continue
        prompt = PROMPT.format(name=name, design=design.split('; about')[0])
        target.write_bytes(request_image(prompt, api_key))
        print('Generated', target.name, flush=True)


if __name__ == '__main__':
    main(sys.argv[1:])
