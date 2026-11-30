"""The 木叶崩溃 arc (the Sound and Sand invasion of the Hidden Leaf Village): 5 maps and 8 bosses.

  maps    木叶村正门 (the hub, reached from the 联军营地) and, through it, 崩塌的商店街, 火影大楼, 四紫炎阵, 守鹤暴走之地
          (backgrounds painted with Seedream from the earlier arcs' backgrounds: generate_konoha_crush_backgrounds.py)
  bosses  大蛇丸, 三代火影, 我爱罗, 守鹤 and the four of the 音忍 (多由也, 鬼童丸, 次郎坊, 左近右近): 2100180-2100187, each a COPY of an existing boss's
          record (so it has that boss's model and moves, no new art) with its own level, numbers and new jutsu
  monsters  only existing ones (音忍刺客, 秽土转生忍者, 云隐忍者) with their elites

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_elites_and_field_bosses as field_bosses
import add_four_war_zone as zone
import add_story_arcs as arcs
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'konoha-crush-arc-v1'
ROOT = LIVE.parents[1]
SHEETS = ROOT / 'output/imagegen/konoha-crush/originals'
FIRST_MAP = 115520000
HUB_PORTAL_IN_CAMP = 'west13'
SOUND_ASSASSIN, EDO_NINJA, CLOUD_NINJA = 1_000_089, 1_000_064, 1_000_078
MAP_ROWS = (   # (stem, name, layout map, monsters)
    ('konoha-main-gate', '木叶村正门', 102030000, (SOUND_ASSASSIN, EDO_NINJA)),
    ('collapsed-street', '崩塌的商店街', 112050000, (SOUND_ASSASSIN, CLOUD_NINJA)),
    ('hokage-building', '火影大楼', 113040000, (EDO_NINJA, SOUND_ASSASSIN)),
    ('four-purple-flame', '四紫炎阵', 109040000, (SOUND_ASSASSIN, EDO_NINJA, CLOUD_NINJA)),
    ('shukaku-rampage', '守鹤暴走之地', 112030000, (EDO_NINJA, CLOUD_NINJA, SOUND_ASSASSIN)),
)
# (new id, name, copied from, level, life in millions, attack in thousands, defence in thousands, new jutsu (skill, rate), maps by index)
# jutsu: 9504 龙火之术, 9511 风之镰, 9512 大突破, 9515 雷兽追牙, 9516 蛇雷, 9523 土流壁, 9524 土龙弹, 9526 岩雨, 9528 土陵返
BOSSES = (
    (2_100_180, '【木叶崩溃】大蛇丸', 2_100_150, 192, 1100, 2100, 480, ((9523, 14), (9524, 12)), (2,)),
    (2_100_181, '【木叶崩溃】三代火影', 2_100_118, 190, 1000, 1900, 430, ((9504, 14), (9523, 10), (9524, 10)), (2,)),
    (2_100_182, '【木叶崩溃】我爱罗', 2_100_081, 188, 900, 1800, 400, (), (4, 1)),
    (2_100_183, '【木叶崩溃】守鹤', 2_100_082, 196, 1500, 2500, 600, ((9512, 14),), (4,)),
    (2_100_184, '【木叶崩溃】多由也', 2_100_016, 180, 600, 1200, 280, ((9511, 14), (9516, 10)), (3, 1)),
    (2_100_185, '【木叶崩溃】鬼童丸', 2_100_017, 180, 650, 1250, 290, ((9528, 14),), (3, 1)),
    (2_100_186, '【木叶崩溃】次郎坊', 2_100_018, 180, 700, 1300, 300, ((9526, 14), (9523, 10)), (3, 0)),
    (2_100_187, '【木叶崩溃】左近右近', 2_100_019, 180, 650, 1250, 290, ((9516, 14), (9515, 10)), (3, 0)),
)
RESPAWN_SECONDS = 900
REQUIRED_LEVEL = 100          # like every other arc's maps (zone.new_zone_map starts them at 150)
SKILL_RATE_STANCE = 'attack2'


def map_id(index: int) -> int:
    return FIRST_MAP + 10_000 * index


def build_maps() -> dict:
    maps = {0: zone.ZoneMap(map_id(0), MAP_ROWS[0][1], MAP_ROWS[0][0], MAP_ROWS[0][2], HUB_PORTAL_IN_CAMP, MAP_ROWS[0][3])}
    for index in range(1, len(MAP_ROWS)):
        stem, name, layout, monsters = MAP_ROWS[index]
        maps[index] = zone.ZoneMap(map_id(index), name, stem, layout, f'crush_{index}', monsters)
    return maps


def require_level(root, game_map_id: int) -> None:
    game_maps = root['Map1']
    game_map = unpack(fields(game_maps)[str(game_map_id)])
    put(fields(game_map)['info'], 'reqLevel', REQUIRED_LEVEL)
    put(game_maps, str(game_map_id), story.pack(game_map))


def add_bosses(root) -> None:
    mobs = root['Mob']
    for template_id, name, source, level, life, attack, defence, jutsu, _ in BOSSES:
        if str(template_id) in fields(mobs):
            raise ValueError('Boss template id already used')
        record = story.clone(unpack(fields(mobs)[str(source)]))
        info = fields(record)['info']
        for key, value in dict(maxHP=life * 1_000_000, atk=attack * 1000, bsk=2_800, exp=life * 1_800, level=level, boss=1, firstAttack=1,
                               **{'def': defence * 1000}).items():
            put(info, key, value)
        table = fields(info)['skill']
        for row in fields(table).values():
            put(row, 'level', level)
        for skill_id, rate in jutsu:
            put(table, str(max(int(key) for key in fields(table)) + 1),
                obj(stance=SKILL_RATE_STANCE, skill=skill_id, skillRate=rate, level=level, attackAfter=800))
        put(mobs, str(template_id), story.pack(record))
    story.add_names(root, 'Mob', {boss[0]: dict(name=boss[1]) for boss in BOSSES})


def place_bosses(root) -> None:
    """Every boss stands on the widest platform of each of his maps, spread out so two never share a spot."""
    standing: dict[int, list[int]] = {}
    for boss in BOSSES:
        for index in boss[-1]:
            standing.setdefault(index, []).append(boss[0])
    game_maps = root['Map1']
    for index, bosses in standing.items():
        game_map = unpack(fields(game_maps)[str(map_id(index))])
        foothold, left, right, y = zone.widest_platform(game_map)
        life = fields(game_map)['life']
        template = next(entry for entry in fields(life).values() if fields(entry).get('type') == 'm')
        for position, boss_id in enumerate(sorted(bosses), 1):
            entry = story.clone(template)
            x = round(left + (right - left) * position / (len(bosses) + 1))
            for field, value in dict(id=str(boss_id), x=x, y=y, cy=y, fh=foothold, mobTime=RESPAWN_SECONDS,
                                     rx0=-zone.WORLD_PATROL, rx1=zone.WORLD_PATROL).items():
                put(entry, field, value)
            put(life, str(max(int(key) for key in fields(life)) + 1), entry)
        put(game_maps, str(map_id(index)), story.pack(game_map))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    add_bosses(root)
    maps = build_maps()
    swfs = {}
    for index, game_map in maps.items():
        zone.new_zone_map(root, game_map, parent=zone.CAMP if index == 0 else map_id(0))
        require_level(root, game_map.map_id)
        swfs[f'swf/Back/Back_battlefield_{game_map.map_id}.swf'] = zone.zone_background_swf(game_map.stem, game_map.map_id, SHEETS)
    story.add_names(root, 'Map', {m.map_id: dict(mapName=m.name) for m in maps.values()})
    zone.add_camp_portals(root, (maps[0],), zone.CAMP)
    zone.add_camp_portals(root, [maps[i] for i in range(1, len(MAP_ROWS))], map_id(0))
    field_bosses.seed_elites(root, tuple(m.map_id for m in maps.values()), arcs.ALL_ELITE_OF)
    place_bosses(root)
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

