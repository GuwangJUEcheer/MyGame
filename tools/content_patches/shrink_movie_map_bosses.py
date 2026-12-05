"""The painted Q-version Bosses of the movie dungeons' maps 1-3 (add_movie_map_bosses.py) were 250-330 px tall, 2-3 times a player (113) and twice the usual Boss (median 160).

Each is redrawn from its painted frames at a body height of BODY_HEIGHT px (never enlarged; 水木 stands 103, an ordinary Boss about 160, a player 113). It always works from the painted frames, so it can be run again with another height: the pictures, and the origin / lt / rb / head of every frame in the record, are
scaled by the same factor. Bosses that wear an existing Boss's model (model_of) are not touched.

Run with --apply to write the live files (the server must be stopped and a backup must exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import add_movie_map_bosses as bosses
import build_fire_temple_gameplay as story
import swf_writer
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = "movie-map-bosses-size-v1"
BODY_HEIGHT = 170


def scaled(row: dict, factor: float) -> dict:
    result = dict(row)
    for key in ("origin", "lt", "rb", "head"):
        result[key] = [round(value * factor) for value in row[key]]
    return result


def factor_of(table: dict) -> float:
    stand = table["stand"][0]
    return min(1.0, BODY_HEIGHT / (stand["rb"][1] - stand["lt"][1]))


def redress(record, boss: bosses.NewBoss) -> tuple[dict[str, bytes], float]:
    """bosses.dress with every picture and frame measure scaled by one factor."""
    table = json.loads((boss.folder / "frame_table.json").read_text(encoding="utf-8"))
    factor = factor_of(table)
    bundle, pictures = f"Mob_{boss.boss_id}", {}
    for action in bosses.FRAME_ACTIONS:
        frames = {}
        for row in table[action]:
            class_name = f"{bundle}_{action}_{row['frame']}"
            picture = Image.open(boss.folder / "frames" / f"{boss.art_id}_{action}_{row['frame']}.png").convert("RGBA")
            pictures[class_name] = picture.resize((max(1, round(picture.width * factor)), max(1, round(picture.height * factor))), Image.Resampling.LANCZOS)
            frames[str(row["frame"])] = bosses.frame_node(scaled(row, factor), bundle, class_name)
        put(record, action, obj(**frames))
    put(record, "jump", obj(**{"0": bosses.frame_node(scaled(table["stand"][0], factor), bundle, f"{bundle}_stand_0")}))
    portrait_name = f"{bundle}_info_portrait"
    portrait = pictures[f"{bundle}_stand_0"].copy()
    portrait.thumbnail((60, 60), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (62, 62))
    canvas.alpha_composite(portrait, ((62 - portrait.width) // 2, 61 - portrait.height))
    put(fields(record)["info"], "portrait", obj(value=obj(swfName=portrait_name, className=portrait_name), origin=obj(x=31, y=31)))
    return {f"swf/Mob/{bundle}.swf": swf_writer.build_swf(pictures), f"swf/Mob/{portrait_name}.swf": swf_writer.build_swf({portrait_name: canvas})}, factor


def patch(raw: bytes, manifest: dict):
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs, factors = {}, {}
    for boss in bosses.NEW_BOSSES:
        if boss.model_of is not None or not bosses.ready(boss):
            continue
        record = unpack(fields(root["Mob"])[str(boss.boss_id)])
        boss_swfs, factors[boss.boss_id] = redress(record, boss)
        swfs.update(boss_swfs)
        put(root["Mob"], str(boss.boss_id), story.pack(record))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    if MARKER not in result["projectOverlays"]:
        result["projectOverlays"].append(MARKER)
    return data, result, swfs, factors


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, swfs, factors = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"], {boss_id: round(factor, 2) for boss_id, factor in factors.items()})
    if not apply:
        print("validated; use --apply to write")
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    sys.exit(main())
