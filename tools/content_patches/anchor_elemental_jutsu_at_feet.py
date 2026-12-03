"""The 26 elemental jutsu (9503-9528) are drawn standing on the ground where the caster (or the monster they hit) stands.

Their frames were anchored on the middle of the body, and the art rises far above that point, so beside a tall caster such as 须佐 the fire hung over its head.
Every frame of `effect` and of the target's `hit` now has its origin FEET_MARGIN pixels above the bottom of the bitmap.

Run with --apply to write the live GameData and its manifest hash (stop the server first).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct
import sys
import zlib
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
SKILL_DIR = LIVE / "swf/Skill"
MARKER = "elemental-jutsu-anchored-at-feet-v1"
ELEMENTAL_IDS = range(9_503, 9_529)
FEET_MARGIN = 8
LOSSLESS_TAGS = (20, 36)


def bitmap_heights(swf_path: Path):
    """The heights of the bitmaps by character id, and the decompressed swf."""
    data = swf_path.read_bytes()
    body = zlib.decompress(data[8:]) if data[:3] == b"CWS" else data[8:]
    pos = (5 + (body[0] >> 3) * 4 + 7) // 8 + 4
    heights: dict[int, int] = {}
    while pos < len(body):
        header = struct.unpack_from("<H", body, pos)[0]
        tag, length = header >> 6, header & 63
        pos += 2
        if length == 63:
            length = struct.unpack_from("<I", body, pos)[0]
            pos += 4
        if tag in LOSSLESS_TAGS:
            heights[struct.unpack_from("<H", body, pos)[0]] = struct.unpack_from("<H", body, pos + 5)[0]
        pos += length
    return heights, body


def class_heights(swf_path: Path) -> dict[str, int]:
    heights, body = bitmap_heights(swf_path)
    pos = (5 + (body[0] >> 3) * 4 + 7) // 8 + 4
    result: dict[str, int] = {}
    while pos < len(body):
        header = struct.unpack_from("<H", body, pos)[0]
        tag, length = header >> 6, header & 63
        pos += 2
        if length == 63:
            length = struct.unpack_from("<I", body, pos)[0]
            pos += 4
        if tag == 76:
            cursor = pos + 2
            for _ in range(struct.unpack_from("<H", body, pos)[0]):
                char_id = struct.unpack_from("<H", body, cursor)[0]
                end = body.index(b"\0", cursor + 2)
                if char_id in heights:
                    result[body[cursor + 2:end].decode()] = heights[char_id]
                cursor = end + 1
        pos += length
    return result


def anchor_frames(frames, heights: dict[str, int]) -> int:
    changed = 0
    for frame in fields(frames).values():
        if "origin" not in fields(frame):
            continue
        height = heights[fields(fields(frame)["value"])["className"]]
        put(fields(frame)["origin"], "y", height - FEET_MARGIN)
        changed += 1
    return changed


def anchor_jutsu(table) -> int:
    changed = 0
    for skill_id in ELEMENTAL_IDS:
        record = fields(table).get(f"{skill_id:07d}")
        heights = class_heights(SKILL_DIR / f"Skill_000_skill_{skill_id:07d}_hit_0.swf")
        changed += anchor_frames(fields(record)["effect"], heights)
        changed += anchor_frames(fields(fields(record)["hit"])["0"], heights)
    return changed


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root["Skill"])["000"])
    changed = anchor_jutsu(fields(skills)["skill"])
    put(root["Skill"], "000", story.pack(skills))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, changed


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, changed = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("frames anchored", changed, "sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
