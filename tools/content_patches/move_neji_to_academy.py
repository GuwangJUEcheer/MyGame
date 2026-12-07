"""【BOSS】日向宁次 (2100124) stands in the 忍者学校试炼场 (100010000) instead of the 中忍考试场 and the 火影岩顶.

He is taken out of the two story-arc maps he was placed in and put on the widest platform of the academy, with the same respawn time.
Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_four_war_zone as zone
import add_story_arcs as arcs
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'neji-in-the-academy-v1'
NEJI = 2_100_124
ACADEMY = 100_010_000
ARC_MAPS = tuple(arcs.map_id(index) for index in arcs.BOSS_MAPS[NEJI])


def spawns_neji(entry) -> bool:
    return fields(entry).get('type') == 'm' and fields(entry).get('id') == str(NEJI)


def take_out_of_arc_maps(game_maps):
    """Remove him from his arc maps and return his spawn entry, to be set down in the academy."""
    removed = None
    for map_id in ARC_MAPS:
        game_map = unpack(fields(game_maps)[str(map_id)])
        life_node = fields(game_map)['life']
        life = fields(life_node)
        kept = [life[key] for key in sorted(life, key=int) if not spawns_neji(life[key])]
        if len(kept) == len(life):
            raise ValueError(f'He does not stand in {map_id}')
        removed = removed or next(life[key] for key in life if spawns_neji(life[key]))
        life_node.dynamic = [(str(index), entry) for index, entry in enumerate(kept)]
        put(game_maps, str(map_id), story.pack(game_map))
    return removed


def stand_in_academy(game_maps, spawn_entry) -> None:
    game_map = unpack(fields(game_maps)[str(ACADEMY)])
    foothold, left, right, y = zone.widest_platform(game_map)
    life = fields(game_map)['life']
    entry = story.clone(spawn_entry)
    for field, value in dict(id=str(NEJI), x=(left + right) // 2, y=y, cy=y, fh=foothold, mobTime=arcs.RESPAWN_SECONDS,
                             rx0=-zone.WORLD_PATROL, rx1=zone.WORLD_PATROL).items():
        put(entry, field, value)
    put(life, str(max((int(key) for key in fields(life)), default=-1) + 1), entry)
    put(game_maps, str(ACADEMY), story.pack(game_map))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    game_maps = fields(node)['Map1']
    stand_in_academy(game_maps, take_out_of_arc_maps(game_maps))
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
