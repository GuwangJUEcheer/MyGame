"""Build the 白眼 page's banner swf (UISwf_BaiYan1) from a Byakugan close-up picture.

The swf is a copy of the 柔拳 panel's picture swf (one bitmap and the class that exports
it) with the class renamed to UISwf_BaiYan1_Image and the bitmap replaced by the picture, cropped to
the banner size.

usage: build_byakugan_banner.py <picture> [--apply]
"""
import argparse
import struct
import zlib
from pathlib import Path

from PIL import Image

import build_fire_temple_gameplay as story
from build_purple_susanoo import encode_jpeg3
from gen_gear_icons import JPEG3, write_tags
from patch_tsuchikage_model import read_swf

SWF_FOLDER = story.LIVE / 'swf/UISwf'
TEMPLATE = SWF_FOLDER / 'UISwf_RouQuan.swf'
TARGET = SWF_FOLDER / 'UISwf_BaiYan1.swf'
TEMPLATE_NAME, NAME = b'UISwf_RouQuan', b'UISwf_BaiYan1'
BANNER_SIZE = (408, 201)      # the swf's shape is 408x201: a smaller bitmap leaves its bottom rows smeared from the last pixel row


def cover(picture: Image.Image, size: tuple[int, int]) -> Image.Image:
    """Scale the picture to fill the size, cropping the overflow around its centre."""
    scale = max(size[0] / picture.width, size[1] / picture.height)
    scaled = picture.resize((round(picture.width * scale), round(picture.height * scale)), Image.Resampling.LANCZOS)
    left, top = (scaled.width - size[0]) // 2, (scaled.height - size[1]) // 2
    return scaled.crop((left, top, left + size[0], top + size[1]))


def build_banner(picture_path: Path) -> Image.Image:
    picture = Image.open(picture_path).convert('RGBA')
    return cover(picture, BANNER_SIZE)


def banner_swf(banner: Image.Image) -> bytes:
    data = TEMPLATE.read_bytes()
    header, tags = read_swf(data)
    rebuilt = [(code, encode_jpeg3(struct.unpack_from('<H', payload)[0], banner) if code == JPEG3 else payload)
               for code, payload in tags]
    body = write_tags(header, rebuilt).replace(TEMPLATE_NAME, NAME)
    return b'CWS' + data[3:4] + struct.pack('<I', len(body) + 8) + zlib.compress(body, 9)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('picture', type=Path)
    parser.add_argument('--apply', action='store_true')
    arguments = parser.parse_args()
    banner = build_banner(arguments.picture)
    swf = banner_swf(banner)
    if arguments.apply:
        TARGET.write_bytes(swf)
    print('written' if arguments.apply else 'validated', len(swf))
    banner.save(Path(__file__).with_name('byakugan-banner-preview.png'))


if __name__ == '__main__':
    main()
