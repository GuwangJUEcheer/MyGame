"""Stop the client crashing on the maps that hide their minimap.

MapRender.addSmallMap reads `.image` of PicTool.getMiniMap(map) without a null check, and getMiniMap returns null for a map with
info.hideMinimap = 1, so entering one (雪姬忍法帖 and the seven movie dungeons) throws before anything is drawn and the page goes black.
Every such map gets hideMinimap = 0: it uses the minimap picture already named in its miniMap record.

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
MARKER = "minimap-shown-on-new-maps-v1"


def show_minimaps(root) -> int:
    changed = 0
    for section_name, section in list(root.items()):
        if not (str(section_name).startswith("Map") and str(section_name)[3:].isdigit()):
            continue
        for map_id in list(fields(section)):
            record = unpack(fields(section)[map_id])
            info = fields(record).get("info")
            if info is not None and fields(info).get("hideMinimap") == 1:
                put(info, "hideMinimap", 0)
                put(section, map_id, story.pack(record))
                changed += 1
    return changed


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    maps = show_minimaps(fields(node))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, maps


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, maps = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("maps changed", maps, "sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
