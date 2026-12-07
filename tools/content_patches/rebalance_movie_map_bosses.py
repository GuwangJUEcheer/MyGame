"""The Bosses of the movie dungeons' maps 1-3 (add_movie_map_bosses.py) brought into the dungeons' level bands, and two smaller repairs.

  levels   they had been built on the world Boss nearest to a level range of 110-200, in dungeons whose monsters are of levels 30-170 (rebalance_movie_dungeons_to_level_bands.py).
           A Boss now stands at 35%, 60% and 85% of the way from the band's lower level to its final Boss's level (the first, second and third map), and his life, attack, defence,
           experience and evasion are those of the real monsters of that level times the share the dungeon's final Boss has over them, so he is a Boss like the final one, a little
           weaker. His jutsu level follows. tools/movie_map_bosses.json gets the new levels (the server scales his drops by them).
  idle     a Boss's standing animation shows two of its pictures (like every other monster of the dungeons), not four
  map      a map with fewer than 35 places for ordinary monsters gets copies of its own places up to 35

Run with --apply to write the live files (a backup must exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import add_movie_map_bosses as bosses
import build_fire_temple_gameplay as story
import rebalance_movie_dungeons_to_level_bands as bands
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "movie-map-bosses-rebalance-v1"
SHARE_OF_THE_WAY = {1: 0.35, 2: 0.60, 3: 0.85}
STAND_FRAMES = (0, 2)                      # the two pictures the standing animation alternates
MIN_PLACES, PLACE_SHIFT = 35, 40


def level_of(boss_config: dict, dungeon: dict, final_level: int) -> int:
    low, _, _ = bands.BANDS[boss_config["copyId"]]
    return round(low + (final_level - low) * SHARE_OF_THE_WAY[boss_config.get("mapNumber", 1)])


def final_boss_shares(root, final_id: int, anchors) -> tuple[int, list[float]]:
    """The final Boss's level and what share of the real monsters' numbers at that level each of his stats is."""
    info = fields(fields(unpack(fields(root["Mob"])[str(final_id)]))["info"])
    level = int(info["level"])
    anchored = bands.stats_at(anchors, level)
    return level, [float(info[key]) / anchored[position] for position, key in enumerate(bands.INFO_KEYS)]


def rebuild_boss(root, boss_id: str, facts: dict, level: int, shares: list[float], anchors) -> None:
    record = unpack(fields(root["Mob"])[boss_id])
    info = fields(record)["info"]
    anchored = bands.stats_at(anchors, level)
    for position, key in enumerate(bands.INFO_KEYS):
        put(info, key, max(1, round(anchored[position] * shares[position])))
    put(info, "level", level)
    put(info, "skill", bosses.skill_rows(level, facts["special"]))
    stand = fields(record).get("stand")
    if stand is not None and any(name.endswith("_stand_0") for name in stand_classes(stand).values()):
        pictures = [stand_classes(stand)[str(frame)] for frame in STAND_FRAMES]
        for key, frame in fields(stand).items():
            if key.isdigit():
                value = fields(frame)["value"]
                put(value, "className", pictures[int(key) % 2])
    put(root["Mob"], boss_id, story.pack(record))


def stand_classes(stand) -> dict[str, str]:
    return {key: fields(fields(frame)["value"])["className"] for key, frame in fields(stand).items() if key.isdigit()}


def add_missing_places(root, copy_maps: list[int]) -> None:
    """Every ordinary-monster map keeps at least MIN_PLACES places: copies of its own entries, shifted along the ground, fill the gap."""
    maps_root = root["Map1"]
    for map_id in copy_maps:
        game_map = unpack(fields(maps_root)[str(map_id)])
        life = fields(game_map)["life"]
        ordinary = [e for e in fields(life).values() if fields(e).get("type") == "m" and int(fields(e)["id"]) < 2_000_000]
        for number in range(max(0, MIN_PLACES - len(ordinary))):
            source_entry = ordinary[(number * 3 + len(ordinary) // 2) % len(ordinary)]
            copy = story.clone(source_entry)
            shift = PLACE_SHIFT * (number + 1)
            for key in ("x", "rx0", "rx1"):
                put(copy, key, int(fields(source_entry)[key]) + shift)
            life.dynamic.append((str(len(fields(life))), copy))
        put(maps_root, str(map_id), story.pack(game_map))


def map_ids_of(root, copy_id: str) -> list[int]:
    copy = fields(unpack(fields(root["Etc"])["FuBen_Hide"]))[copy_id]
    return [int(fields(entry)["mapid"]) for entry in fields(fields(copy)["maps"]).values()]


def patch(raw: bytes, manifest: dict, config: dict, dungeons: dict, catalog):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    anchors = bands.real_monster_anchors(catalog)
    moved = json.loads(json.dumps(config))
    for boss_id, facts in config.items():
        dungeon = dungeons[str(facts["copyId"])]
        final_level, shares = final_boss_shares(root, dungeon["finalBossId"], anchors)
        level = level_of(facts, dungeon, final_level)
        rebuild_boss(root, boss_id, facts, level, shares, anchors)
        moved[boss_id]["level"] = int(fields(fields(unpack(fields(root["Mob"])[boss_id]))["info"])["level"])
    add_missing_places(root, [m for copy_id in dungeons for m in map_ids_of(root, copy_id)])
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, moved


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    import fake_flash_server as game
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    config = json.loads(bosses.CONFIG.read_text(encoding="utf-8"))
    dungeons = json.loads((HERE.parent / "movie_dungeons.json").read_text(encoding="utf-8"))
    data, manifest, moved = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")), config, dungeons, game.GAME_DATA_CATALOG)
    print("sha256", manifest["runtimeGameDataSha256"])
    print({boss_id: (row["copyId"], row.get("mapNumber", 1), config[boss_id]["level"], "->", row["level"]) for boss_id, row in moved.items()})
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    bosses.CONFIG.write_text(json.dumps(moved, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    sys.exit(main())
