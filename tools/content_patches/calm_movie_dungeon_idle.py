"""The idle animation of every monster of the seven movie dungeons stops twisting.

The painted sheets are not consistent from one idle frame to the next: the head and shoulders turn left and right between them, so a standing Boss
(or monster) seems to twist back and forth. Each idle animation now alternates between the two of its own frames that differ least once their feet are
lined up (a single frame when even the best pair differs a lot), so it still breathes a little but keeps one pose. The bitmaps are reused; only the
animation record changes.

Run with --apply to write the live GameData and its manifest hash (stop the server first).
"""
from __future__ import annotations

import argparse
import hashlib
import itertools
import json
import struct
import sys
import zlib
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_fire_temple_gameplay as story
import rebalance_movie_dungeons_to_level_bands as rebalance
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "movie-dungeon-idle-calmed-v1"
DUNGEON_CONFIG = Path(__file__).resolve().parents[1] / "movie_dungeons.json"
DUNGEON_COPY_IDS = range(30_002, 30_009)
CANVAS = 400
SINGLE_FRAME_ABOVE = 0.06           # mean difference (0-1) of the best pair above which the animation keeps one frame
LOSSLESS2 = 36


def bitmaps_of(swf_path: Path) -> dict[str, Image.Image]:
    """class name -> bitmap, for a swf of one DefineBitsLossless2 per class (what swf_writer makes)."""
    data = swf_path.read_bytes()
    body = zlib.decompress(data[8:]) if data[:3] == b"CWS" else data[8:]
    pos = (5 + (body[0] >> 3) * 4 + 7) // 8 + 4
    pictures, names = {}, {}
    while pos < len(body):
        header = struct.unpack_from("<H", body, pos)[0]
        tag, length = header >> 6, header & 63
        pos += 2
        if length == 63:
            length = struct.unpack_from("<I", body, pos)[0]
            pos += 4
        if tag == LOSSLESS2:
            char_id, _, width, height = struct.unpack_from("<HBHH", body, pos)
            pixels = np.frombuffer(zlib.decompress(body[pos + 7:pos + length]), dtype=np.uint8).reshape(height, width, 4)
            pictures[char_id] = Image.fromarray(pixels[:, :, [1, 2, 3, 0]], "RGBA")      # stored as premultiplied ARGB
        elif tag == 76:
            cursor = pos + 2
            for _ in range(struct.unpack_from("<H", body, pos)[0]):
                char_id = struct.unpack_from("<H", body, cursor)[0]
                end = body.index(b"\0", cursor + 2)
                names[body[cursor + 2:end].decode()] = char_id
                cursor = end + 1
        pos += length
    return {name: pictures[char_id] for name, char_id in names.items() if char_id in pictures}


def on_common_canvas(picture: Image.Image, origin: tuple[int, int]) -> np.ndarray:
    canvas = Image.new("RGBA", (CANVAS, CANVAS))
    canvas.paste(picture, (CANVAS // 2 - origin[0], CANVAS - 10 - origin[1]))
    return np.asarray(canvas, dtype=np.float32) / 255


def difference(first: np.ndarray, second: np.ndarray) -> float:
    return float(np.abs(first - second).mean() * 4)


def calmest_pair(pictures: list[np.ndarray]) -> tuple[tuple[int, int], float]:
    return min(((pair, difference(pictures[pair[0]], pictures[pair[1]])) for pair in itertools.combinations(range(len(pictures)), 2)), key=lambda row: row[1])


def idle_frames(record) -> list:
    stand = fields(record)["stand"]
    return [stand_frame for key, stand_frame in sorted(fields(stand).items(), key=lambda row: int(row[0])) if key.isdigit()]


def calm(template_id: int, record) -> tuple[int, float]:
    frames = idle_frames(record)
    swf = bitmaps_of(LIVE / "swf/Mob" / f"Mob_{template_id}.swf")
    pictures = [on_common_canvas(swf[dict(fields(frame)["value"].dynamic)["className"]], tuple(int(v) for v in (fields(fields(frame)["origin"])["x"], fields(fields(frame)["origin"])["y"]))) for frame in frames]
    (first, second), gap = calmest_pair(pictures)
    sequence = [first, first, first, first] if gap > SINGLE_FRAME_ABOVE else [first, second, first, second]
    stand = fields(record)["stand"]
    originals = [story.clone(frame) for frame in frames]
    for position, source in enumerate(sequence):
        put(stand, str(position), originals[source])
    return len(set(sequence)), gap


def all_dungeon_template_ids(root) -> list[int]:
    config = json.loads(DUNGEON_CONFIG.read_text(encoding="utf-8"))
    return sorted({template_id for copy_id in DUNGEON_COPY_IDS for template_id in rebalance.dungeon_template_ids(root, copy_id, config)})


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    report = {}
    for template_id in all_dungeon_template_ids(root):
        record = unpack(fields(root["Mob"])[str(template_id)])
        report[template_id] = calm(template_id, record)
        put(root["Mob"], str(template_id), story.pack(record))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, report


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, report = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    for template_id, (frames, gap) in report.items():
        print(template_id, "frames", frames, "gap", round(gap, 3))
    print("monsters", len(report), "sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
