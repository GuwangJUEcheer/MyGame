"""昆虫 strengthen up to 25 stars: KunChong.strength rows 20-25 (the table stops at 19).

Star n adds a share of what star 19 added (9000 - 7000 = 2000 percent of the insect's base value): 0.4 for star 20, then 0.5, 0.6,
0.7, 0.8 and 0.9 for star 25. Chances and costs go on from star 19: 2, 2, 1, 1, 1, 1 percent; 290000 to 340000 gold; failing breaks it.

Run with --apply to write the live files (a backup must exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = "insect-stars-25-v1"
LAST_STAR_ADD = 9000 - 7000
SHARES = (0.4, 0.5, 0.6, 0.7, 0.8, 0.9)
CHANCES = (2, 2, 1, 1, 1, 1)
FIRST_STAR, FIRST_COST, COST_STEP = 20, 290_000, 10_000


def rows() -> dict[int, dict[str, int]]:
    total, result = 9000, {}
    for number, (share, chance) in enumerate(zip(SHARES, CHANCES)):
        total += round(LAST_STAR_ADD * share)
        result[FIRST_STAR + number] = dict(ratio=chance, needMoney=FIRST_COST + COST_STEP * number, addRatio=total, failResult=3)
    return result


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    equip = unpack(fields(root["Etc"])["EquipSystem"])
    strength = fields(fields(equip)["KunChong"])["strength"]
    for star, row in rows().items():
        assert str(star) not in fields(strength), star
        put(strength, str(star), obj(**row))
    put(root["Etc"], "EquipSystem", story.pack(equip))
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
    print("sha256", manifest["runtimeGameDataSha256"], rows())
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    sys.exit(main())
