"""Walk speed brought down so the sources add up to something sane (the character used to reach 709 before any cap).

  百鬼夜行 (意志 503)   level 20 adds 100 (was 126), the other levels in the same proportion
  蹑影追风 (意志 703)   level 20 adds 200 (was 300), 10 per level (was 15)
  柔拳                  the whole fist adds 100 at stage 11 (was 190); the server adds the stages up, so stages 5 to 11 hold 13, 27, 40, 5, 5, 5, 5

Run with --apply to write the live files (a backup must exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "walk-speed-rebalance-v1"
BAI_GUI_OLD_MAX, BAI_GUI_NEW_MAX = 126, 100
SHADOW_STEP = 10
FIST_STAGES = {5: 13, 6: 27, 7: 40, 8: 5, 9: 5, 10: 5, 11: 5}


def set_levels(spirit_items, spirit_id: str, value_of_level) -> None:
    item = fields(spirit_items)[spirit_id]
    values = fields(fields(item)["spec"])["attrValues"]
    for level in range(1, 21):
        put(values, f"level{level}", value_of_level(level, int(fields(values)[f"level{level}"])))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    spirit = root["Spirit"]
    spirit_items = unpack(fields(spirit)["items"])
    set_levels(spirit_items, "503", lambda level, old: BAI_GUI_NEW_MAX if level == 20 else round(old * BAI_GUI_NEW_MAX / BAI_GUI_OLD_MAX))
    set_levels(spirit_items, "703", lambda level, old: SHADOW_STEP * level)
    put(spirit, "items", story.pack(spirit_items))
    etc = fields(root["Etc"])
    config = unpack(etc["RouQuan"])
    for stage, value in FIST_STAGES.items():
        walk = [a for a in fields(fields(fields(config)[f"stage{stage}"])["attrs"]).values() if fields(a)["type"] == "wlkspeed"]
        assert len(walk) == 1, stage
        put(walk[0], "value", value)
    put(root["Etc"], "RouQuan", story.pack(config))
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
    print("sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    sys.exit(main())
