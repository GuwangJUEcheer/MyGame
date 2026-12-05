"""Opening the 白眼 costs 100 柔拳灵符 (it was 1000), and 基础精华 / 六道精华 can be used straight from the bag like a 精魄.

  Byakugan stage1 stageUp.needItemCnt   1000 -> 100
  TeShuWuPin 15022015, 15022016         spec.type 'jinghun', the type that makes the client send a use request for the item

The server side (柔拳 must be at 八卦宗掌波 or above; the use feeds the 白眼 bar) is in fake_flash_server.py. Run with --apply to write the live files (a backup must exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "byakugan-bag-use-v1"
ESSENCE_IDS = ("15022015", "15022016")
TALISMANS_TO_OPEN = 100


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    config = unpack(fields(root["Etc"])["Byakugan"])
    put(fields(fields(config)["stage1"])["stageUp"], "needItemCnt", TALISMANS_TO_OPEN)
    put(root["Etc"], "Byakugan", story.pack(config))
    items = root["TeShuWuPin"]
    for item_id in ESSENCE_IDS:
        record = unpack(fields(items)[item_id])
        put(fields(record)["spec"], "type", "jinghun")
        put(items, item_id, story.pack(record))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    sys.exit(main())
