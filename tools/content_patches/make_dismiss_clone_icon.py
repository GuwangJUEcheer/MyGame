"""The icon of 解除分身之术 (skill 9034): the 多重影分身之术 icon (9031) turned blue-grey, so the two read as a pair.

The icon swf is a single 34x34 JPEG with its class names; the copy has the skill id in those names replaced (same length)
and the picture recoloured. Run with --apply to write it next to the other skill icons.
"""
from __future__ import annotations

import argparse
import io
import struct
import zlib
from pathlib import Path

from PIL import Image, ImageEnhance, ImageOps

import build_fire_temple_gameplay as story
from gen_gear_icons import write_tags
from patch_tsuchikage_model import read_swf

SKILLS = story.LIVE / 'swf/Skill'
SOURCE_ID, NEW_ID = '0009031', '0009034'
DEFINE_BITS_JPEG3 = 35


def recolor(jpeg: bytes) -> bytes:
    """Grey the picture and tint it a cool blue, keeping its light and shade."""
    picture = ImageOps.grayscale(Image.open(io.BytesIO(jpeg)).convert('RGB'))
    tinted = ImageOps.colorize(ImageOps.autocontrast(picture), black=(10, 20, 45), white=(190, 225, 255), mid=(70, 110, 170))
    tinted = ImageEnhance.Contrast(tinted).enhance(1.1)
    out = io.BytesIO()
    tinted.save(out, 'JPEG', quality=95)
    return out.getvalue()


def build(template: bytes) -> bytes:
    header, tags = read_swf(template)
    rebuilt = []
    for code, payload in tags:
        if code == DEFINE_BITS_JPEG3:
            bitmap_id, alpha_offset = struct.unpack_from('<HI', payload)
            alpha = payload[6 + alpha_offset:]
            jpeg = recolor(payload[6:6 + alpha_offset])
            payload = struct.pack('<HI', bitmap_id, len(jpeg)) + jpeg + alpha
        rebuilt.append((code, payload))
    body = write_tags(header, rebuilt).replace(SOURCE_ID.encode(), NEW_ID.encode())
    return b'CWS' + template[3:4] + struct.pack('<I', len(body) + 8) + zlib.compress(body, 9)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    data = build((SKILLS / f'Skill_000_skill_{SOURCE_ID}.swf').read_bytes())
    target = SKILLS / f'Skill_000_skill_{NEW_ID}.swf'
    print(target.name, len(data), 'bytes')
    if apply:
        target.write_bytes(data)
        print('written')


if __name__ == '__main__':
    main()
