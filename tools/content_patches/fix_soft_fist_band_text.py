"""The panel of the three new 柔拳 stages said "击杀 1 级的怪物" and the scrolls "击杀100-120级怪物有几率获得": say what really happens.

The 柔拳 panel prints  可通过击杀【levelUp.gain级】的怪物获得【秘笈】, where the original stages keep the monster levels in `gain` (1-20, 20-40 ...). The three new stages had `gain` = 1, so
the panel read "击杀 1 级的怪物". Now stages 9-11 carry the real bands 100-120, 121-140 and 141-180 (the server drops the scroll of the band a non-Boss monster's level falls in, 6% of the kills,
SOFT_FIST_BAND_DROPS), and the three scrolls' descriptions say the same, with the rate and the Boss exception. Run with --apply to write the live files (a backup must exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys

import add_soft_fist_stages as stages
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "soft-fist-band-text-v1"


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    etc = root["Etc"]
    config = unpack(fields(etc)["RouQuan"])
    for new in stages.STAGES:
        put(fields(fields(config)[f"stage{new.number}"])["levelUp"], "gain", stages.band_label(new))
    put(etc, "RouQuan", story.pack(config))
    story.add_names(root, "TeShuWuPin", {new.scroll_id: stages.scroll_strings(new) for new in stages.STAGES})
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
