"""Adds the sixth 八门 list, 真八门 (list 5), after 仙八门 (list 4).

  layout     the same eight gates and points as list 4 (names, descriptions, success rates); the gate and point attributes are the same too
  values     the attack, defence, life and chakra values (every point and every gate) are VALUE_FACTOR times list 4's; critical and evasion stay
             as list 4 has them (the game caps them at 500)
  opening    every point costs POINT_COST 真气
  breakthrough  from 仙八门 into 真八门 takes BREAKTHROUGH_TALISMANS 八门神符 (the other costs are list 4's)

The list is rebuilt from the current list 4 on every run, so running it again changes nothing. The client is patched separately
(patch_true_eight_gates_client.py). Run with --apply to write the live files (a backup must already exist).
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
MARKER = "true-eight-gates-v1"
NEW_LIST, SOURCE_LIST, NAME = "5", "4", "真八门"
VALUE_FACTOR = 20
SCALED_ATTRIBUTES = ("atk", "def", "maxhp", "maxmp")
POINT_COST = 100_000
BREAKTHROUGH_TALISMANS = 100


def build_list(source_packed):
    new_list = story.clone(unpack(source_packed))
    put(new_list, "name", NAME)
    for gate in fields(fields(new_list)["mai"]).values():
        gate_fields = fields(gate)
        for holder in [gate, *fields(gate_fields["pts"]).values()]:
            values = fields(holder)
            if values["attr"] in SCALED_ATTRIBUTES:
                put(holder, "value", max(1, round(values["value"] * VALUE_FACTOR)))
            if holder is not gate:
                put(holder, "zq", POINT_COST)
    return new_list


def patch(raw: bytes, manifest: dict):
    node = story.amf.Parser(raw).value()
    mai = fields(node)["Mai"]
    put(mai, NEW_LIST, story.pack(build_list(fields(mai)[SOURCE_LIST])))
    info = unpack(fields(mai)["info"])
    levelup = fields(info)["levelup"]
    row = story.clone(fields(levelup)[SOURCE_LIST])
    put(fields(row)["item"], "count", BREAKTHROUGH_TALISMANS)
    put(levelup, NEW_LIST, row)
    put(mai, "info", story.pack(info))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    if MARKER not in result["projectOverlays"]:
        result["projectOverlays"].append(MARKER)
    return data, result


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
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
    main()
