"""准六道 and 六道 base values (EquipSystem.basic, stages 11 and 12) shrunk to a hundredth, min 1.

The born attribute (天生) is a share of the base value, so it follows. Run with --apply to write the live GameData and its manifest hash (stop the server first).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "six-paths-base-hundredth-v1"
STAGES = ("stage11", "stage12")
SHARE = 100


def shrink_bases(equip) -> int:
    changed = 0
    for part in fields(fields(equip)["basic"]).values():
        for stage in STAGES:
            row = fields(part).get(stage)
            if row is not None:
                put(row, "attribute", max(1, round(fields(row)["attribute"] / SHARE)))
                changed += 1
    return changed


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    equip = unpack(fields(root["Etc"])["EquipSystem"])
    rows = shrink_bases(equip)
    put(root["Etc"], "EquipSystem", story.pack(equip))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, rows


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, rows = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("rows scaled", rows, "sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
