"""通灵潜力符 give a tenth of what they did: 大 10 (was 100), 中 5 (was 50), 小 2 (was 20) and the 10-point one 1.

A pet's potential came to 6000+ after a few hundred charms; at a tenth of the points the 1000-charm cap per pet (POTENTIAL_BIG_TALISMAN_POINTS in
tools/fake_flash_server.py) tops out at 10000. The item texts say the new numbers and 15023002 is now called 中.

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
MARKER = "potential-charms-tenth-v1"
POINTS = {15_023_001: (100, 10, "通灵潜力符"), 15_023_002: (50, 5, "通灵潜力符（中）"),
          15_023_003: (10, 1, "通灵潜力符（小）"), 15_023_004: (20, 2, "通灵潜力符（小）")}


def description(points: int) -> str:
    return (f"潜力符可以提升当前附身通灵兽的潜力值上限+{points}，并且增加当前潜力+{points}。"
            f"通灵兽进行升阶操作后，所提升的{points}点潜力上限将保留。")


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    materials = root["TeShuWuPin"]
    names = {}
    for item_id, (old, new, name) in POINTS.items():
        item = unpack(fields(materials)[str(item_id)])
        params = fields(fields(item)["spec"])["params"]
        for attribute in ("atk", "def", "dex", "str"):
            assert fields(params)[attribute] == old, (item_id, attribute)
            put(params, attribute, new)
        put(materials, str(item_id), story.pack(item))
        names[item_id] = dict(name=name, desc=description(new), detaildesc="用以提升通灵兽潜力上限")
    story.add_names(root, "TeShuWuPin", names)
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
