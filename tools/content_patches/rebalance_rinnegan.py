"""轮回眼 on the 800万 budget (docs/数值方案2: 120万 attack, 55万 defence, 180万 life at the last stage).

The 9 stages keep their number, names, counters and spirit bars; only attack, defence and life change, on one curve with a bigger step into the break-through stages
(design.stage_curve). 六道 (stage 9) used to start at twice the 外道 values and grow to its full value; it now starts at the 外道 values (FakeFlashSession.SIX_PATHS_DOUBLED_ATTRIBUTES is empty). The client shows these numbers from the same GameData.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "balance_design"))
import build_fire_temple_gameplay as story
import build_candidate_design as design
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "balance-r2-rinnegan-v1"
SYSTEM = "LunHuiYan"
STAGES = 9
BUDGET = {"atk": 1_200_000, "def": 550_000, "maxhp": 1_800_000, "maxmp": 450_000}


def stage_values() -> dict[str, list[int]]:
    """Per attribute: the value at stage 1..15 (stage 1 keeps a small start so the first eye is not empty)."""
    result = {}
    for name, budget in BUDGET.items():
        curve = design.stage_curve(budget, STAGES)
        result[name] = [max(round(budget * 0.0005), round(value)) for value in curve]
    return result


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    etc = fields(node)["Etc"]
    config = unpack(fields(etc)[SYSTEM])
    values = stage_values()
    for stage_number in range(1, STAGES + 1):
        stage = fields(config)[f"stage{stage_number}"]
        for attribute in fields(fields(stage)["attrs"]).values():
            name = fields(attribute)["type"]
            if name in values:
                put(attribute, "value", values[name][stage_number - 1])
    put(etc, SYSTEM, story.pack(config))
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
    values = stage_values()
    print("attack by stage", values["atk"], "sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
