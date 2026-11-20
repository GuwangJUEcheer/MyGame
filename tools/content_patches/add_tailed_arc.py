"""The Tailed Beasts arc (the Akatsuki hunt the nine beasts): 5 maps, 2 new monsters with elites and 10 bosses.

  maps      外道魔像洞窟 (the hub, reached from the 联军营地) and, through it, 砂隐村, 雷之国山顶, 熔岩地带, 六道仙人之境
  monsters  尾兽查克拉分身, 晓之傀儡 (1000098-1000099, level 185) and an elite of each (1000100-1000101)
  bosses    外道魔像, 迪达拉, the beasts 二尾猫又 三尾矶抚 四尾孙悟空 五尾穆 六尾犀犬 七尾重明 九尾九喇嘛 and 六道仙人 (2100138-2100147);
            each also drops one of the new ninjutsu books (see add_player_jutsu.py)

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_edo_army as edo
import add_elites_and_field_bosses as field_bosses
from add_elites_and_field_bosses import FieldBoss
import add_four_war_zone as zone
import add_signature_skills as signature
import add_story_arcs as arcs
import add_turtle_island as turtle
from add_turtle_island import Arc
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack
import prepare_tailed_arc_art as briefs

LIVE = story.LIVE
MARKER = 'tailed-beasts-arc-v1'
SHEETS = briefs.ART / 'originals'
FIRE, WATER, WIND, THUNDER = zone.FIRE, zone.WATER, zone.WIND, zone.THUNDER

CLONE, PUPPET = 1000098, 1000099
MONSTER_LEVEL = 185
MONSTER_STATS = dict(maxHP=48_000_000, atk=340_000, eva=22_000, bsk=800, exp=300_000, **{'def': 105_000})
NEW_MONSTERS = (
    (CLONE, '尾兽查克拉分身', 'chakra-beast-clone', 118, 1000046, (*FIRE, WIND[2])),
    (PUPPET, '晓之傀儡', 'akatsuki-puppet', 120, 1000047, (*WIND, THUNDER[2])),
)
OWN_SKILL = {CLONE: 9421, PUPPET: 9426}                     # existing skills: a bleed and an attack-down
NEW_ELITE_OF = {CLONE: 1000100, PUPPET: 1000101}
NEW_NAMES = {CLONE: '尾兽查克拉分身', PUPPET: '晓之傀儡'}
ALL_ELITE_OF = {**arcs.ALL_ELITE_OF, **NEW_ELITE_OF}

FIRST_MAP = 115470000
HUB_PORTAL_IN_CAMP = 'west12'
BR, CB, SW, CN, MK, TO, PH = edo.BRUTE, turtle.CRAB, edo.SWORDSMAN, turtle.CLOUD_NINJA, turtle.MONK, zone.TRUTH_ORB, arcs.PHANTOM
MAP_ROWS = (   # (stem, name, layout map, monsters)
    ('gedo-cave', '外道魔像洞窟', 112040000, (CLONE, PUPPET)),
    ('sunagakure', '砂隐村', 113030000, (PUPPET, BR, SW)),
    ('thunder-peak', '雷之国山顶', 107030000, (CN, CLONE, PUPPET)),
    ('lava-field', '熔岩地带', 108040000, (CLONE, BR, CB)),
    ('sage-realm', '六道仙人之境', 111030000, (CLONE, TO, PH)),
)


def map_id(index: int) -> int:
    return FIRST_MAP + 10_000 * index


def build_maps():
    maps = {0: zone.ZoneMap(map_id(0), MAP_ROWS[0][1], MAP_ROWS[0][0], MAP_ROWS[0][2], HUB_PORTAL_IN_CAMP, MAP_ROWS[0][3])}
    for number, index in enumerate(range(1, 5), 1):
        stem, name, layout, monsters = MAP_ROWS[index]
        maps[index] = zone.ZoneMap(map_id(index), name, stem, layout, f'tail_{number}', monsters)
    return maps


# (id, name, model face or 0, painted stem, height, level, HP in millions, attack in thousands, defence in thousands,
#  class jutsu, own skills (skill, rate), maps by index)
B = (
    (2100138, '【BOSS】外道魔像', 0, 'gedo-statue', 210, 200, 1400, 2400, 560, WATER, ((9425, 16), (9438, 12)), (0, 4)),
    (2100139, '【BOSS】迪达拉', 0, 'deidara', 150, 196, 1000, 2000, 450, FIRE, ((9423, 16), (9435, 12), (9428, 8)), (1, 2, 0)),
    (2100140, '【BOSS】三尾矶抚', 0, 'three-tails', 190, 197, 1200, 2100, 500, WATER, ((9430, 16), (9438, 12)), (4, 3)),
    (2100141, '【BOSS】四尾孙悟空', 0, 'four-tails', 200, 198, 1300, 2300, 520, FIRE, ((9423, 16), (9427, 14)), (3, 1)),
    (2100142, '【BOSS】五尾穆', 0, 'five-tails', 190, 197, 1200, 2100, 500, WATER, ((9426, 16), (9427, 12)), (3, 0)),
    (2100143, '【BOSS】六尾犀犬', 0, 'six-tails', 190, 197, 1200, 2100, 500, WATER, ((9423, 16), (9440, 10)), (3, 2)),
    (2100144, '【BOSS】七尾重明', 0, 'seven-tails', 190, 198, 1250, 2200, 510, WIND, ((9448, 16), (9432, 10)), (2, 4)),
    (2100145, '【BOSS】九尾九喇嘛', 0, 'nine-tails', 220, 205, 2000, 3200, 700, FIRE, ((9435, 16), (9439, 12), (9444, 8)), (0, 4)),
    (2100146, '【BOSS】六道仙人', 0, 'sage-of-six-paths', 150, 210, 2400, 3500, 800, (*WIND, *FIRE), ((9445, 14), (9439, 14), (9444, 10)), (4, 0)),
    (2100147, '【BOSS】二尾猫又', 10_000_030, '', 160, 195, 900, 1900, 420, FIRE, ((9427, 18), (9421, 12)), (1, 2)),
)
RESPAWN_SECONDS = 900
BOSS_ARCS = tuple(
    Arc(FieldBoss(i, name, stem, height, level, dict(maxHP=hp * 1_000_000, atk=atk * 1000, bsk=2_800, exp=hp * 1_800, **{'def': df * 1000}),
                  jutsu, RESPAWN_SECONDS, (), 0.5),
        face, rows)
    for i, name, face, stem, height, level, hp, atk, df, jutsu, rows, _ in B
)
BOSS_MAPS = {row[0]: row[-1] for row in B}


def place_bosses(root) -> None:
    standing: dict[int, list[int]] = {}
    for boss_id, indexes in BOSS_MAPS.items():
        for index in indexes:
            standing.setdefault(index, []).append(boss_id)
    game_maps = root['Map1']
    for index, bosses in standing.items():
        game_map = unpack(fields(game_maps)[str(map_id(index))])
        foothold, left, right, y = zone.widest_platform(game_map)
        life = fields(game_map)['life']
        template = next(e for e in fields(life).values() if fields(e).get('type') == 'm')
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
    mobs = root['Mob']
    if any(str(m[0]) in fields(mobs) for m in NEW_MONSTERS):
        raise ValueError('Template ids are already used')
    swfs = {}
    zone.paint_zone_monsters(mobs, NEW_MONSTERS, briefs.ART, MONSTER_LEVEL, MONSTER_STATS)
    swfs.update(zone.zone_monster_swfs(NEW_MONSTERS))
    story.add_names(root, 'Mob', {m[0]: dict(name=m[1]) for m in NEW_MONSTERS})
    for base, skill_id in OWN_SKILL.items():
        signature.attach(root, base, skill_id, signature.MONSTER_RATE)
    field_bosses.add_elites(root, NEW_ELITE_OF, NEW_NAMES)
    swfs.update(turtle.add_bosses(root, BOSS_ARCS, SHEETS))
    maps = build_maps()
    for index, game_map in maps.items():
        zone.new_zone_map(root, game_map, parent=zone.CAMP if index == 0 else map_id(0))
        swfs[f'swf/Back/Back_battlefield_{game_map.map_id}.swf'] = zone.zone_background_swf(game_map.stem, game_map.map_id, SHEETS)
    story.add_names(root, 'Map', {m.map_id: dict(mapName=m.name) for m in maps.values()})
    zone.add_camp_portals(root, (maps[0],), zone.CAMP)
    zone.add_camp_portals(root, [maps[i] for i in range(1, 5)], map_id(0))
    field_bosses.seed_elites(root, tuple(m.map_id for m in maps.values()), ALL_ELITE_OF)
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
