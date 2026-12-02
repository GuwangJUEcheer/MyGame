"""Pull the frames of an existing Mob swf out as PNGs (the style references for the image model) and lay them out as one contact sheet.

    python extract_mob_refs.py 1000024            -> movie_expansion/references/mob_1000024/<class>.png and mob_1000024_sheet.png
"""
from __future__ import annotations

import struct
import sys
import zlib
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT.parent
sys.path.insert(0, str(GAME / "tools" / "content_patches"))
from gen_gear_icons import JPEG3, LOSSLESS2, decode_bitmap, read_tags  # noqa: E402

SYMBOL_CLASS = 76


def frames_of(swf: Path) -> dict[str, Image.Image]:
    raw = swf.read_bytes()
    body = zlib.decompress(raw[8:]) if raw[:3] == b"CWS" else raw[8:]
    _, tags = read_tags(body)
    images = {}
    for code, data in tags:
        if code in (JPEG3, LOSSLESS2):
            character, image = decode_bitmap(code, data)
            images[character] = image
    names = {}
    for code, data in tags:
        if code == SYMBOL_CLASS:
            count = struct.unpack_from("<H", data, 0)[0]
            offset = 2
            for _ in range(count):
                character = struct.unpack_from("<H", data, offset)[0]
                end = data.index(b"\0", offset + 2)
                names[data[offset + 2:end].decode()] = character
                offset = end + 1
    return {name: images[character] for name, character in names.items() if character in images}


def contact_sheet(frames: dict[str, Image.Image], columns: int = 7) -> Image.Image:
    order = sorted(frames)
    cell = max(max(image.size) for image in frames.values())
    rows = (len(order) + columns - 1) // columns
    sheet = Image.new("RGB", (columns * cell, rows * cell), (255, 255, 255))
    for index, name in enumerate(order):
        image = frames[name]
        sheet.paste(image, ((index % columns) * cell, (index // columns) * cell), image)
    return sheet


def main() -> None:
    template = sys.argv[1]
    swf = GAME / "www" / "act_web_nya_208_isolated" / "swf" / "Mob" / f"Mob_{template}.swf"
    frames = frames_of(swf)
    target = ROOT / "references" / f"mob_{template}"
    target.mkdir(parents=True, exist_ok=True)
    for name, image in frames.items():
        image.save(target / f"{name}.png")
    contact_sheet(frames).save(target.parent / f"mob_{template}_sheet.png")
    print(len(frames), "frames:", sorted({name.split('_', 2)[2].rsplit('_', 1)[0] for name in frames}), next(iter(frames.values())).size)


if __name__ == "__main__":
    main()
