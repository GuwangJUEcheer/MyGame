"""The world-boss listing pictures (the page that shows whether a boss is alive) of the four-war Kage, 角都, 飞段, 鬼鲛, the two masked 带土, 六道带土 and 仙人兜 are the screenshots the user chose.
The swf number is not the list index: Etc.effects.wangBossPic maps the list index to the swf (e.g. 角都, list entry 7, shows Effect_Wang_12).

Only the pictures change, not the models or any numbers: each screenshot is cut to the listing's 3:2 shape around the face, scaled to 174x116
and written as the Effect_Wang_<number> swf the listing already names. The screenshots are kept in output/imagegen/five-kage-redo/listing/.

python use_listing_screenshots.py [--apply]
  without --apply   writes a preview sheet next to the screenshots
  --apply           writes the swfs (each old one is kept once as *.swf.bak-listing-photos)
"""
import argparse
import shutil
from pathlib import Path

from PIL import Image

import build_iwagakure_art as art
import build_fire_temple_gameplay as story

LISTING = story.LIVE.parents[1] / 'output/imagegen/five-kage-redo/listing'
PORTRAIT_SIZE = (174, 116)
# swf number -> (screenshot, crop box left, top, right, bottom); every box is 3:2 and keeps the face
PHOTOS = {
    '12': ('kakuzu.jpg', (0, 100, 900, 700)),
    '13': ('hidan.jpg', (0, 0, 545, 363)),
    '14': ('kisame.jpg', (0, 0, 349, 233)),
    '20': ('obito-orange-mask.jpg', (0, 110, 750, 610)),
    '21': ('obito-white-mask.jpg', (0, 20, 512, 361)),
    '15': ('tsunade.jpg', (0, 0, 519, 346)),
    '16': ('gaara.jpg', (40, 0, 547, 338)),
    '17': ('raikage.jpg', (20, 0, 282, 175)),
    '18': ('onoki.jpg', (100, 0, 1180, 720)),
    '19': ('mei.jpg', (0, 60, 1440, 1020)),
    '22': ('obito-six-paths.jpg', (0, 20, 523, 369)),
    '23': ('sage-kabuto.jpeg', (160, 0, 1120, 640)),         # stops above the screenshot's watermark
}


def portrait(index: str) -> Image.Image:
    name, box = PHOTOS[index]
    picture = Image.open(LISTING / name).convert('RGB').crop(box)
    return picture.resize(PORTRAIT_SIZE, Image.Resampling.LANCZOS).convert('RGBA')


def write_preview() -> Path:
    sheet = Image.new('RGB', (PORTRAIT_SIZE[0] * len(PHOTOS), PORTRAIT_SIZE[1]))
    for column, index in enumerate(PHOTOS):
        sheet.paste(portrait(index).convert('RGB'), (column * PORTRAIT_SIZE[0], 0))
    target = LISTING / 'preview.png'
    sheet.resize((sheet.width * 2, sheet.height * 2), Image.Resampling.LANCZOS).save(target)
    return target


def apply() -> None:
    for index in PHOTOS:
        target = story.LIVE / f'swf/Effect/Effect_Wang_{index}.swf'
        backup = target.with_name(target.name + '.bak-listing-photos')
        if not backup.exists():
            shutil.copyfile(target, backup)
        target.write_bytes(art.single_swf(portrait(index), f'Effect_Wang_{index}'))
        print('written', target.name)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--apply', action='store_true')
    if parser.parse_args().apply:
        return apply()
    print(write_preview())


if __name__ == '__main__':
    main()
