"""Give every jutsu that has only a hit animation a cast effect, so monsters that use it show something.

The client draws a monster's attack from the skill record's `effect` (at the caster) and `ball` (the projectile); the `hit` animation is
the target's. The elemental jutsu (9483-9540) have a `hit` only, so a monster using one cast nothing. Their `effect` becomes the same
frames as their `hit`: a monster stands within a few steps of its target, so the burst lands where the hit does.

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
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = "jutsu-cast-effect-v1"
JUTSU_IDS = range(9_483, 9_541)


def hit_frames(record) -> dict:
    return {key: story.clone(frame) for key, frame in fields(fields(fields(record)["hit"])["0"]).items() if key.isdigit()}


def add_cast_effects(table) -> int:
    changed = 0
    for skill_id in JUTSU_IDS:
        key = f"{skill_id:07d}"
        record = fields(table).get(key)
        if record is None or "hit" not in fields(record) or "effect" in fields(record) or "ball" in fields(record):
            continue
        put(record, "effect", obj(**hit_frames(record)))
        changed += 1
    return changed


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root["Skill"])["000"])
    changed = add_cast_effects(fields(skills)["skill"])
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
    print("skills given an effect", changed, "sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
