"""Adds the actions painted in movie_expansion/anim_samples/<mob id>_<action>/ (see movie_expansion/tools/anim_samples.py and anim_package.py) to their Mob records.

Each package folder holds package/mob_<action>_section.json (the frames to add) and package/swf/Mob/<swf>.swf (the new pictures). Only the named Mob record gets the section, and
the new swf is a new file: no other Mob record and no existing swf changes. The client takes a swf's version from its folder (swf/Mob), never per file, so a new file needs no
version registration (VersionManager.getVersion).

python add_missing_mob_actions.py                          validate everything in memory
python add_missing_mob_actions.py --copy-to DIR            also write the patched files into DIR (a local copy: dat/GameData.dat, the manifest, swf/Mob/...) and read them back
python add_missing_mob_actions.py --apply                  write the live files (stop the server first, a backup must exist)
"""
from __future__ import annotations

import argparse
import hashlib
import json
import shutil
import sys
from dataclasses import dataclass
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import build_fire_temple_gameplay as story  # noqa: E402
from patch_tsuchikage_model import fields, obj, put, unpack  # noqa: E402

LIVE = story.LIVE
SAMPLES = LIVE.parents[1] / "movie_expansion" / "anim_samples"
FRAME_KEYS = ("value", "origin", "delay", "lt", "rb", "head")


@dataclass(frozen=True)
class Package:
    mob_id: str
    action: str
    section: dict
    swf_name: str
    swf_path: Path
    records: tuple[str, ...]          # every Mob record that gets the section; they all point at the one swf

    def marker(self, record_id: str) -> str:
        return f"mob-action-{record_id}-{self.action}-v1"


def packages(root: Path = SAMPLES) -> list[Package]:
    found = []
    for folder in sorted(root.glob("*_*/package")):
        mob_id, action = folder.parent.name.split("_", 1)
        section = json.loads((folder / f"mob_{action}_section.json").read_text(encoding="utf-8"))
        records_file = folder / "records.json"
        records = tuple(json.loads(records_file.read_text(encoding="utf-8"))) if records_file.exists() else (mob_id,)
        swf_name = f"Mob_{mob_id}_{action}"
        found.append(Package(mob_id, action, section, swf_name, folder / "swf" / "Mob" / f"{swf_name}.swf", records))
    return found


def frame_node(frame: dict):
    return obj(value=obj(**frame["value"]), origin=obj(**frame["origin"]), delay=frame["delay"], lt=obj(**frame["lt"]), rb=obj(**frame["rb"]), head=obj(**frame["head"]))


def art_of(record) -> str:
    """The swf of a record's attack1 pictures: records with the same art draw the same monster."""
    return str(fields(fields(fields(fields(record)["attack1"])["0"])["value"])["swfName"])


def patch(raw: bytes, manifest: dict, items: list[Package]):
    """(data, manifest, swfs) for the packages not yet in; ValueError when one is already in or does not fit its record."""
    node = story.amf.Parser(raw).value()
    mobs = fields(fields(node)["Mob"])
    swfs, markers = {}, []
    for item in items:
        if set(item.section) != {str(n) for n in range(len(item.section))}:
            raise ValueError(f"{item.mob_id}/{item.action}: frames are not numbered 0..{len(item.section) - 1}")
        art = art_of(unpack(mobs[item.records[0]]))
        for record_id in item.records:
            if item.marker(record_id) in manifest.get("projectOverlays", ()):
                raise ValueError(f"{item.marker(record_id)} is already installed")
            record = unpack(mobs[record_id])
            if item.action in fields(record):
                raise ValueError(f"Mob {record_id} already has {item.action}")
            if art_of(record) != art:
                raise ValueError(f"Mob {record_id} does not use the art {art} of {item.records[0]}")
            put(record, item.action, obj(**{number: frame_node(frame) for number, frame in item.section.items()}))
            put(fields(node)["Mob"], record_id, story.pack(record))
            markers.append(item.marker(record_id))
        swfs[f"swf/Mob/{item.swf_name}.swf"] = item.swf_path.read_bytes()
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].extend(markers)
    return data, result, swfs


