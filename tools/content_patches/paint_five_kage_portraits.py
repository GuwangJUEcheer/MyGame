"""The world-boss listing pictures of the five 四战 Kage (Effect_Wang_15-19), painted in the anime style of a group picture of the five.

The listing shows one 174x116 picture per boss. Seedream paints each Kage in cel-shaded anime style, standing in his own battlefield
(the battlefield painting is the only reference: the model refuses to draw anyone it recognises from a picture, so the Kage are described in words,
see generate_five_kage_art.py). The picture is scaled to 174x116 and written as the swf the listing already names.

python paint_five_kage_portraits.py [--apply]
  without --apply   paints the missing pictures into output/imagegen/five-kage-redo/portraits/ and writes a preview sheet
  --apply           writes the five swfs (the old ones are kept once as *.swf.bak-kage-style)
"""
import argparse
import base64
import os
import shutil
import urllib.error
from concurrent.futures import ThreadPoolExecutor

from PIL import Image

import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from generate_five_kage_art import ART, KAGE
from generate_snow_movie_art import request

BATTLEFIELDS = story.LIVE.parents[1] / 'output/imagegen/five-kage-battlefield/originals'
PORTRAIT_SIZE, PAINT_SIZE = (174, 116), '2304x1536'
# kage -> (listing index, battlefield painting)
LISTING = {
    'tsunade': ('15', 'hokage-field'), 'gaara': ('16', 'kazekage-field'), 'raikage': ('17', 'raikage-field'),
    'onoki': ('18', 'tsuchikage-field'), 'mei': ('19', 'mizukage-field'),
}
STYLE = ('A widescreen anime screenshot in soft cel-shaded television-anime style: clean dark outlines, flat colours with gentle shading, a painted background. '
         'The character stands in the middle of the picture, seen from the knees up, strong heroic pose, looking toward the viewer, filling about two thirds of the '
         'picture height. The background is the scene of the reference picture (keep its place and colours), no other people, no text, no watermark. The character: ')


def painting(kage: str):
    return ART / f'portraits/{kage}.png'


def paint(api_key: str, kage: str) -> None:
    target = painting(kage)
    if target.exists():
        return
    target.parent.mkdir(parents=True, exist_ok=True)
    scene = 'data:image/png;base64,' + base64.b64encode((BATTLEFIELDS / f'{LISTING[kage][1]}.png').read_bytes()).decode()
    try:
        target.write_bytes(request(api_key, [scene], STYLE + KAGE[kage], PAINT_SIZE))
    except urllib.error.HTTPError as refusal:
        print('REFUSED', kage, refusal.read()[:160], flush=True)
        return
    print('Generated', target.name, flush=True)


def write_preview() -> None:
    sheet = Image.new('RGB', (PORTRAIT_SIZE[0] * 5, PORTRAIT_SIZE[1]))
    for column, kage in enumerate(LISTING):
        sheet.paste(Image.open(painting(kage)).convert('RGB').resize(PORTRAIT_SIZE, Image.Resampling.LANCZOS), (column * PORTRAIT_SIZE[0], 0))
    sheet.resize((sheet.width * 2, sheet.height * 2), Image.Resampling.LANCZOS).save(ART / 'portraits/preview.png')


def apply() -> None:
    for kage, (index, _) in LISTING.items():
        target = story.LIVE / f'swf/Effect/Effect_Wang_{index}.swf'
        backup = target.with_name(target.name + '.bak-kage-style')
        if not backup.exists():
            shutil.copyfile(target, backup)
        picture = Image.open(painting(kage)).convert('RGBA').resize(PORTRAIT_SIZE, Image.Resampling.LANCZOS)
        target.write_bytes(art.single_swf(picture, f'Effect_Wang_{index}'))
        print('written', target.name)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--apply', action='store_true')
    api_key = os.environ['ARK_API_KEY']
    if parser.parse_args().apply:
        return apply()
    with ThreadPoolExecutor(5) as pool:
        list(pool.map(lambda kage: paint(api_key, kage), LISTING))
    if all(painting(kage).exists() for kage in LISTING):
        write_preview()


if __name__ == '__main__':
    main()
