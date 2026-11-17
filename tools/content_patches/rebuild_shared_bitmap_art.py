"""Give every frame class of the 九尾 and 干柿鬼鲛 monster bundles its own bitmap.

The compiler had merged frames with identical pictures into one bitmap shared by several classes.
The pictures are read back from the installed swfs (each class name with its picture) and the
bundles are compiled again with add_nine_tails_chaos.compile_swf, which now keeps them distinct.

Run with --apply to write the live swfs (a backup must already exist).
"""
from __future__ import annotations

import argparse
import struct

import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
import build_iwagakure_art as art

BUNDLES = ('Mob_2100052', 'Mob_2100060', 'Mob_2100061')


def class_pictures(name: str) -> dict:
    """Every class name of an installed bundle with the bitmap it is bound to."""
    raw = (story.LIVE / f'swf/Mob/{name}.swf').read_bytes()
    _, tags = art.swf_parts(raw)
    images = {}
    for code, payload in tags:
        if code in art.BITMAP_TAGS:
            character, image = art.bitmap(code, payload)
            images[character] = image
    pictures = {}
    for code, payload in tags:
        if code != 76:
            continue
        offset = 2
        for _ in range(struct.unpack_from('<H', payload)[0]):
            character = struct.unpack_from('<H', payload, offset)[0]
            end = payload.index(b'\0', offset + 2)
            if character in images:
                pictures[payload[offset + 2:end].decode('ascii')] = images[character]
            offset = end + 1
    return pictures


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    for name in BUNDLES:
        pictures = class_pictures(name)
        swf = bundles.compile_swf(name, pictures)
        print(name, 'classes', len(pictures), 'bytes', len(swf))
        if apply:
            (story.LIVE / f'swf/Mob/{name}.swf').write_bytes(swf)
    print('applied' if apply else 'validated; use --apply to write')


if __name__ == '__main__':
    main()
