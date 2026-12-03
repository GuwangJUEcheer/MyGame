"""The jutsu the server added (the five shields 9301-9305, the eight status jutsu 9451-9458, the 26 elemental jutsu 9503-9528) cool down in half a second.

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
MARKER = "new-jutsu-cooldown-half-second-v1"
COOLDOWN_SECONDS = 0.5
NEW_JUTSU_IDS = (*range(9_301, 9_306), *range(9_451, 9_459), *range(9_503, 9_529))


def set_cooldowns(table) -> int:
    changed = 0
    for skill_id in NEW_JUTSU_IDS:
        record = fields(table).get(f"{skill_id:07d}")
        if record is not None:
            put(fields(fields(record)["info"] if "info" in fields(record) else record)["cool_down"], "cdBase", COOLDOWN_SECONDS)
            changed += 1
    return changed


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root["Skill"])["000"])
    changed = set_cooldowns(fields(skills)["skill"])
    put(root["Skill"], "000", story.pack(skills))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, changed


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, changed = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("skills set", changed, "sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
