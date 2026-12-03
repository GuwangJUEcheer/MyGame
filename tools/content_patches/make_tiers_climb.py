"""超影 -> 准六道 -> 六道 never lose stats on an upgrade: each tier is at least 1.5x the one below in base value and in every extra attribute.

  EquipSystem.basic   stage11 = 1.5 x stage10, stage12 = 1.5 x stage11 (the hundredth cut had left both under 超影)
  EquipSystem.plus    for each part and attribute, the rows of stage11 (then stage12) are scaled up until their summed maximum is 1.5 x the stage below
                      (critical and evasion lines, per mille, only have to match it); a row is never scaled down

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
MARKER = "tiers-climb-v1"
CLIMB = 1.5
PER_MILLE_TYPES = ("bsk", "avd")
TIERS = (("stage10", "stage11"), ("stage11", "stage12"))


def summed_maximums(rows) -> dict[str, int]:
    sums: dict[str, int] = {}
    for entry in rows:
        sums[fields(entry)["type"]] = sums.get(fields(entry)["type"], 0) + fields(entry)["valueTo"]
    return sums


def climb_base(equip) -> int:
    changed = 0
    for part in fields(fields(equip)["basic"]).values():
        for below, above in TIERS:
            if below in fields(part) and above in fields(part):
                put(fields(part)[above], "attribute", max(1, round(fields(fields(part)[below])["attribute"] * CLIMB)))
                changed += 1
    return changed


def climb_extras(equip) -> int:
    changed, plus = 0, fields(equip)["plus"]
    parts = fields(fields(plus)["stage11"])
    for part_name in parts:
        for below, above in TIERS:
            below_rows = list(fields(fields(fields(plus)[below])[part_name]).values())
            above_rows = list(fields(fields(fields(plus)[above])[part_name]).values())
            wanted, have = summed_maximums(below_rows), summed_maximums(above_rows)
            for entry in above_rows:
                kind = fields(entry)["type"]
                if kind not in wanted:
                    continue
                target = wanted[kind] * (1 if kind in PER_MILLE_TYPES else CLIMB)
                factor = target / have[kind]
                if factor > 1:
                    for key in ("valueFrom", "valueTo"):
                        put(entry, key, max(1, round(fields(entry)[key] * factor)))
                    changed += 1
    return changed


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    equip = unpack(fields(root["Etc"])["EquipSystem"])
    report = dict(base=climb_base(equip), extras=climb_extras(equip))
    put(root["Etc"], "EquipSystem", story.pack(equip))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, report


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, report = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print(report, "sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
