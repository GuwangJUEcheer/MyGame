"""潜力扩容符 (TeShuWuPin 15023005): one more 1000 通灵潜力符 a pet may take, sold in the mall's last tab for 10000 yuanbao.

It is a copy of 通灵潜力符 (same icon, same use type, so the client asks for a pet); the server tells the two apart by item id
(POTENTIAL_EXPANSION_TALISMAN_ID) and its price (POTENTIAL_EXPANSION_MALL_PRICE). Run with --apply to write the live files (a backup must exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "potential-expansion-talisman-v1"
TALISMAN_ID, TEMPLATE = 15_023_005, "15023001"
NAME = "潜力扩容符"
DESCRIPTION = "选中一只通灵兽使用，该通灵兽可以吃的通灵潜力符上限增加1000张（按大符折算）。每只通灵兽初始上限：八阶及以下1000张，九阶1500张，十阶2000张，尾兽3000张。"


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    materials = root["TeShuWuPin"]
    if str(TALISMAN_ID) in fields(materials):
        raise ValueError("item already exists")
    put(materials, str(TALISMAN_ID), story.pack(story.clone(unpack(fields(materials)[TEMPLATE]))))
    story.add_names(root, "TeShuWuPin", {TALISMAN_ID: dict(name=NAME, desc=DESCRIPTION, detaildesc="")})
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
