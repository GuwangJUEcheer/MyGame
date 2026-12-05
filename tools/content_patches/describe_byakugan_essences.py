"""基础精华 and 六道精华 say what they are for, and each can be used as a whole stack ("全部使用" in the bag).

  TeShuWuPin 15022016, 15022015   useAll 1 (one action feeds the 白眼 with the whole stack, up to what the bar still takes) and descriptions with the use and the sources

Run with --apply to write the live files (a backup must exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "byakugan-essence-text-use-all-v1"
BASIC_ID, SIX_PATHS_ID = 15_022_016, 15_022_015
DESCRIPTIONS = {
    BASIC_ID: "修炼白眼第一阶段的材料：激活白眼后，在背包里使用，或在白眼面板点“灌入”，每个增加1点修炼进度，攒满600点白眼圆满。"
              "可以点“全部使用”一次用完（多出的会留在背包）。来源：世界Boss（低于80级）按等级掉落10-60个；"
              "没有精魄掉落的普通怪物有1%-5%几率掉落2个。",
    SIX_PATHS_ID: "修炼转生眼的材料：白眼突破到转生眼之后，在背包里使用，或在白眼面板点“灌入”，每个增加1点修炼进度，攒满700点转生眼圆满。"
                  "可以点“全部使用”一次用完（多出的会留在背包）。来源：80级及以上的世界Boss按等级掉落10-60个；日向宁次的奖励也有。",
}


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    items = root["TeShuWuPin"]
    for item_id in DESCRIPTIONS:
        record = unpack(fields(items)[str(item_id)])
        put(fields(record)["info"], "useAll", 1)
        put(items, str(item_id), story.pack(record))
    story.add_names(root, "TeShuWuPin", {
        BASIC_ID: dict(name="基础精华", desc=DESCRIPTIONS[BASIC_ID], detaildesc=""),
        SIX_PATHS_ID: dict(name="六道精华", desc=DESCRIPTIONS[SIX_PATHS_ID], detaildesc=""),
    })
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
