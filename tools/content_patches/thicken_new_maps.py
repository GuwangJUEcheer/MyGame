"""The new hunting maps (115080000-115510000: 联军前线 .. 六道仙人之境) hold at least as many monsters as 木叶森林 (40).

Each was made from the monster spots of an older map and came out with 20-35. Every map short of MONSTER_TARGET gets more spots of
its own ordinary monsters (the kinds it already has, in turn) on its level platforms, shared out by their width and spread evenly
along each; the field bosses (template ids from 2,000,000) are not counted. Respawn times are those of the spots they copy.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import add_four_war_zone as zone  # noqa: E402
import build_fire_temple_gameplay as story  # noqa: E402
import fake_flash_server as server  # noqa: E402
from patch_tsuchikage_model import fields, put, unpack  # noqa: E402

LIVE = story.LIVE
MARKER = 'new-maps-thickened-v1'
MAP_IDS = range(115_080_000, 115_520_000, 10_000)
MONSTER_TARGET = 40                        # 木叶森林 holds 40
FIRST_BOSS_ID = 2_000_000
MIN_PLATFORM_WIDTH = 150
ELITES = frozenset(str(template) for template in server.ZONE_ELITE_IDS)


def is_boss_spot(entry) -> bool:
    return int(fields(entry)['id']) >= FIRST_BOSS_ID


def monster_spots(life) -> list:
    return [entry for _, entry in life if fields(entry).get('type') == 'm' and not is_boss_spot(entry)]


def spots_per_platform(platforms, extra: int) -> list[int]:
    """Share `extra` spots out by platform width (the largest remainders get the leftovers)."""
    total = sum(right - left for _, left, right, _ in platforms)
    shares = [extra * (right - left) / total for _, left, right, _ in platforms]
    counts = [int(share) for share in shares]
    by_remainder = sorted(range(len(platforms)), key=lambda index: shares[index] - counts[index], reverse=True)
    for index in by_remainder[:extra - sum(counts)]:
        counts[index] += 1
    return counts


def thicken(game_map) -> int:
    """Add spots until the map holds MONSTER_TARGET; returns how many were added."""
    life = fields(game_map)['life'].dynamic          # a list of (number, entry) pairs
    ordinary = [entry for entry in monster_spots(life) if fields(entry)['id'] not in ELITES]
    extra = MONSTER_TARGET - len(monster_spots(life))
    platforms = [platform for platform in zone.level_platforms(game_map) if platform[2] - platform[1] >= MIN_PLATFORM_WIDTH]
    if extra <= 0 or not ordinary or not platforms:
        return 0
    added = 0
    for (foothold, left, right, y), count in zip(platforms, spots_per_platform(platforms, extra)):
        for position in range(count):
            entry = story.clone(ordinary[added % len(ordinary)])
            x = round(left + (right - left) * (position + 1) / (count + 1))
            for field, value in dict(x=x, y=y, cy=y, fh=foothold).items():
                put(entry, field, value)
            life.append((str(max(int(number) for number, _ in life) + 1), entry))
            added += 1
    return added


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already thickened')
    node = story.amf.Parser(raw).value()
    maps = fields(node)['Map1']
    added = {}
    for map_id in MAP_IDS:
        game_map = unpack(fields(maps)[str(map_id)])
        added[map_id] = thicken(game_map)
        put(maps, str(map_id), story.pack(game_map))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, added


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, added = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], 'added', sum(added.values()), 'spots on', sum(1 for n in added.values() if n), 'maps')
    if not apply:
        print('validated; use --apply to write')
        return
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
