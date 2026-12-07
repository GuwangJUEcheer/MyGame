"""通天塔 (map 400000900) has only its spawn portal in GameData, so the client draws no door and the player sees no way out.

Adds portal 1 -- a visible exit (pt 2) at the left end of the corridor, back to the village portal west01. The server already treats a type-2
portal in this map as "leave the tower" (_leave_tower), so nothing else changes.

python add_tower_exit_portal.py                    validate in memory
python add_tower_exit_portal.py --copy-to DIR      also write a local copy and read it back
python add_tower_exit_portal.py --apply            write the live files (a backup must exist)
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
from add_achievements_to_200 import plain  # noqa: E402
from patch_tsuchikage_model import fields, obj, put, unpack  # noqa: E402

LIVE = story.LIVE
MARKER = "tower-exit-portal-v1"
MAP_SECTION, MAP_ID = "Map4", "400000900"
EXIT = dict(pn="west01", pt=2, tm=100_000_000.0, tn="west01", x=60, y=968, script="", delay=0, hideTooltip=0, onlyOnce=0)


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    root = story.amf.Parser(raw).value()
    maps = fields(root)[MAP_SECTION]
    record = unpack(fields(maps)[MAP_ID])
    portals = fields(record)["portal"]
    if "1" in fields(portals):
        raise ValueError("portal 1 already exists")
    put(portals, "1", obj(**EXIT))
    put(maps, MAP_ID, story.pack(record))
    data = story.amf.write(root)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result


def read_back_problems(directory: Path, before: bytes) -> list[str]:
    """Only portal 1 of this map is new; every other map and section is unchanged."""
    problems = []
    data = (directory / "dat/GameData.dat").read_bytes()
    manifest = json.loads((directory / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
    if hashlib.sha256(data).hexdigest() != manifest["runtimeGameDataSha256"]:
        problems.append("GameData sha256 differs from the manifest")
    old_root, new_root = fields(story.amf.Parser(before).value()), fields(story.amf.Parser(data).value())
    for section in old_root:
        if section == MAP_SECTION:
            old_maps, new_maps = fields(old_root[section]), fields(new_root[section])
            others = [m for m in old_maps if m != MAP_ID and old_maps[m] != new_maps[m]]
            if others:
                problems.append(f"other maps changed: {others[:5]}")
        elif plain(old_root[section]) != plain(new_root[section]):
            problems.append(f"section {section} changed")
    old_record = plain(unpack(fields(old_root[MAP_SECTION])[MAP_ID]))
    new_record = plain(unpack(fields(new_root[MAP_SECTION])[MAP_ID]))
    if {k for k in old_record if old_record[k] != new_record[k]} != {"portal"}:
        problems.append("more than the portal list changed")
    if new_record["portal"] != {**old_record["portal"], "1": EXIT}:
        problems.append("portal list is not old + exit")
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
