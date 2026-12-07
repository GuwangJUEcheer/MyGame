"""准六道 and 六道 extra attributes (stages 11 and 12) shrunk to a tenth: every line's lowest and highest value, min 1.

Run with --apply to write the live GameData and its manifest hash (stop the server first).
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
MARKER = "six-paths-extras-tenth-v1"
STAGES = ("stage11", "stage12")
SCALE = 0.1


def shrink_lines(equip) -> int:
    changed, plus = 0, fields(equip)["plus"]
    for stage_name in STAGES:
        for part in fields(fields(plus)[stage_name]).values():
            for entry in fields(part).values():
                for key in ("valueFrom", "valueTo"):
                    put(entry, key, max(1, round(fields(entry)[key] * SCALE)))
                changed += 1
    return changed


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    equip = unpack(fields(root["Etc"])["EquipSystem"])
    lines = shrink_lines(equip)
    put(root["Etc"], "EquipSystem", story.pack(equip))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, lines


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, lines = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("lines scaled", lines, "sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
