"""Generate the world-Boss panel portraits of 角都 and 飞段 with the image model.

The API key is read from the OPENAI_IMAGE_API_KEY environment variable and is
never written to disk.
"""
import os

from generate_fire_temple_npcs import request_image
from prepare_fire_temple import ART, MODEL

PORTRAIT_STYLE = (
    'Anime screenshot style close-up bust portrait, like the Naruto Shippuden TV anime, '
    'dramatic lighting, face and shoulders filling the whole frame, 3:2 landscape, '
    'clean cel shading, detailed eyes. No text, no logo, no watermark, no border, no gore.'
)
PORTRAITS = {
    'wang-kakuzu': 'Kakuzu of the Akatsuki: tall rogue ninja with stitched dark skin, cold green-and-red eyes, '
                   'grey hood, a Takigakure forehead protector with a horizontal scratch through its waterfall symbol (NOT the leaf symbol), '
                   'black face mask covering nose and mouth, black cloak with red clouds, '
                   'a few black thread tentacles at the edge. Menacing, calculating gaze.',
    'wang-hidan': 'Hidan of the Akatsuki: slicked-back silver hair, magenta eyes, confident sneering grin, '
                  'open black cloak with red clouds, Jashin triple-circle pendant on his chest, '
                  'a red three-bladed scythe edge in the corner. Arrogant, wild expression.',
}


def main() -> None:
    api_key = os.environ['OPENAI_IMAGE_API_KEY']
    for stem, subject in PORTRAITS.items():
        target = ART / 'originals' / f'{stem}.png'
        if target.exists():
            continue
        job = dict(prompt=f'{PORTRAIT_STYLE}\n{subject}', model=MODEL, size='1536x1024',
                   quality='high', output_format='png', background='opaque')
        target.write_bytes(request_image(job, api_key))
        print('Generated', target, flush=True)


if __name__ == '__main__':
    main()
