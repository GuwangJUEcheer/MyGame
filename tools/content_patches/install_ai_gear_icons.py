"""Pack model-painted PNGs into equipment SWFs; no image API calls or game-data writes.

Run with a Pillow-enabled Python. Default prepares and checks all 54 files of one batch (--art-dir, --steps: 1 2 is
130/140, 3 4 is 150/160).
Pass --apply to back up and replace the runtime SWFs after every file passes.
"""
import argparse
import hashlib
import json
import shutil
import struct
import zlib
from datetime import datetime
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from gen_gear_icons import (
    JPEG3, LOSSLESS2, SOURCE_IDS, SWF_DIR,
    decode_bitmap, encode_bitmap, read_tags, write_tags,
)

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "output/imagegen/gear-130-140"


def read_swf(path):
    raw = path.read_bytes()
    if raw[:3] != b"CWS":
        raise ValueError(f"Unsupported SWF signature: {path.name}")
    body = zlib.decompress(raw[8:])
    if struct.unpack_from("<I", raw, 4)[0] != len(body) + 8:
        raise ValueError(f"Invalid SWF length: {path.name}")
    header, tags = read_tags(body)
    return raw, header, tags


def inventory_icon(path):
    with Image.open(path) as source:
        if min(source.size) < 512 or "A" not in source.getbands():
            raise ValueError(f"Expected a full-size PNG with native alpha: {path.name}")
        image = source.convert("RGBA")
    alpha = image.getchannel("A")
    if alpha.getextrema()[0] != 0 or alpha.getextrema()[1] < 200:
        raise ValueError(f"Invalid transparency: {path.name}")
    box = alpha.point(lambda value: 255 if value >= 16 else 0).getbbox()
    if box is None:
        raise ValueError(f"Empty generated image: {path.name}")
    image = image.crop(box)
    image.thumbnail((32, 32), Image.Resampling.LANCZOS)
    icon = Image.new("RGBA", (34, 34))
    icon.alpha_composite(image, ((34 - image.width) // 2, (34 - image.height) // 2))
    return icon


def prepare_item(item, packed_dir, icon_dir, art):
    item_id = item["id"]
    target = ROOT / item["swf"]
    if target.parent.resolve() != SWF_DIR.resolve():
        raise ValueError("Unexpected equipment output directory")
    raw, header, tags = read_swf(target)
    bitmaps = [(code, data) for code, data in tags if code in (JPEG3, LOSSLESS2)]
    if len(bitmaps) != 1:
        raise ValueError(f"Expected exactly one bitmap: {target.name}")
    character, previous = decode_bitmap(*bitmaps[0])
    if previous.size != (34, 34):
        raise ValueError(f"Unexpected runtime icon dimensions: {target.name}")
    icon = inventory_icon(art / "originals" / f"{item_id:08d}.png")
    bitmap = encode_bitmap(LOSSLESS2, character, icon)
    rebuilt = [(LOSSLESS2, bitmap) if code in (JPEG3, LOSSLESS2) else (code, data)
               for code, data in tags]
    body = write_tags(header, rebuilt)
    symbol = f"ZhuangBei_{item_id:08d}_info_icon".encode()
    if symbol not in body:
        raise ValueError(f"Equipment class missing: {target.name}")
    packed = b"CWS" + raw[3:4] + struct.pack("<I", len(body) + 8) + zlib.compress(body, 9)
    destination = packed_dir / target.name
    destination.write_bytes(packed)
    _, checked_header, checked_tags = read_swf(destination)
    checked_bitmaps = [(c, d) for c, d in checked_tags if c in (JPEG3, LOSSLESS2)]
    checked_character, checked_icon = decode_bitmap(*checked_bitmaps[0])
    if checked_character != character or checked_icon.size != (34, 34):
        raise ValueError(f"Bitmap round trip failed: {target.name}")
    original_other = [(c, d) for c, d in tags if c not in (JPEG3, LOSSLESS2)]
    checked_other = [(c, d) for c, d in checked_tags if c not in (JPEG3, LOSSLESS2)]
    if checked_header != header or checked_other != original_other:
        raise ValueError(f"Non-image SWF data changed: {target.name}")
    checked_icon.save(icon_dir / f"{item_id:08d}.png")
    return {"id": item_id, "name": item["name"], "path": str(target.relative_to(ROOT)),
            "before_sha256": hashlib.sha256(raw).hexdigest(),
            "after_sha256": hashlib.sha256(packed).hexdigest()}


def contact_sheets(items, icon_dir, art):
    font = ImageFont.truetype("C:/Windows/Fonts/msyh.ttc", 17)
    small = ImageFont.truetype("C:/Windows/Fonts/msyh.ttc", 14)
    for level in sorted({item["level"] for item in items}):
        selected = [item for item in items if item["level"] == level]
        sheet = Image.new("RGB", (1080, 920), "#20242d")
        draw = ImageDraw.Draw(sheet)
        draw.text((18, 10), f"{level}  |  original artwork / 34x34 runtime", font=font, fill="white")
        for index, item in enumerate(selected):
            x, y = (index % 6) * 180, 46 + (index // 6) * 172
            icon = Image.open(icon_dir / f"{item['id']:08d}.png").convert("RGBA")
            big = Image.open(art / "originals" / f"{item['id']:08d}.png").convert("RGBA")
            box = big.getchannel("A").point(lambda value: 255 if value >= 16 else 0).getbbox()
            big = big.crop(box)
            big.thumbnail((120, 120), Image.Resampling.LANCZOS)
            sheet.paste(big, (x + 8 + (120 - big.width) // 2, y + (120 - big.height) // 2), big)
            sheet.paste(icon, (x + 140, y + 50), icon)
            draw.text((x + 8, y + 126), item["name"], font=small, fill="white")
        sheet.save(art / f"after-{level}.png")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--allow-missing", action="store_true", help="install the icons that are painted, leave the others as they are")
    parser.add_argument("--art-dir", default=str(ART))
    parser.add_argument("--steps", type=int, nargs="+", default=(1, 2))
    args = parser.parse_args()
    art = Path(args.art_dir)
    items = json.loads((art / "manifest.json").read_text(encoding="utf-8"))
    expected = {base + step * 10 for base in SOURCE_IDS for step in args.steps}
    if len(items) != 27 * len(args.steps) or {item["id"] for item in items} != expected:
        raise ValueError("Manifest must cover exactly the 27 items of each requested step")
    missing = [item["id"] for item in items
               if not (art / "originals" / f"{item['id']:08d}.png").exists()]
    if missing and not args.allow_missing:
        raise ValueError(f"Generated images are not complete: {missing}")
    items = [item for item in items if item["id"] not in missing]
    packed_dir, icon_dir = art / "packed", art / "icons-34"
    packed_dir.mkdir(exist_ok=True)
    icon_dir.mkdir(exist_ok=True)
    records = [prepare_item(item, packed_dir, icon_dir, art) for item in items]
    contact_sheets(items, icon_dir, art)
    report = {"model": "gpt-image-2.6-sunburst", "base_url": "https://api.openai.com/v1",
              "size": "1024x1024", "quality": "high", "background": "transparent",
              "runtime_size": "34x34", "bitmap_encoding": "DefineBitsLossless2",
              "applied": False, "files": records}
    if args.apply:
        for record in records:
            path = ROOT / record["path"]
            if hashlib.sha256(path.read_bytes()).hexdigest() != record["before_sha256"]:
                raise ValueError(f"Runtime file changed during preparation: {path.name}")
        backup = ROOT / "backups" / datetime.now().strftime("ai-gear-icons-%Y%m%d-%H%M%S")
        backup.mkdir(parents=True, exist_ok=False)
        for record in records:
            path = ROOT / record["path"]
            shutil.copy2(path, backup / path.name)
        (backup / "manifest.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        for record in records:
            target = ROOT / record["path"]
            staged = target.with_suffix(".ai-redraw.tmp")
            shutil.copyfile(packed_dir / target.name, staged)
            staged.replace(target)
            if hashlib.sha256(target.read_bytes()).hexdigest() != record["after_sha256"]:
                raise ValueError(f"Installed file differs: {target.name}; backup is {backup}")
        report.update(applied=True, backup=str(backup))
    (art / "validation.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({"checked": len(records), "applied": report["applied"],
                      "backup": report.get("backup"), "preview": str(art)}, ensure_ascii=True))


if __name__ == "__main__":
    main()
