"""Stage the existing Onoki character art as the Tsuchikage Boss and list portrait.

Requires Pillow. Writes candidates only; never modifies live assets or saves.
"""
from __future__ import annotations

import argparse
import hashlib
import io
import json
from pathlib import Path
import struct
import zlib

from PIL import Image, ImageDraw

import amf3rt as amf
from gen_gear_icons import JPEG3, LOSSLESS2, decode_bitmap, encode_bitmap, read_tags, write_tags

ROOT = Path(__file__).resolve().parents[2] / "www/act_web_nya_208_isolated"
OVERLAY = "tsuchikage-onoki-model-and-boss-list-portrait"
CHARACTER = "Char_10000110"
ANIMATIONS = {"stand": "stand", "move": "walk", "attack1": "attack",
              "attack2": "stab2", "hit1": "hit", "die1": "dead", "jump": "jump"}


def fields(node):
    return dict(node.dynamic)


def obj(**values):
    return amf.Obj("", [], [], list(values.items()), True)


def put(node, key, value):
    for index, (name, _) in enumerate(node.dynamic):
        if name == key:
            node.dynamic[index] = (key, value)
            return
    node.dynamic.append((key, value))


def unpack(blob):
    return amf.Parser(zlib.decompress(blob)).value()


def read_swf(data):
    if data[:3] not in (b"CWS", b"FWS"):
        raise ValueError("Unsupported SWF compression")
    body = zlib.decompress(data[8:]) if data[:3] == b"CWS" else data[8:]
    if len(body) + 8 != struct.unpack_from("<I", data, 4)[0]:
        raise ValueError("Invalid SWF length")
    return read_tags(body)


def character_art(data):
    _, tags = read_swf(data)
    bitmaps = {}
    for code, payload in tags:
        if code == JPEG3 and payload[6:14] == b"\x89PNG\r\n\x1a\n":
            # This art package embeds PNGs with their own alpha in JPEG3 tags.
            character, length = struct.unpack_from("<HI", payload)
            bitmaps[character] = Image.open(io.BytesIO(payload[6:6 + length])).convert("RGBA")
        elif code in (JPEG3, LOSSLESS2):
            character, image = decode_bitmap(code, payload)
            bitmaps[character] = image
    symbols = {}
    for code, payload in tags:
        if code != 76:
            continue
        offset = 2
        for _ in range(struct.unpack_from("<H", payload)[0]):
            character = struct.unpack_from("<H", payload, offset)[0]
            end = payload.index(b"\0", offset + 2)
            name = payload[offset + 2:end].decode("utf-8")
            if character in bitmaps:
                symbols[name] = bitmaps[character]
            offset = end + 1
    return symbols


def patch(data, art):
    root = amf.Parser(data).value()
    sections = fields(root)
    mobs = sections["Mob"]
    boss = unpack(fields(mobs)["2100024"])
    character = unpack(fields(sections["M_Char"])["10000110"])
    for target, source in ANIMATIONS.items():
        animation = obj()
        for index, frame in sorted(fields(fields(character)[source]).items(), key=lambda row: int(row[0])):
            frame = fields(frame)
            body = fields(frame["body"])
            image = art[fields(body["value"])["className"]]
            left, top, right, bottom = image.getchannel("A").getbbox()
            origin = fields(body["origin"])
            ox, oy = origin["x"], origin["y"]
            put(animation, index, obj(
                value=body["value"], origin=body["origin"], delay=frame["delay"],
                lt=obj(x=left - ox, y=top - oy), rb=obj(x=right - ox, y=bottom - oy),
                head=obj(x=round((left + right) / 2 - ox), y=round(top + (bottom - top) / 4 - oy)),
            ))
        put(boss, target, animation)
    put(fields(boss)["info"], "portrait", fields(fields(character)["info"])["portrait"])
    put(mobs, "2100024", zlib.compress(amf.write(boss)))
    etc = sections["Etc"]
    effects = unpack(fields(etc)["effects"])
    put(fields(effects)["wangBossPic"], "11", obj(
        origin=obj(x=0, y=0), value=obj(swfName="Effect_Wang_11", className="Effect_Wang_11"),
    ))
    put(etc, "effects", zlib.compress(amf.write(effects)))
    return amf.write(root)


def build_portrait(template, art):
    # Keep the list cell's original dimensions and use the actual in-game model.
    image = Image.new("RGBA", (174, 116))
    draw = ImageDraw.Draw(image)
    for y in range(image.height):
        mix = y / (image.height - 1)
        draw.line((0, y, image.width, y), fill=tuple(round(a + (b - a) * mix)
                  for a, b in zip((239, 226, 194), (138, 115, 82))) + (255,))
    shadow = Image.new("RGBA", image.size)
    ImageDraw.Draw(shadow).ellipse((54, 100, 124, 113), fill=(83, 65, 43, 100))
    image.alpha_composite(shadow)
    model = art[f"{CHARACTER}_stand_0_body"]
    model = model.crop(model.getchannel("A").getbbox())
    model.thumbnail((150, 108), Image.Resampling.LANCZOS)
    image.alpha_composite(model, ((image.width - model.width) // 2, image.height - model.height - 4))
    header, tags = read_swf(template)
    bitmaps = [(code, value) for code, value in tags if code in (6, 20, 21, JPEG3, LOSSLESS2)]
    if len(bitmaps) != 1 or b"Effect_Wang_10" not in zlib.decompress(template[8:]):
        raise ValueError("Expected the original single-bitmap Wang portrait")
    bitmap_id = struct.unpack_from("<H", bitmaps[0][1])[0]
    rebuilt = [(LOSSLESS2, encode_bitmap(LOSSLESS2, bitmap_id, image))
               if code in (6, 20, 21, JPEG3, LOSSLESS2) else (code, value) for code, value in tags]
    body = write_tags(header, rebuilt).replace(b"Effect_Wang_10", b"Effect_Wang_11")
    swf = b"CWS" + template[3:4] + struct.pack("<I", len(body) + 8) + zlib.compress(body, 9)
    return swf, image


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    art = character_art((ROOT / f"swf/Char/{CHARACTER}.swf").read_bytes())
    data = patch((ROOT / "dat/GameData.dat").read_bytes(), art)
    portrait, preview = build_portrait((ROOT / "swf/Effect/Effect_Wang_10.swf").read_bytes(), art)
    destination = args.output / "swf/Effect/Effect_Wang_11.swf"
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_bytes(portrait)
    preview.save(args.output / "tsuchikage-list.png")
    (args.output / "GameData.dat").write_bytes(data)
    manifest = json.loads((ROOT / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
    manifest["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    if OVERLAY not in manifest["projectOverlays"]:
        manifest["projectOverlays"].append(OVERLAY)
    (args.output / "nya211-gamedata-authority.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("Candidate generated:", manifest["runtimeGameDataSha256"])


if __name__ == "__main__":
    main()
