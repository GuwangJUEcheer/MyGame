"""The wandering ninja NPCs (tools/world_npc.py): 5 weak monsters that copy a 叛忍's picture and numbers (more life, less attack), and three of them in each open-world map (101-114).

Each map gets the kind whose level is nearest to the level of the map's own monsters. They never attack first, and a killed one drops 拉面 and
medicine and costs its killer crime (the server does that, world_npc.PRIZES). The walking, swinging and talking are the server's.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import add_four_war_zone as zone
import build_fire_temple_gameplay as story
import world_npc
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'world-npcs-v1'
FIRST_MAP_PREFIX, LAST_MAP_PREFIX = 101, 114       # the open-world maps: map ids 101xxxxxx to 114xxxxxx
NPCS_PER_MAP = 3
RESPAWN_SECONDS = 120
LIFE_FACTOR, ATTACK_FACTOR = 2, 0.5                 # next to the 叛忍 it copies: twice the life, half the attack (they are not out to fight)
PATROL = 300                                        # pixels either side of where it stands


def add_templates(root) -> None:
    mobs = root['Mob']
    for kind in world_npc.KINDS:
        if str(kind.template_id) in fields(mobs):
            raise ValueError('NPC template id already used')
        record = story.clone(unpack(fields(mobs)[str(kind.source_mob)]))
        info = fields(record)['info']
        for key, value in dict(maxHP=round(int(fields(info)['maxHP']) * LIFE_FACTOR), atk=round(int(fields(info)['atk']) * ATTACK_FACTOR),
                               boss=0, firstAttack=0).items():
            put(info, key, value)
        put(mobs, str(kind.template_id), story.pack(record))
    story.add_names(root, 'Mob', {kind.template_id: dict(name=kind.name) for kind in world_npc.KINDS})


def monster_entries(game_map):
    return [entry for entry in fields(fields(game_map)['life']).values() if fields(entry).get('type') == 'm']


def map_level(root, game_map) -> float:
    mobs = fields(root['Mob'])
    levels = []
    for entry in monster_entries(game_map):
        record = mobs.get(str(fields(entry).get('id')))
        if record is not None:
            info = fields(unpack(record))['info']
            if not fields(info).get('boss'):
                levels.append(int(fields(info)['level']))
    return sum(levels) / len(levels) if levels else 0


def open_world_map_ids(root) -> list[int]:
    return sorted(int(key) for key in fields(root['Map1']) if FIRST_MAP_PREFIX <= int(key) // 1_000_000 <= LAST_MAP_PREFIX)


def place_npcs(root) -> int:
    game_maps = root['Map1']
    rng = random.Random(20261201)
    placed = 0
    for map_id in open_world_map_ids(root):
        game_map = unpack(fields(game_maps)[str(map_id)])
        level = map_level(root, game_map)
        entries = monster_entries(game_map)
        if not entries:
            continue
        kind = world_npc.kind_for_level(level)
        foothold, left, right, y = zone.widest_platform(game_map)
        life = fields(game_map)['life']
        for position in range(1, NPCS_PER_MAP + 1):
            entry = story.clone(entries[0])
            x = round(left + (right - left) * position / (NPCS_PER_MAP + 1) + rng.uniform(-40, 40))
            for field, value in dict(id=str(kind.template_id), x=x, y=y, cy=y, fh=foothold, mobTime=RESPAWN_SECONDS, rx0=-PATROL, rx1=PATROL).items():
                put(entry, field, value)
            put(life, str(max(int(key) for key in fields(life)) + 1), entry)
            placed += 1
        put(game_maps, str(map_id), story.pack(game_map))
    return placed


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    add_templates(root)
    placed = place_npcs(root)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, placed


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, placed = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], placed, 'NPCs placed')
    if not apply:
        print('validated; use --apply to write')
        return
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
