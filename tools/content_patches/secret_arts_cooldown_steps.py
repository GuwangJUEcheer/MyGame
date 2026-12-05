"""昼虎 and 夜凯 cool down faster with every level: 300 s at level 1, 2 s less per level, never under FLOOR_SECONDS (昼虎 0.5 s, 夜凯 10 s).

The skill records get one cool_down entry per level (the client reads cool_down[level] first and falls back to cdBase; the server's cooldown_seconds table is the same). The 查克拉精华 cost
(1000 and 10000, whatever the level) is in the server (SECRET_ART_ZQ_COST) and in the client's SkillDataTool.getSkillConsumeZQ (patch_secret_art_zq_cost.py).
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
MARKER = "secret-arts-cooldown-steps-v1"
FLOOR_SECONDS = {"0009533": 0.5, "0009534": 10}
BASE_SECONDS, STEP_SECONDS, MAX_LEVEL = 300, 2, 151      # 昼虎 reaches 0.5 s at level 151, 夜凯 10 s at 146; skill levels past 100 exist


def cooldown_at(key: str, level: int) -> float:
    return max(FLOOR_SECONDS[key], BASE_SECONDS - STEP_SECONDS * (level - 1))


def patch(raw: bytes, manifest: dict):
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root["Skill"])["000"])
    table = fields(skills)["skill"]
    for key in FLOOR_SECONDS:
        cool_down = fields(fields(fields(table)[key])["info"])["cool_down"]
        for level in range(1, MAX_LEVEL + 1):
            put(cool_down, str(level), cooldown_at(key, level))
    put(root["Skill"], "000", story.pack(skills))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    if MARKER not in result["projectOverlays"]:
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
