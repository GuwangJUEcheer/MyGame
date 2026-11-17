"""Tune 土之国 and 火之寺: doubled monster HP/ATK, lower entry levels, NPC layout and art.

Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import shutil

import build_fire_temple_art as art
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'earth-and-fire-temple-double-monsters-levels-npc-layout-v1'

EARTH_MAPS = (113010000, 113020000, 113030000, 113040000)
FIRE_TEMPLE_MAPS = (114010000, 114020000, 114030000, 114040000)
EARTH_ENTRY_LEVEL = 85
FIRE_TEMPLE_ENTRY_LEVEL = 60
WORLD_MAP_ENTRIES = {'13': EARTH_ENTRY_LEVEL, '14': FIRE_TEMPLE_ENTRY_LEVEL}

EARTH_MOB_IDS = range(1000049, 1000055)
FIRE_TEMPLE_MOB_IDS = range(1000055, 1000059)
MOB_MULTIPLIER = 2
DOUBLED_STATS = ('maxHP', 'atk')

# NPC id -> (x, foothold, foothold height). Asuma greets arrivals at the
# gate; the rest line up on the flat ridge, clear of the portal and spawn.
APPROACH_MAP = 114010000
NPC_LAYOUT = {
    77: (260, 9, -207),
    79: (690, 11, -151),
    78: (790, 11, -151),
    80: (890, 11, -151),
    81: (990, 11, -151),
}
NPC_ART_STEMS = {78: 'shikamaru', 80: 'yamato', 81: 'kakashi'}
NPC_SPRITE_HEIGHT = 125
GROUND_OFFSET = 3


def double_monster_stats(root) -> None:
    mobs = root['Mob']
    for mob_id in (*EARTH_MOB_IDS, *FIRE_TEMPLE_MOB_IDS):
        mob = unpack(fields(mobs)[str(mob_id)])
        info = fields(mob)['info']
        for stat in DOUBLED_STATS:
            put(info, stat, fields(info)[stat] * MOB_MULTIPLIER)
        put(mobs, str(mob_id), story.pack(mob))


def set_entry_levels(root) -> None:
    for map_ids, level in ((EARTH_MAPS, EARTH_ENTRY_LEVEL), (FIRE_TEMPLE_MAPS, FIRE_TEMPLE_ENTRY_LEVEL)):
        for map_id in map_ids:
            game_map = unpack(fields(root['Map1'])[str(map_id)])
            put(fields(game_map)['info'], 'reqLevel', level)
            put(root['Map1'], str(map_id), story.pack(game_map))
    world = unpack(fields(root['Etc'])['WorldMap'])
    for index, level in WORLD_MAP_ENTRIES.items():
        put(fields(fields(world)['front'])[index], 'reqLevel', level)
    put(root['Etc'], 'WorldMap', story.pack(world))


def set_quest_level_requirements(root) -> None:
    for quest_id, *_ in story.QUESTS:
        quest = unpack(fields(root['Quest'])[str(quest_id)])
        put(fields(fields(quest)['check'])['0'], 'lvmin', FIRE_TEMPLE_ENTRY_LEVEL)
        put(root['Quest'], str(quest_id), story.pack(quest))


def lay_out_npcs(root) -> None:
    game_map = unpack(fields(root['Map1'])[str(APPROACH_MAP)])
    for entry in fields(fields(game_map)['life']).values():
        npc_id = int(fields(entry)['id'])
        x, foothold, floor_y = NPC_LAYOUT[npc_id]
        for key, value in dict(x=x, rx0=x, rx1=x, y=floor_y - GROUND_OFFSET, fh=foothold).items():
            put(entry, key, value)
    put(root['Map1'], str(APPROACH_MAP), story.pack(game_map))


def paint_npcs(root) -> None:
    for npc_id, stem in NPC_ART_STEMS.items():
        art.paint_actor(root['Npc'], str(npc_id).zfill(8), f'Npc_{npc_id:08d}', stem,
                        NPC_SPRITE_HEIGHT, npc=True)


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already tuned')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    for step in (double_monster_stats, set_entry_levels, set_quest_level_requirements, lay_out_npcs, paint_npcs):
        step(root)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result


def install_new_npc_swfs() -> None:
    for npc_id in NPC_ART_STEMS:
        for name in (f'Npc_{npc_id:08d}', f'Npc_{npc_id:08d}_info_portrait'):
            relative = f'swf/Npc/{name}.swf'
            shutil.copyfile(art.CANDIDATE / relative, LIVE / relative)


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
    install_new_npc_swfs()
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
