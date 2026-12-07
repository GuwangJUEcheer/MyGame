"""The seven movie dungeons by level band: 30-50, 50-70, 70-90, 90-110, 110-130, 130-150, 150-170.

A dungeon is entered by killing ordinary monsters of its entrance maps (movie_dungeons.json), so each dungeon moves to four maps whose monsters are of its band,
asks for the band's lower level, and its monsters (and the hidden Boss) are rebuilt for the band: levels spread over the band in their old order, life, attack,
defence, experience and evasion follow the real monsters of that level (each keeps its old share of them, so Bosses stay Bosses) and their jutsu level follows.

Run with --apply to write the live GameData, its manifest hash and movie_dungeons.json (stop the server first).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import statistics
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(HERE.parent / "balance_design"))
import build_candidate_design as design
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
DUNGEON_CONFIG = HERE.parent / "movie_dungeons.json"
MARKER = "movie-dungeons-level-bands-v1"
# copy id -> (lowest level, highest level, the four maps whose monsters are of the band)
BANDS = {
    30_002: (30, 50, (105_010_000, 105_020_000, 105_030_000, 105_040_000)),
    30_003: (50, 70, (106_010_000, 106_020_000, 106_040_000, 107_010_000)),
    30_006: (70, 90, (108_010_000, 108_020_000, 108_040_000, 109_010_000)),
    30_004: (90, 110, (110_010_000, 110_020_000, 110_030_000, 110_040_000)),
    30_005: (110, 130, (112_010_000, 112_020_000, 113_010_000, 113_020_000)),
    30_007: (130, 150, (112_030_000, 112_040_000, 113_030_000, 113_040_000)),
    30_008: (150, 170, (115_200_000, 115_210_000, 115_340_000, 115_380_000)),
}
STATS = ("max_hp", "attack", "defence", "experience", "evasion")
INFO_KEYS = ("maxHP", "atk", "def", "exp", "eva")
DEFENCE_SHARE_CAP = 2          # a Boss of the high levels was built with a defence far above the monsters'; at a low level that would make it unhittable
ANCHOR_BANDS = ((30, 50), (50, 70), (70, 90), (90, 110), (110, 130), (130, 150))


def real_monster_anchors(catalog) -> list[tuple[float, list[float]]]:
    """(band centre, median life/attack/defence/experience/evasion) of the ordinary monsters of the open world in each band."""
    monsters = {}
    for map_id in catalog.map_names:
        game_map = catalog.get_map(map_id) if map_id // 1_000_000 < 117 else None
        for monster in (game_map.monsters if game_map else ()):
            definition = catalog.get_monster_definition(monster.template_id)
            if not definition.boss and not definition.name.startswith("【精英】"):
                monsters[monster.template_id] = definition
    anchors = []
    for low, high in ANCHOR_BANDS:
        rows = [definition for definition in monsters.values() if low <= definition.level <= high]
        anchors.append(((low + high) / 2, [statistics.median(getattr(definition, stat) for definition in rows) for stat in STATS]))
    return anchors


def stats_at(anchors, level: float) -> list[float]:
    """The anchors read as a curve, straight on a log scale between centres and carried on at the slope of the last segment beyond them."""
    index = max(0, min(len(anchors) - 2, next((i for i in range(len(anchors) - 1) if level < anchors[i + 1][0]), len(anchors) - 2)))
    (low_level, low), (high_level, high) = anchors[index], anchors[index + 1]
    share = (level - low_level) / (high_level - low_level)
    return [math.exp(math.log(a) + share * (math.log(b) - math.log(a))) for a, b in zip(low, high)]


def new_level(old: int, old_range: tuple[int, int], band: tuple[int, int]) -> int:
    span = max(1, old_range[1] - old_range[0])
    return round(band[0] + (old - old_range[0]) * (band[1] - band[0]) / span)


def dungeon_template_ids(root, copy_id: int, config: dict) -> list[int]:
    ids = {config[str(copy_id)]["finalBossId"], config[str(copy_id)]["hiddenBossId"]}
    copy = fields(unpack(fields(root["Etc"])["FuBen_Hide"]))[str(copy_id)]
    for entry in fields(fields(copy)["maps"]).values():
        game_map = unpack(fields(root["Map1"])[str(int(fields(entry)["mapid"]))])
        ids |= {int(fields(life)["id"]) for life in fields(fields(game_map)["life"]).values() if fields(life).get("type") == "m"}
    return sorted(identifier for identifier in ids if identifier)


def rebuild_monsters(root, copy_id: int, config: dict, anchors) -> int:
    template_ids = dungeon_template_ids(root, copy_id, config)
    records = {i: unpack(fields(root["Mob"])[str(i)]) for i in template_ids}
    old_levels = {i: int(fields(fields(r)["info"])["level"]) for i, r in records.items()}
    old_range, (low, high, _) = (min(old_levels.values()), max(old_levels.values())), BANDS[copy_id]
    for template_id, record in records.items():
        info = fields(record)["info"]
        old, new = old_levels[template_id], new_level(old_levels[template_id], old_range, (low, high))
        attack, defence, life = design.monster_curve(old)
        curve_old = (life, attack, defence)          # the design curve lists attack, defence, life: the order of INFO_KEYS here is life, attack, defence
        before = [float(fields(info)[key]) for key in INFO_KEYS]
        anchored_old, anchored_new = stats_at(anchors, old), stats_at(anchors, new)
        for position, key in enumerate(INFO_KEYS):
            share = before[position] / (curve_old[position] if position < 3 else anchored_old[position])
            share = min(share, DEFENCE_SHARE_CAP) if key == "def" else share
            put(info, key, max(1, round(anchored_new[position] * share)))
        put(info, "level", new)
        for row in fields(fields(info).get("skill", story.obj())).values():
            if int(fields(row).get("level", 0)) == old:
                put(row, "level", new)
        put(root["Mob"], str(template_id), story.pack(record))
    return len(records)


def move_entrances(root, copy_id: int) -> None:
    low, _, portal_maps = BANDS[copy_id]
    etc = root["Etc"]
    table = unpack(fields(etc)["FuBen_Hide"])
    copy = fields(table)[str(copy_id)]
    put(copy, "reqLevel", str(low))
    put(copy, "returnMap", portal_maps[0])
    put(etc, "FuBen_Hide", story.pack(table))
    for index, entry in fields(fields(copy)["maps"]).items():
        map_id = str(int(fields(entry)["mapid"]))
        game_map = unpack(fields(root["Map1"])[map_id])
        put(fields(game_map)["info"], "reqLevel", low)
        if int(index) == 0:
            put(fields(game_map)["info"], "returnMap", portal_maps[0])
            put(fields(fields(game_map)["portal"])["0"], "tm", portal_maps[0])
        put(root["Map1"], map_id, story.pack(game_map))


def patch(raw: bytes, manifest: dict, config: dict, catalog):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    anchors = real_monster_anchors(catalog)
    rebuilt = sum(rebuild_monsters(root, copy_id, config, anchors) for copy_id in BANDS)
    for copy_id in BANDS:
        move_entrances(root, copy_id)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    moved = json.loads(json.dumps(config))
    for copy_id, (_, _, portal_maps) in BANDS.items():
        moved[str(copy_id)]["portalMaps"] = list(portal_maps)
    return data, result, moved, rebuilt


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    import fake_flash_server as game
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    config = json.loads(DUNGEON_CONFIG.read_text(encoding="utf-8"))
    data, manifest, moved, rebuilt = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")), config, game.GAME_DATA_CATALOG)
    print("monsters rebuilt", rebuilt, "sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    DUNGEON_CONFIG.write_text(json.dumps(moved, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
