"""Three more 四战 maps inspired by the Edo Tensei army fighting the Allied Forces, with three new level-170 monsters.

  maps      115110000 秽土军阵, 115120000 金光战场, 115130000 忍联军本阵; portals in the 联军营地 lead to them
  monsters  秽土转生剑士, 秽土转生忍术师, 秽土转生巨兵 (1000067-1000069), each casting class jutsu

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_four_war_zone as zone
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields
import prepare_edo_army_art as edo_art

LIVE = story.LIVE
MARKER = 'edo-army-maps-v1'
SHEETS = edo_art.ART / 'originals'

SWORDSMAN, JUTSU_USER, BRUTE = 1000067, 1000068, 1000069
MONSTERS = (
    (SWORDSMAN, '秽土转生剑士', 'edo-swordsman', 122, 1000046, (*zone.WIND, *zone.WATER)),
    (JUTSU_USER, '秽土转生忍术师', 'edo-jutsu-user', 120, 1000047, (*zone.FIRE, *zone.THUNDER, 3120)),
    (BRUTE, '秽土转生巨兵', 'edo-brute', 140, 1000046, (*zone.THUNDER, zone.FIRE[2])),
)
MAPS = (
    zone.ZoneMap(115110000, '秽土军阵', 'edo-army-ground', 113030000, 'east06', (SWORDSMAN, JUTSU_USER, zone.EDO_NINJA)),
    zone.ZoneMap(115120000, '金光战场', 'golden-chakra-field', 103030000, 'west04', (BRUTE, zone.MASK_SOLDIER, SWORDSMAN)),
    zone.ZoneMap(115130000, '忍联军本阵', 'alliance-base', 110030000, 'west05', (JUTSU_USER, BRUTE, zone.WHITE_ZETSU)),
)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    if any(str(m[0]) in fields(root['Mob']) for m in MONSTERS):
        raise ValueError('Template ids are already used')
    zone.paint_zone_monsters(root['Mob'], MONSTERS, edo_art.ART)
    swfs = zone.zone_monster_swfs(MONSTERS)
    story.add_names(root, 'Mob', {m[0]: dict(name=m[1]) for m in MONSTERS})
    for game_map in MAPS:
        zone.new_zone_map(root, game_map)
        swfs[f'swf/Back/Back_battlefield_{game_map.map_id}.swf'] = zone.zone_background_swf(game_map.stem, game_map.map_id, SHEETS)
    story.add_names(root, 'Map', {m.map_id: dict(mapName=m.name) for m in MAPS})
    zone.add_camp_portals(root, MAPS)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swfs


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs')
    if not apply:
        print('validated; use --apply to write')
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
