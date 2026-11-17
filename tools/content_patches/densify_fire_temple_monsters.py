"""Spread Fire Temple monsters over every flat platform instead of one or two ledges.

The approach map had none; the other three were sparse. Run with --apply to
write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'fire-temple-monsters-spread-over-all-platforms-v1'

SCOUT, WIND_MASK, LIGHTNING_MASK, FIRE_MASK = 1000055, 1000056, 1000057, 1000058
# Each map repeats its cycle along every platform, so the quest targets
# (scouts and wind masks in the forest, lightning masks in the ravine,
# fire masks in the temple) always appear in numbers.
MOB_CYCLES = {
    114010000: (SCOUT, SCOUT, WIND_MASK),
    114020000: (SCOUT, SCOUT, WIND_MASK),
    114030000: (LIGHTNING_MASK, LIGHTNING_MASK, SCOUT),
    114040000: (FIRE_MASK, FIRE_MASK, LIGHTNING_MASK),
}
# Platforms that already hold NPCs or Bosses stay free of ordinary monsters.
RESERVED_FOOTHOLDS = {114010000: {9, 10, 11}, 114040000: {73, 43}}
SPACING = 260
MIN_PLATFORM_WIDTH = 200
EDGE_MARGIN = 50
PORTAL_CLEARANCE = 130
GROUND_OFFSET = 3
RESPAWN_SECONDS = 20
PATROL_RADIUS = 220


def flat_platforms(game_map) -> dict[int, tuple[int, int, int]]:
    """Foothold id -> (left, right, y) for every flat foothold."""
    platforms: dict[int, tuple[int, int, int]] = {}

    def walk(node) -> None:
        for key, value in fields(node).items():
            if not hasattr(value, 'dynamic'):
                continue
            data = fields(value)
            if 'x1' in data:
                if data['y1'] == data['y2']:
                    platforms[int(key)] = (min(data['x1'], data['x2']), max(data['x1'], data['x2']), data['y1'])
            else:
                walk(value)

    walk(fields(game_map)['foothold'])
    return platforms


def portal_spots(game_map) -> list[tuple[int, int]]:
    return [(fields(p)['x'], fields(p)['y']) for p in fields(fields(game_map)['portal']).values()]


def near_portal(x: int, y: int, portals: list[tuple[int, int]]) -> bool:
    return any(abs(x - px) < PORTAL_CLEARANCE and abs(y - py) < PORTAL_CLEARANCE for px, py in portals)


def monster_entry(mob_id: int, x: int, floor_y: int, foothold: int):
    return obj(type='m', id=str(mob_id), x=x, y=floor_y - GROUND_OFFSET, fh=foothold,
               rx0=x - PATROL_RADIUS, rx1=x + PATROL_RADIUS, f=0, firstAttack=1, mobTime=RESPAWN_SECONDS)


def spread_entries(map_id: int, game_map) -> list:
    cycle = MOB_CYCLES[map_id]
    portals = portal_spots(game_map)
    reserved = RESERVED_FOOTHOLDS.get(map_id, set())
    entries, placed = [], 0
    for foothold, (left, right, y) in sorted(flat_platforms(game_map).items(), key=lambda item: (item[1][2], item[1][0])):
        if foothold in reserved or right - left < MIN_PLATFORM_WIDTH:
            continue
        for x in range(left + EDGE_MARGIN, right - EDGE_MARGIN + 1, SPACING):
            if near_portal(x, y, portals):
                continue
            entries.append(monster_entry(cycle[placed % len(cycle)], x, y, foothold))
            placed += 1
    return entries


def is_monster(entry) -> bool:
    return fields(entry)['type'] == 'm' and int(fields(entry)['id']) < 2000000


def respace_map(root, map_id: int) -> int:
    game_map = unpack(fields(root['Map1'])[str(map_id)])
    kept = [entry for entry in fields(fields(game_map)['life']).values() if not is_monster(entry)]
    spread = spread_entries(map_id, game_map)
    put(game_map, 'life', obj(**{str(i): entry for i, entry in enumerate(kept + spread)}))
    put(root['Map1'], str(map_id), story.pack(game_map))
    return len(spread)


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already spread')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    for map_id in MOB_CYCLES:
        print(map_id, 'monsters', respace_map(root, map_id))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'])
    if not apply:
        print('validated; use --apply to write')
        return
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
