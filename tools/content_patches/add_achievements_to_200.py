"""Grow ChengJiu from 128 to 200 nodes and give the six mislabelled pet/insect nodes the condition type their description asks for.

Appends the 72 nodes of achievement_specs_200.py to the end of Tab1..Tab5 (node numbers stay contiguous), each cloned from an existing node of the
same tab so it reuses that node's icon. Nodes 4:21..4:26 get CHONG_WU_PING_JI / CHONG_WU_MAN_WU_XING / CHONG_WU_MAN_QIAN_LI / CHONG_WU_MAN_JI_NENG /
KUNCHONG_QIANG_HUA (x2). Nothing else in GameData changes.

python add_achievements_to_200.py                    validate in memory
python add_achievements_to_200.py --copy-to DIR      also write dat/GameData.dat + manifest into DIR (a local copy) and read them back
python add_achievements_to_200.py --apply            write the live files (stop the server first, a backup must exist)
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
from achievement_specs_200 import NODES  # noqa: E402
from patch_tsuchikage_model import fields, obj, put, unpack  # noqa: E402

LIVE = story.LIVE
MARKER = "achievements-200-v1"
RETYPED = {21: "CHONG_WU_PING_JI", 22: "CHONG_WU_MAN_WU_XING", 23: "CHONG_WU_MAN_QIAN_LI", 24: "CHONG_WU_MAN_JI_NENG", 25: "KUNCHONG_QIANG_HUA", 26: "KUNCHONG_QIANG_HUA"}


def plain(node):
    return {key: plain(value) for key, value in fields(node).items()} if type(node).__name__ == "Obj" else node


def read_node(value):
    return unpack(value) if isinstance(value, bytes) else value


def node_keys(tab) -> list[str]:
    return [key for key in fields(tab) if key.startswith("node")]


def icon_donor(tab, icon_from: tuple[str, str]):
    """The existing node of this tab whose icon is (swfName, className), cloned so the new node reuses it."""
    for key in node_keys(tab):
        icon = fields(fields(read_node(fields(tab)[key]))["icon"])["value"]
        if (fields(icon)["swfName"], fields(icon)["className"]) == icon_from:
            return read_node(fields(tab)[key])
    raise ValueError(f"no node of this tab uses icon {icon_from}")


def build_node(donor, spec: dict, index: int):
    node = story.clone(donor)
    put(node, "name", spec["name"])
    put(node, "desc", spec["desc"])
    put(node, "point", spec["point"])
    put(node, "title", spec["title"])
    put(node, "nodeId", str(index))
    put(node, "gonggao", 0)
    put(node, "condition", obj(value=spec["value"], sourceid=spec["sourceid"], type=spec["type"]))
    put(node, "encourage", obj(**{str(slot): obj(quantity=quantity, itemid=item) for slot, (item, quantity) in enumerate(spec["rewards"])}))
    return node


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    root = story.amf.Parser(raw).value()
    chengjiu = fields(root)["ChengJiu"]
    for tab_number in range(1, 6):
        tab_key = f"Tab{tab_number}"
        tab = unpack(fields(chengjiu)[tab_key])
        count = len(node_keys(tab))
        new_specs = sorted((spec for spec in NODES if spec["tab"] == tab_number), key=lambda spec: spec["node"])
        if [spec["node"] for spec in new_specs] != list(range(count + 1, count + 1 + len(new_specs))):
            raise ValueError(f"{tab_key}: new node numbers must continue after node{count}")
        for spec in new_specs:
            put(tab, f"node{spec['node']}", build_node(icon_donor(tab, spec["icon_from"]), spec, spec["node"]))
        if tab_number == 4:
            for index, condition_type in RETYPED.items():
                node = read_node(fields(tab)[f"node{index}"])
                put(fields(node)["condition"], "type", condition_type)
        put(chengjiu, tab_key, story.pack(tab))
    data = story.amf.write(root)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result


def read_back_problems(directory: Path, before: bytes) -> list[str]:
    """Open the written files again: 200 contiguous nodes, the 128 old ones unchanged except the six retyped, nothing outside ChengJiu changed."""
    problems = []
    data = (directory / "dat/GameData.dat").read_bytes()
    manifest = json.loads((directory / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
    if hashlib.sha256(data).hexdigest() != manifest["runtimeGameDataSha256"]:
        problems.append("GameData sha256 differs from the manifest")
    old_root, new_root = fields(story.amf.Parser(before).value()), fields(story.amf.Parser(data).value())
    for section in old_root:
        if section != "ChengJiu" and plain(old_root[section]) != plain(new_root[section]):
            problems.append(f"section {section} changed")
    total = 0
    for tab_number in range(1, 6):
        old_tab = unpack(fields(old_root["ChengJiu"])[f"Tab{tab_number}"])
        new_tab = unpack(fields(new_root["ChengJiu"])[f"Tab{tab_number}"])
        old_keys, new_keys = node_keys(old_tab), node_keys(new_tab)
        total += len(new_keys)
        if sorted(new_keys, key=lambda key: int(key[4:])) != [f"node{i}" for i in range(1, len(new_keys) + 1)]:
            problems.append(f"Tab{tab_number}: nodes are not contiguous")
        if fields(new_tab)["name"] != fields(old_tab)["name"]:
            problems.append(f"Tab{tab_number}: tab name changed")
        for key in old_keys:
            old_node, new_node = plain(read_node(fields(old_tab)[key])), plain(read_node(fields(new_tab)[key]))
            allowed = {"condition"} if tab_number == 4 and int(key[4:]) in RETYPED else set()
            changed = {field for field in old_node if old_node[field] != new_node[field]}
            if changed - allowed:
                problems.append(f"Tab{tab_number}.{key}: {sorted(changed - allowed)} changed")
    if total != 200:
        problems.append(f"{total} nodes after the patch, expected 200")
    names = [fields(read_node(fields(unpack(fields(new_root['ChengJiu'])[f'Tab{t}']))[k]))["name"] for t in range(1, 6) for k in node_keys(unpack(fields(new_root['ChengJiu'])[f'Tab{t}']))]
    if len(set(names)) != len(names):
        problems.append("duplicate achievement names")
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
