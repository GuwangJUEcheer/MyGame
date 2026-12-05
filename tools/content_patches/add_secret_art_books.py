"""Books for 昼虎 (9533) and 夜凯 (9534), and their icons in the style of the 奥义禁术 page.

  book    6000431 昼虎, 6000432 夜凯: made from the 月读 book (the other forbidden books are named after their skill too), usable by every job; the skill records' open.reqBook
          points at them, so the 奥义禁术 page shows the skill as learnable once the gate (惊门 / 死门) is open and the book is used
  icon    the skills' 34x34 icons take the glossy frame of 须佐之男's icon (the 奥义禁术 page's own look), the painted beast's head inside it, and the book icons are the same picture
  gain    the skills' "how to get" line names the 奥义禁术 page and the book

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(HERE.parents[1] / "movie_expansion" / "tools"))
import add_secret_arts as arts
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = "secret-art-books-v1"
BOOK_TEMPLATE = "06000057"
FRAME_SOURCE = LIVE / "swf" / "Skill" / "Skill_000_skill_0004005.swf"
BOOKS = {9533: 6_000_431, 9534: 6_000_432}
PRICE = 2_000_000
RING = 4                                  # px of the original icon that stay as the frame
GAINS = {9533: "印八门的惊门开启后，使用《昼虎》书学习；世界首领、副本首领有几率掉落，也在忍术窗口的奥义禁术页",
         9534: "仙八门的死门开启后，使用《夜凯》书学习；世界首领、副本首领有几率掉落，也在忍术窗口的奥义禁术页"}


def icon_of(secret: arts.SecretArt) -> Image.Image:
    """The frame's ring from 须佐之男's icon around a dark ground in the theme colour and the beast's head."""
    frame = next(iter(arts.frames_of(FRAME_SOURCE).values())).convert("RGBA")
    inner = Image.new("L", frame.size, 0)
    ImageDraw.Draw(inner).rounded_rectangle((RING, RING, frame.width - RING - 1, frame.height - RING - 1), radius=3, fill=255)
    ground = Image.new("RGBA", frame.size, (*secret.theme, 255))
    whole = arts.sprite_of(secret)
    head = whole.crop((round(whole.width * arts.HEAD_FROM), 0, whole.width, whole.height))
    side = frame.width - 2 * RING - 2
    head = head.resize((side, round(head.height * side / head.width)), Image.Resampling.LANCZOS)
    ground.alpha_composite(head, ((frame.width - head.width) // 2, (frame.height - head.height) // 2))
    result = frame.copy()
    result.paste(ground, (0, 0), inner)
    return result


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root["Skill"])["000"])
    table = fields(skills)["skill"]
    books = root["JiNengShu"]
    template = unpack(fields(books)[BOOK_TEMPLATE])
    strings = unpack(fields(root["String"])["Skill"])
    swfs, book_names = {}, {}
    for secret in arts.ARTS:
        book_id, key = BOOKS[secret.skill_id], f"{secret.skill_id:07d}"
        book_key = f"{book_id:08d}"
        if book_key in fields(books):
            raise ValueError("Book id already used")
        record = fields(table)[key]
        put(fields(fields(record)["info"])["open"], "reqBook", str(book_id))
        book = story.clone(template)
        put(fields(book)["spec"], "skillid", secret.skill_id)
        info = fields(book)["info"]
        swf = f"JiNengShu_{book_key}_info"
        put(info, "icon", obj(value=obj(swfName=swf, className=f"{swf}_icon"), origin=obj(x=17, y=17), size=obj(height=34, width=34)))
        for field, value in dict(price=PRICE, reqLevel=secret.required_level, reqJob=0).items():
            put(info, field, value)
        put(books, book_key, story.pack(book))
        icon = icon_of(secret)
        swfs[f"swf/JiNengShu/{swf}.swf"] = art.single_swf(icon, f"{swf}_icon")
        swfs[f"swf/Skill/Skill_000_skill_{key}.swf"] = art.single_swf(icon, f"Skill_000_skill_{key}")
        book_names[book_id] = dict(name=secret.name, desc=f"使用后可习得奥义禁术《{secret.name}》（需要{secret.required_level}级）：{secret.text}")
        existing = fields(strings)[key]
        put(existing, "gain", GAINS[secret.skill_id])
        put(strings, key, existing)
    put(root["String"], "Skill", story.pack(strings))
    put(root["Skill"], "000", story.pack(skills))
    story.add_names(root, "JiNengShu", book_names)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, swfs


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--preview", type=Path)
    arguments = parser.parse_args()
    if arguments.preview:
        sheet = Image.new("RGBA", (2 * 140, 140), (70, 70, 70, 255))
        for number, secret in enumerate(arts.ARTS):
            icon = icon_of(secret)
            sheet.alpha_composite(icon.resize((icon.width * 3, icon.height * 3), Image.NEAREST), (number * 140 + 5, 5))
        sheet.save(arguments.preview)
        return
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, swfs = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"], sorted(swfs))
    if not arguments.apply:
        print("validated; use --apply to write")
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
