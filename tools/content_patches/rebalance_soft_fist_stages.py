"""柔拳 back on its original numbers for the first eight stages, and the three new stages carry it up to 800,000 life.

  stages 1-8   the game's original values (life 200 ... 16000 at 空天, chakra, attack and defence in proportion), which the 800万 rebalance
               (rebalance_growth_systems.py) had raised to 300,000 life in all
  stages 9-11  the server adds the stages up, so the three new stages hold what is left to reach 800,000 life in all: 760,800, shared 1 : 5 : 10 between
               八卦空掌, 八卦空壁掌 and 八卦掌回天. Their chakra, attack and defence follow life in the proportion of 空天 (1500 : 6000 : 3000 to 16000)

Speeds, 暗器触发, 反弹 and 减免 of the new stages are left as add_soft_fist_stages.py made them. Run with --apply to write the live files (a backup must exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "soft-fist-rebalance-v1"
ORIGINAL = {                      # stage: (life, chakra, attack, defence), as the game shipped
    1: (200, 15, 60, 30), 2: (500, 45, 180, 90), 3: (1000, 100, 400, 200), 4: (2000, 200, 800, 400),
    5: (3500, 375, 1500, 750), 6: (6000, 650, 2600, 1300), 7: (10000, 1050, 4200, 2100), 8: (16000, 1500, 6000, 3000),
}
TOTAL_LIFE = 800_000
NEW_SHARES = {9: 1, 10: 5, 11: 10}
SKY = ORIGINAL[8]


def new_stage_values() -> dict[int, tuple[int, int, int, int]]:
    left = TOTAL_LIFE - sum(life for life, *_ in ORIGINAL.values())
    parts = sum(NEW_SHARES.values())
    result = {}
    for stage, share in NEW_SHARES.items():
        life = left * share // parts
        result[stage] = (life, *(life * other // SKY[0] for other in SKY[1:]))
    return result


def set_values(stage, values: tuple[int, int, int, int]) -> None:
    by_type = dict(zip(("maxhp", "maxmp", "atk", "def"), values))
    for attribute in fields(fields(stage)["attrs"]).values():
        kind = fields(attribute)["type"]
        if kind in by_type:
            put(attribute, "value", by_type[kind])


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    etc = fields(node)["Etc"]
    config = unpack(fields(etc)["RouQuan"])
    for stage, values in {**ORIGINAL, **new_stage_values()}.items():
        set_values(fields(config)[f"stage{stage}"], values)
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
    print("sha256", manifest["runtimeGameDataSha256"], new_stage_values())
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    sys.exit(main())
