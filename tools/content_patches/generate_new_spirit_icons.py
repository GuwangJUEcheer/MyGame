"""Generate the item icons of the two new Sharingan spirits with the image model.

The API key is read from the OPENAI_IMAGE_API_KEY environment variable and is
never written to disk.
"""
import os

from generate_fire_temple_npcs import request_image
from prepare_fire_temple import ART, MODEL

ICON_STYLE = (
    'Game inventory item icon for a Naruto RPG: one round glossy glass soul orb, centered, filling the frame, '
    'thick coloured rim with a bright specular highlight, a stylized chibi cartoon creature portrait inside the orb, '
    'bold dark outlines, saturated colours, simple shapes that stay readable at 34x34 pixels. '
    'Same look as a collectible soul-orb set. Transparent background, no text, no frame, no shadow, no watermark.'
)
ICONS = {
    'spirit-diyuanyu': 'Inside the orb: a Kakuzu Earth Grudge Fear creature, a white theatrical mask with red '
                       'flame markings on a tangle of black threads. Rim colour: crimson and black.',
    'spirit-yanjia': 'Inside the orb: a rock-armoured earth scarab beetle with a cracked brown stone shell and '
                     'glowing amber eyes. Rim colour: amber gold and brown.',
}


def main() -> None:
    api_key = os.environ['OPENAI_IMAGE_API_KEY']
    for stem, subject in ICONS.items():
        target = ART / 'originals' / f'{stem}.png'
        if target.exists():
            continue
        job = dict(prompt=f'{ICON_STYLE}\n{subject}', model=MODEL, size='1024x1024',
                   quality='high', output_format='png', background='transparent')
        target.write_bytes(request_image(job, api_key))
        print('Generated', target, flush=True)


if __name__ == '__main__':
    main()