def plain(node):
    return {key: plain(value) for key, value in fields(node).items()} if type(node).__name__ == "Obj" else node


def read_back_problems(directory: Path, before: bytes, items: list[Package]) -> list[str]:
    """Open the written files again: every new frame resolves to a class in its swf, nothing else in the Mob section changed, the manifest hash matches."""
    sys.path.insert(0, str(HERE.parents[1] / "movie_expansion" / "tools"))
    import extract_mob_refs
    problems = []
    data = (directory / "dat/GameData.dat").read_bytes()
    manifest = json.loads((directory / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
    if hashlib.sha256(data).hexdigest() != manifest["runtimeGameDataSha256"]:
        problems.append("GameData sha256 differs from the manifest")
    old = fields(fields(story.amf.Parser(before).value())["Mob"])
    new = fields(fields(story.amf.Parser(data).value())["Mob"])
    touched = {record_id for item in items for record_id in item.records}
    if set(old) != set(new):
        problems.append("the set of Mob ids changed")
    for mob_id in old:
        if mob_id not in touched and old[mob_id] != new[mob_id]:
            problems.append(f"Mob {mob_id} changed but is not in a package")
    classes: dict[str, set] = {}
    for item in items:
        for record_id in item.records:
            record = fields(unpack(new[record_id]))
            before_record = fields(unpack(old[record_id]))
            for name in before_record:
                if plain(before_record[name]) != plain(record[name]):
                    problems.append(f"Mob {record_id}: {name} changed")
            if set(record) - set(before_record) != {item.action}:
                problems.append(f"Mob {record_id}: sections added besides {item.action}: {sorted(set(record) - set(before_record))}")
            frames = fields(record[item.action])
            if len(frames) != len(item.section):
                problems.append(f"Mob {record_id}/{item.action}: {len(frames)} frames read back, {len(item.section)} written")
            for number, frame in frames.items():
                value = fields(fields(frame)["value"])
                swf_file = directory / "swf" / "Mob" / f"{value['swfName']}.swf"
                if not swf_file.exists():
                    problems.append(f"{record_id}/{item.action}/{number}: {swf_file.name} is missing")
                elif value["className"] not in classes.setdefault(swf_file.name, set(extract_mob_refs.frames_of(swf_file))):
                    problems.append(f"{record_id}/{item.action}/{number}: class {value['className']} is not in {swf_file.name}")
    return problems


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--copy-to", type=Path)
    parser.add_argument("--apply", action="store_true")
    arguments = parser.parse_args()
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    raw = (LIVE / "dat/GameData.dat").read_bytes()
    items = packages()
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding="utf-8")), items)
    print("sha256", manifest["runtimeGameDataSha256"], "|", ", ".join(f"{r}/{i.action}" for i in items for r in i.records), "|", len(swfs), "swfs")
    if arguments.copy_to:
        target = arguments.copy_to
        (target / "dat").mkdir(parents=True, exist_ok=True)
        for relative, body in swfs.items():
            (target / relative).parent.mkdir(parents=True, exist_ok=True)
            (target / relative).write_bytes(body)
        (target / "dat/GameData.dat").write_bytes(data)
        (target / "nya211-gamedata-authority.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        problems = read_back_problems(target, raw, items)
        print("read back:", "no problems" if not problems else "\n  " + "\n  ".join(problems))
    if arguments.apply:
        for relative, body in swfs.items():
            (LIVE / relative).write_bytes(body)
        (LIVE / "dat/GameData.dat").write_bytes(data)
        manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print("applied")
    elif not arguments.copy_to:
        print("validated; use --copy-to DIR for a local copy or --apply to write")


if __name__ == "__main__":
    main()
