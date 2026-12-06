"""柔拳 stages 9 to 11 add 50 attack speed each (they added 250, 300 and 400, and the server adds the stages up); stages 1-8 keep theirs.

The client's 柔拳 panel reads these rows from GameData.dat, so it shows the new numbers without a client change.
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
MARKER = "soft-fist-attack-speed-50-v1"
STAGES = (9, 10, 11)
ATTACK_SPEED = 50


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    etc = fields(node)["Etc"]
    config = unpack(fields(etc)["RouQuan"])
    for stage in STAGES:
        attack_rows = [a for a in fields(fields(fields(config)[f"stage{stage}"])["attrs"]).values() if fields(a)["type"] == "atkspeed"]
        assert len(attack_rows) == 1, stage
        put(attack_rows[0], "value", ATTACK_SPEED)
    put(etc, "RouQuan", story.pack(config))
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
