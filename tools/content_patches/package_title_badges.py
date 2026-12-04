"""Put the six finished title badges (build_title_badges.py) into Effect_PaiHangBang.swf, in place.

Symbols Effect_PaiHangBang_25..30 keep their class names, ids, shapes and 141 x 26 canvas; only the picture inside each changes.
Every other symbol is left byte for byte as it was. The live swf is backed up first; the result is read back from the written bytes and checked.

python package_title_badges.py                 dry run: build, verify, write nothing
python package_title_badges.py --apply         back up and write the live swf
python package_title_badges.py --sheet PNG     contact sheet of ALL 31 titles read back from the swf as it would be (or is) on disk
"""
from __future__ import annotations

import argparse
import io
import shutil
import struct
import sys
import zlib
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import build_byakugan_rank_title as base  # noqa: E402
import build_title_badges as badges  # noqa: E402

FIRST_SYMBOL = 25
CANVAS = (141, 26)
BACKUP = base.SWF.with_suffix(".swf.before-title-badges.bak")


def banner_png(image: Image.Image) -> bytes:
    """The badge on the swf's 141 x 26 canvas (a 25-row donor gets a transparent row at the bottom, where the old picture ended)."""
    canvas = Image.new("RGBA", CANVAS, (0, 0, 0, 0))
    canvas.paste(image, (0, 0))
    return base.png_bytes(canvas)


def replace_bitmaps(data: bytes, pictures: dict[str, bytes]) -> bytes:
    header, tags = base.read_swf(data)
    known = base.symbols(tags)
    bitmap_of = {known[name] - 2: png for name, png in pictures.items()}          # a symbol's sprite is id n, its shape n-1, its bitmap n-2
    rebuilt = []
    for code, payload in tags:
        if code == base.JPEG3:
            bitmap_id, length = struct.unpack_from("<HI", payload)
            if bitmap_id in bitmap_of:
                payload = struct.pack("<HI", bitmap_id, len(bitmap_of[bitmap_id])) + bitmap_of[bitmap_id] + payload[6 + length:]
        rebuilt.append((code, payload))
    body = base.write_tags(header, rebuilt)
    return b"CWS" + data[3:4] + struct.pack("<I", len(body) + 8) + zlib.compress(body, 9)


def bitmaps_of(data: bytes) -> dict[str, bytes]:
    """symbol name -> the raw tag payload of its picture."""
    _, tags = base.read_swf(data)
    by_id = {struct.unpack_from("<H", payload)[0]: payload for code, payload in tags if code == base.JPEG3}
    return {name: by_id[sprite - 2] for name, sprite in base.symbols(tags).items()}


def verify(before: bytes, after: bytes, pictures: dict[str, bytes]) -> list[str]:
    problems = []
    old, new = bitmaps_of(before), bitmaps_of(after)
    if set(old) != set(new):
        problems.append("the symbol list changed")
    for name in old:
        if name in pictures:
            length = struct.unpack_from("<I", new[name], 2)[0]
            if Image.open(io.BytesIO(new[name][6:6 + length])).tobytes() != Image.open(io.BytesIO(pictures[name])).tobytes():
                problems.append(f"{name} does not read back as the new picture")
        elif old[name] != new[name]:
            problems.append(f"{name} was not supposed to change")
    _, tags_before = base.read_swf(before)
    _, tags_after = base.read_swf(after)
    if [code for code, _ in tags_before] != [code for code, _ in tags_after]:
        problems.append("the tag sequence changed")
    return problems


def contact_sheet(data: bytes, path: Path) -> None:
    """All 31 titles as the swf holds them, two columns, the six new ones framed in gold."""
    pictures = bitmaps_of(data)
    zoom, pad, columns = 3, 10, 2
    width, height = CANVAS[0] * zoom, CANVAS[1] * zoom
    count = len(pictures)
    sheet = Image.new("RGBA", (columns * (width + pad) + pad, ((count + 1) // columns) * (height + pad) + pad), (24, 24, 32, 255))
    draw = ImageDraw.Draw(sheet)
    for index in range(count):
        payload = pictures[f"Effect_PaiHangBang_{index}"]
        picture = Image.open(io.BytesIO(payload[6:6 + struct.unpack_from("<I", payload, 2)[0]])).convert("RGBA")
        x, y = pad + (index % columns) * (width + pad), pad + (index // columns) * (height + pad)
        sheet.alpha_composite(picture.resize((width, height), Image.Resampling.LANCZOS), (x, y))
        if index >= FIRST_SYMBOL:
            draw.rectangle((x - 4, y - 4, x + width + 3, y + height + 3), outline=(255, 210, 60, 255), width=2)
    sheet.save(path)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--sheet", type=Path)
    arguments = parser.parse_args()
    before = base.SWF.read_bytes()
    pictures = {f"Effect_PaiHangBang_{FIRST_SYMBOL + index}": banner_png(badges.build(badge, badges.FONT_KEY)) for index, badge in enumerate(badges.BADGES)}
    after = replace_bitmaps(before, pictures)
    problems = verify(before, after, pictures)
    print(f"swf {len(before)} -> {len(after)} bytes;", "verified, no problems" if not problems else "PROBLEMS:\n  " + "\n  ".join(problems))
    if problems:
        sys.exit(1)
    if arguments.apply:
        if not BACKUP.exists():
            shutil.copyfile(base.SWF, BACKUP)
        base.SWF.write_bytes(after)
        print("written; backup", BACKUP.name)
    if arguments.sheet:
        contact_sheet(after, arguments.sheet)


if __name__ == "__main__":
    main()
