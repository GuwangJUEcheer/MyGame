"""115550000 四紫炎阵: two of the four story bosses stand on the upper floors instead of all four on the entrance floor.

Mob 2100185 swaps places with the elite 1000082 (fh2), Mob 2100186 swaps with the elite 1000095 (fh14). Only the four position fields (x, y, cy, fh) of those four `life`
entries change; ids, counts, respawn times and patrol ranges stay. Evidence and before/after picture: output/map-audit/115550000_before_after.png.

python spread_four_purple_flame_bosses.py                    validate in memory
python spread_four_purple_flame_bosses.py --copy-to DIR      also write dat/GameData.dat + manifest into DIR (a local copy) and read them back
python spread_four_purple_flame_bosses.py --apply            write the live files (stop the server first, a backup must exist)
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import build_fire_temple_gameplay as story  # noqa: E402
from patch_tsuchikage_model import fields, put, unpack  # noqa: E402

LIVE = story.LIVE
MAP_ID = "115550000"
MARKER = "four-purple-flame-boss-spread-v1"
POSITION = ("x", "y", "cy", "fh")
SWAPS = (("2100185", "1000082", 2), ("2100186", "1000095", 14))      # (boss, elite, the elite's foothold)


def life_entry(life: dict, mob_id: str, foothold: int | None = None):
    found = [key for key, entry in life.items() if fields(entry)["id"] == mob_id and (foothold is None or fields(entry)["fh"] == foothold)]
    if len(found) != 1:
        raise ValueError(f"expected one life entry for {mob_id} (fh {foothold}), found {len(found)}")
    return fields(life[found[0]])


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError(f"{MARKER} is already installed")
    node = story.amf.Parser(raw).value()
    maps = fields(fields(node)["Map1"])
    record = unpack(maps[MAP_ID])
    life = fields(fields(record)["life"])
    for boss_id, elite_id, elite_fh in SWAPS:
        boss, elite = life_entry(life, boss_id, 23), life_entry(life, elite_id, elite_fh)
        boss_place, elite_place = {k: boss[k] for k in POSITION}, {k: elite[k] for k in POSITION}
        apply_place(life, boss_id, 23, elite_place)
        apply_place(life, elite_id, elite_fh, boss_place)
    put(fields(node)["Map1"], MAP_ID, story.pack(record))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result


def apply_place(life: dict, mob_id: str, foothold: int, place: dict) -> None:
    entry = next(e for e in life.values() if fields(e)["id"] == mob_id and fields(e)["fh"] == foothold)
    for key in POSITION:
        put(entry, key, place[key])


def plain(node):
    return {key: plain(value) for key, value in fields(node).items()} if type(node).__name__ == "Obj" else node


def life_of(data: bytes) -> dict:
    record = unpack(fields(fields(story.amf.Parser(data).value())["Map1"])[MAP_ID])
    return {key: {k: v for k, v in fields(entry).items()} for key, entry in fields(fields(record)["life"]).items()}


def read_back_problems(directory: Path, before: bytes) -> list[str]:
    """Open the written files again: same entries and ids, only the four position fields of four entries differ, every fh exists, nothing else in the file changed."""
    problems = []
    data = (directory / "dat/GameData.dat").read_bytes()
    manifest = json.loads((directory / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
    if hashlib.sha256(data).hexdigest() != manifest["runtimeGameDataSha256"]:
        problems.append("GameData sha256 differs from the manifest")
    old, new = life_of(before), life_of(data)
    if set(old) != set(new) or [e["id"] for e in old.values()] != [e["id"] for e in new.values()]:
        problems.append("life entries or their ids changed")
    changed = [k for k in old if old[k] != new[k]]
    if len(changed) != 4:
        problems.append(f"{len(changed)} entries changed, expected 4")
    for key in changed:
        if {f for f in old[key] if old[key][f] != new[key][f]} - set(POSITION):
            problems.append(f"life {key}: a field besides the position changed")
    old_root, new_root = fields(story.amf.Parser(before).value()), fields(story.amf.Parser(data).value())
    for section in old_root:
        if section == "Map1":
            old_maps, new_maps = fields(old_root[section]), fields(new_root[section])
            others = [m for m in old_maps if m != MAP_ID and old_maps[m] != new_maps[m]]
            if others:
                problems.append(f"other maps changed: {others[:5]}")
        elif plain(old_root[section]) != plain(new_root[section]):
            problems.append(f"section {section} changed")
    return problems


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--copy-to", type=Path)
    parser.add_argument("--apply", action="store_true")
    arguments = parser.parse_args()
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    raw = (LIVE / "dat/GameData.dat").read_bytes()
    data, manifest = patch(raw, json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"])
    if arguments.copy_to:
        target = arguments.copy_to
        (target / "dat").mkdir(parents=True, exist_ok=True)
        (target / "dat/GameData.dat").write_bytes(data)
        (target / "nya211-gamedata-authority.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        problems = read_back_problems(target, raw)
        print("read back:", "no problems" if not problems else "\n  " + "\n  ".join(problems))
    if arguments.apply:
        (LIVE / "dat/GameData.dat").write_bytes(data)
        manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print("applied")
    elif not arguments.copy_to:
        print("validated; use --copy-to DIR for a local copy or --apply to write")


if __name__ == "__main__":
    main()
