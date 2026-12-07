"""Takes the wandering ninja NPCs (monsters 2100190-2100194) out of GameData: their placements in every map and their monster records and names.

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
MARKER = "world-npcs-removed-v1"
NPC_TEMPLATE_IDS = {str(template_id) for template_id in range(2_100_190, 2_100_195)}


def remove_key(node, key) -> None:
    node.dynamic[:] = [(name, value) for name, value in node.dynamic if name != key]


def remove_placements(root) -> int:
    removed = 0
    for map_id, packed in fields(root["Map1"]).items():
        game_map = unpack(packed)
        life = fields(game_map)["life"]
        doomed = [key for key, entry in fields(life).items() if fields(entry).get("type") == "m" and str(fields(entry).get("id")) in NPC_TEMPLATE_IDS]
        for key in doomed:
            remove_key(life, key)
        if doomed:
            put(root["Map1"], map_id, story.pack(game_map))
            removed += len(doomed)
    return removed


def remove_records(root) -> None:
    for template_id in NPC_TEMPLATE_IDS:
        remove_key(root["Mob"], template_id)
    names = unpack(fields(root["String"])["Mob"])
    for template_id in NPC_TEMPLATE_IDS:
        remove_key(names, template_id)
    put(root["String"], "Mob", story.pack(names))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already removed")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    removed = remove_placements(root)
    remove_records(root)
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
