"""Sets the 八门 gate and point values to what the game shipped with (before balance-r2-growth-v1 scaled them by 24-48 times), except that the
later lists are stronger: list 3 is LIST_FACTORS[3] times and list 4 LIST_FACTORS[4] times the original attack, defence, life and chakra values
(critical and evasion stay, the game caps them). Every run starts from the original, so running it again changes nothing.

The original GameData is read from git (the commit before efa010c); only the `value` of every gate and every point of Mai is copied from it, so the
rest of the current GameData (every other system, every later patch) stays as it is. A gate or point that does not exist in both is an error.

    python restore_eight_gates_values.py           validate and print the totals before and after
    python restore_eight_gates_values.py --apply   write GameData.dat and the manifest (a backup must already exist)
"""
from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
REPO = Path(__file__).resolve().parents[2]
BALANCE_COMMIT = "efa010c"
MARKER = "eight-gates-original-values-v1"
STRONGER_MARKER = "eight-gates-late-lists-v1"
LIST_FACTORS = {"3": 1.5, "4": 5}
SCALED_ATTRIBUTES = ("atk", "def", "maxhp", "maxmp")
DAT = "www/act_web_nya_208_isolated/dat/GameData.dat"
ATTRIBUTES = ("atk", "def", "maxhp", "maxmp", "bsk", "avd")


def original_gamedata() -> bytes:
    return subprocess.run(["git", "-C", str(REPO), "show", f"{BALANCE_COMMIT}^:{DAT}"], check=True, capture_output=True).stdout


def lists_of(node) -> dict:
    section = fields(fields(node)["Mai"])
    return {key: section[key] for key in section if str(key).isdigit()}


def gate_totals(node) -> dict[str, dict[str, int]]:
    """Per attribute: the sum of the point values and of the gate values, over every list."""
    totals = {name: {"points": 0, "gates": 0} for name in ATTRIBUTES}
    for packed in lists_of(node).values():
        for gate in fields(fields(unpack(packed))["mai"]).values():
            values = fields(gate)
            if values["attr"] in totals:
                totals[values["attr"]]["gates"] += values["value"]
            for point in fields(values["pts"]).values():
                if fields(point)["attr"] in totals:
                    totals[fields(point)["attr"]]["points"] += fields(point)["value"]
    return totals


def restore(current_raw: bytes, original_raw: bytes, manifest: dict):
    current, original = story.amf.Parser(current_raw).value(), story.amf.Parser(original_raw).value()
    mai_node, old_lists = fields(current)["Mai"], lists_of(original)
    changed = 0
    for list_id, packed in lists_of(current).items():
        if list_id not in old_lists:           # a list added later (add_true_eight_gates.py) has no original
            continue
        new_list, old_list = unpack(packed), unpack(old_lists[list_id])
        new_gates, old_gates = fields(fields(new_list)["mai"]), fields(fields(old_list)["mai"])
        if set(new_gates) != set(old_gates):
            raise ValueError(f"list {list_id}: the gates differ")
        for gate_id, gate in new_gates.items():
            holders = [(gate, old_gates[gate_id])]
            new_points, old_points = fields(fields(gate)["pts"]), fields(fields(old_gates[gate_id])["pts"])
            if set(new_points) != set(old_points):
                raise ValueError(f"list {list_id} gate {gate_id}: the points differ")
            holders += [(new_points[key], old_points[key]) for key in new_points]
            factor = LIST_FACTORS.get(str(list_id), 1)
            for target, source in holders:
                if fields(target)["attr"] != fields(source)["attr"]:
                    raise ValueError(f"list {list_id} gate {gate_id}: an attribute differs")
                wanted = fields(source)["value"]
                if fields(source)["attr"] in SCALED_ATTRIBUTES:
                    wanted = max(1, round(wanted * factor))
                if fields(target)["value"] != wanted:
                    put(target, "value", wanted)
                    changed += 1
        put(mai_node, list_id, story.pack(new_list))
    data = story.amf.write(current)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    for marker in (MARKER, STRONGER_MARKER):
        if marker not in result["projectOverlays"]:
            result["projectOverlays"].append(marker)
    return data, result, changed


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    current_raw = (LIVE / "dat/GameData.dat").read_bytes()
    data, manifest, changed = restore(current_raw, original_gamedata(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("values restored:", changed)
    print("before", gate_totals(story.amf.Parser(current_raw).value()))
    print("after ", gate_totals(story.amf.Parser(data).value()))
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
