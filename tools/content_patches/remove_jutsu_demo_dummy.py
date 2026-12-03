"""Takes the 【测试】忍术演示 dummy (monster 2100174) out of GameData: its placements, monster record and name, so a shared package has no test target.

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
from remove_world_npcs import remove_key

LIVE = story.LIVE
MARKER = "jutsu-demo-dummy-removed-v1"
DUMMY = "2100174"


def remove_placements(root) -> int:
    removed = 0
    for map_id, packed in fields(root["Map1"]).items():
        game_map = unpack(packed)
        life = fields(game_map)["life"]
        doomed = [key for key, entry in fields(life).items() if fields(entry).get("type") == "m" and str(fields(entry).get("id")) == DUMMY]
        for key in doomed:
            remove_key(life, key)
        if doomed:
            put(root["Map1"], map_id, story.pack(game_map))
            removed += len(doomed)
    return removed


def remove_record(root) -> None:
    remove_key(root["Mob"], DUMMY)
    names = unpack(fields(root["String"])["Mob"])
    remove_key(names, DUMMY)
    put(root["String"], "Mob", story.pack(names))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already removed")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    removed = remove_placements(root)
    remove_record(root)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, removed


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, removed = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("placements removed", removed, "sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
