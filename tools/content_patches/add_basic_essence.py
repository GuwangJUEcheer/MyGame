"""白眼's first stage is filled with 基础精华 instead of 叛忍精魄 (which belongs to the 写轮眼 alone).

  TeShuWuPin 15022016   基础精华, a plain material like 六道精华 (use type empty), its icon the 六道精华 orb in yellow-green
  Etc.Byakugan stage1   levelUp: 600 基础精华 fill the bar (it took 10000 叛忍精魄)

Ordinary monsters that drop no 精魄 drop it, and world Bosses below level 80 (see the server: BASIC_ESSENCE_*). Run with --apply to write the live files (a backup must exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

from PIL import Image

import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
GAME = Path(__file__).resolve().parents[2]
MARKER = "basic-essence-v1"
ESSENCE_ID, ESSENCE_TEMPLATE, ESSENCE_TO_FILL = 15_022_016, "15022015", 600
ICON = GAME / "movie_expansion" / "essence_icon" / f"{ESSENCE_ID}.png"


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    materials = root["TeShuWuPin"]
    if str(ESSENCE_ID) in fields(materials):
        raise ValueError("item already exists")
    byakugan = unpack(fields(root["Etc"])["Byakugan"])
    level_up = fields(fields(byakugan)["stage1"])["levelUp"]
    put(level_up, "itemId", ESSENCE_ID)
    put(level_up, "maxItemCnt", ESSENCE_TO_FILL)
    put(root["Etc"], "Byakugan", story.pack(byakugan))
    essence = story.clone(unpack(fields(materials)[ESSENCE_TEMPLATE]))
    swf = f"TeShuWuPin_{ESSENCE_ID}_info"
    put(fields(essence)["info"], "icon", obj(value=obj(swfName=swf, className=f"{swf}_icon"), origin=obj(x=17, y=17), size=obj(height=34, width=34)))
    put(materials, str(ESSENCE_ID), story.pack(essence))
    story.add_names(root, "TeShuWuPin", {ESSENCE_ID: dict(name="基础精华", desc="用来修炼白眼。没有精魄掉落的怪物和较低等级的世界首领有几率掉落。", detaildesc="")})
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, {f"swf/TeShuWuPin/{swf}.swf": art.single_swf(Image.open(ICON).convert("RGBA"), f"{swf}_icon")}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, swfs = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"], sorted(swfs))
    if not apply:
        print("validated; use --apply to write")
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    sys.exit(main())
