"""Five more story arcs: 20 maps, 6 new monsters (with elites), 30 bosses and 8 skills with real combat effects.

  arc 1 佩恩入侵木叶   hub 木叶废墟  + 神罗天征陨坑, 木叶防卫线, 妙木山, 雨隐塔楼
  arc 2 宇智波兄弟     hub 南贺神社  + 月读空间, 须佐能乎战场, 乌鸦栖息地
  arc 3 中忍考试与木叶崩溃  hub 中忍考试场 + 死亡森林, 大蛇丸研究所, 火影岩顶
  arc 4 九尾之夜与往事  hub 神无毗桥  + 九尾之夜, 无限月读之梦, 神树大殿
  arc 5 鸣人与佐助     hub 终末谷    + 荒野修行场, 九尾精神世界

Each hub has a portal in the 联军营地; its other maps are reached through it. The bosses (25 built from the game's own
character models, 5 painted) stand in two or three maps each and come back after 15-20 minutes.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_edo_army as edo
import add_elites_and_field_bosses as field_bosses
from add_elites_and_field_bosses import FieldBoss
import add_five_kage_skills as kage_skills
import add_four_war_zone as zone
import add_signature_skills as signature
import add_turtle_island as turtle
from add_turtle_island import Arc
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack
import prepare_story_arcs_art as briefs

LIVE = story.LIVE
MARKER = 'story-arcs-v1'
SHEETS = briefs.ART / 'originals'
FIRE, WATER, WIND, THUNDER = zone.FIRE, zone.WATER, zone.WIND, zone.THUNDER

# --- the monsters ------------------------------------------------------------------------------------------
PUPPET, RHINO, TOAD, ASSASSIN, CROW, PHANTOM = range(1000086, 1000092)
MONSTER_LEVEL = 180
MONSTER_STATS = dict(maxHP=40_000_000, atk=300_000, eva=20_000, bsk=700, exp=250_000, **{'def': 90_000})
NEW_MONSTERS = (
    (PUPPET, '佩恩傀儡', 'pain-puppet', 122, 1000046, (*WIND, THUNDER[2])),
    (RHINO, '口寄巨犀', 'summoned-rhino', 130, 1000047, (*FIRE, WATER[2])),
    (TOAD, '妙木山蛙兵', 'myoboku-toad', 118, 1000046, (*WATER, WIND[2])),
    (ASSASSIN, '音忍刺客', 'sound-assassin', 118, 1000047, (*WIND, *THUNDER)),
    (CROW, '乌鸦分身', 'crow-clone', 112, 1000046, (*FIRE, THUNDER[2])),
    (PHANTOM, '幻影傀儡', 'illusion-phantom', 120, 1000047, (*WATER, FIRE[2])),
)
# each new monster's own skill (an existing one, so it has a combat effect): (skill, rate)
OWN_SKILL = {PUPPET: 9434, RHINO: 9428, TOAD: 9430, ASSASSIN: 9424, CROW: 9421, PHANTOM: 9425}
NEW_ELITE_OF = {base: 1000092 + index for index, (base, *_) in enumerate(NEW_MONSTERS)}
NEW_NAMES = {m[0]: m[1] for m in NEW_MONSTERS}
ALL_ELITE_OF = {**{base: 1000070 + i for i, base in enumerate(range(1000062, 1000070))}, **turtle.ELITE_OF, **NEW_ELITE_OF}

# --- the maps ----------------------------------------------------------------------------------------------------
Z = zone
WZ, RB, EN, MS, TO, SW, JU, BR = Z.WHITE_ZETSU, Z.ROOT_BEAST, Z.EDO_NINJA, Z.MASK_SOLDIER, Z.TRUTH_ORB, edo.SWORDSMAN, edo.JUTSU_USER, edo.BRUTE
CN, SH, CB, MK = turtle.CLOUD_NINJA, turtle.SHARK, turtle.CRAB, turtle.MONK
ARC_BASE = 115270000


def map_id(index: int) -> int:
    return ARC_BASE + 10_000 * index


# (stem, name, layout map, monsters)
HUBS = {   # arc -> (hub map index, hub portal in the camp, children)
    1: (0, 'east12', (1, 2, 3, 4)), 2: (5, 'east13', (6, 7, 8)), 3: (9, 'west10', (10, 11, 12)),
    4: (13, 'west11', (14, 15, 16)), 5: (17, 'east14', (18, 19)),
}
MAP_ROWS = (
    ('konoha-ruins', '木叶废墟', 112040000, (PUPPET, RHINO)),
    ('shinra-crater', '神罗天征陨坑', 101040000, (PUPPET, RHINO, EN)),
    ('defence-line', '木叶防卫线', 107020000, (RHINO, PUPPET, MK)),
    ('myoboku', '妙木山', 111020000, (TOAD, CB, MK)),
    ('rain-tower', '雨隐塔楼', 109020000, (PUPPET, CN, SH)),
    ('uchiha-shrine', '南贺神社', 109030000, (CROW, PHANTOM)),
    ('tsukuyomi-world', '月读空间', 110020000, (PHANTOM, CROW, MS)),
    ('susanoo-field', '须佐能乎战场', 108040000, (PHANTOM, SW, BR)),
    ('crow-ruins', '乌鸦栖息地', 107030000, (CROW, MS, PHANTOM)),
    ('chunin-arena', '中忍考试场', 105030000, (ASSASSIN, CN, MK)),
    ('forest-of-death', '死亡森林', 103020000, (ASSASSIN, RB, CB)),
    ('orochimaru-lair', '大蛇丸研究所', 106020000, (ASSASSIN, WZ, JU)),
    ('hokage-rock', '火影岩顶', 107040000, (ASSASSIN, MK, CN)),
    ('kannabi-bridge', '神无毗桥', 112050000, (CN, BR, SW)),
    ('nine-tails-night', '九尾之夜', 114020000, (PHANTOM, BR, JU)),
    ('moon-eye-dream', '无限月读之梦', 114040000, (WZ, TO, PHANTOM)),
    ('divine-tree', '神树大殿', 113040000, (RB, WZ, TO)),
    ('valley-end', '终末谷', 112030000, (MK, CN, SW)),
    ('wasteland-dojo', '荒野修行场', 102030000, (MK, CB, BR)),
    ('kurama-mindscape', '九尾精神世界', 109040000, (PHANTOM, TO, MS)),
)


def build_maps():
    """(the ZoneMap of every map, its parent map id): hubs hang off the camp, the others off their hub."""
    maps, parent = {}, {}
    for arc, (hub_index, camp_portal, children) in HUBS.items():
        for number, index in enumerate((hub_index, *children)):
            stem, name, layout, monsters = MAP_ROWS[index]
            portal = camp_portal if index == hub_index else f'arc{arc}_{number}'
            maps[index] = zone.ZoneMap(map_id(index), name, stem, layout, portal, monsters)
            parent[index] = zone.CAMP if index == hub_index else map_id(hub_index)
    return maps, parent


# --- the skills ---------------------------------------------------------------------------------------------------
def effect_skill(skill_id, stem, name, text, spec):
    return kage_skills.KageSkill(skill_id, stem, name, 'attack', 'body', text, debuff=spec)


SKILLS = (
    effect_skill(9442, 'chidori', '千鸟', '雷遁查克拉集于一点，直刺对手，对手被电击眩晕2.5秒。', ('stun', None, 2500)),
    effect_skill(9443, 'rasengan', '螺旋丸', '高速旋转的查克拉球撞向对手，对手被震晕2秒。', ('stun', None, 2000)),
    effect_skill(9444, 'tsukuyomi', '月读', '把对手拉进幻术世界，查克拉被封住，12秒内无法使用忍术。', ('lose_mp', 40, 12000)),
    effect_skill(9445, 'susanoo-slash', '须佐能乎斩', '须佐能乎挥出巨大的刀刃，对手的防御降低35%，持续10秒。', ('lose_eq_def', 35, 10000)),
    effect_skill(9446, 'gentle-fist', '八卦六十四掌', '封住对手的经络，攻击速度降低40%，持续10秒。', ('reduce_atk_speed', 40, 10000)),
    effect_skill(9447, 'shadow-bind', '影缚术', '影子缠住对手，对手无法动弹，眩晕3秒。', ('stun', None, 3000)),
    effect_skill(9448, 'insect-swarm', '寄壊虫', '虫群爬满对手，10秒内每秒损失4%的生命。', ('poison', 4, 10000)),
    effect_skill(9449, 'flying-thunder', '飞雷神', '瞬间移动到对手身后，对手的闪避降低，持续8秒。', ('reduce_avd', None, 8000)),
)

# --- the bosses ---------------------------------------------------------------------------------------------------------
# (id, name, model face or 0, painted stem, height, level, HP in millions, attack in thousands, defence in thousands,
#  class jutsu, own skills (skill, rate), maps by index)
B = (
    (2100108, '【BOSS】佩恩·天道', 10_000_016, '', 135, 192, 900, 1800, 400, WIND, ((8014, 16), (8015, 16), (9439, 12)), (0, 1)),
    (2100109, '【BOSS】小南', 10_000_040, '', 135, 188, 700, 1400, 300, WIND, ((9434, 16), (9438, 10)), (2, 4)),
    (2100110, '【BOSS】自来也', 10_000_027, '', 135, 190, 800, 1600, 350, (*FIRE, *WATER), ((9437, 16), (9431, 10)), (3, 2)),
    (2100111, '【BOSS】千代婆婆', 10_000_111, '', 135, 186, 600, 1200, 280, WIND, ((9440, 16), (9423, 10)), (4, 3)),
    (2100112, '【BOSS】赤砂之蝎', 10_000_017, '', 135, 187, 650, 1300, 290, WIND, ((9440, 16), (9426, 10)), (1, 4)),
    (2100113, '【BOSS】宇智波鼬', 10_000_115, '', 135, 195, 1000, 2000, 450, FIRE, ((9444, 18), (9445, 14), (9429, 8)), (5, 6)),
    (2100114, '【BOSS】佩恩·畜生道', 0, 'pain-animal', 150, 190, 750, 1500, 330, WIND, ((9428, 16), (9434, 12)), (0, 2)),
    (2100115, '【BOSS】佩恩·修罗道', 0, 'pain-asura', 150, 190, 750, 1500, 330, WIND, ((9435, 14), (9426, 12)), (1, 2)),
    (2100116, '【BOSS】佩恩·地狱道', 0, 'pain-naraka', 160, 191, 850, 1600, 360, WIND, ((9436, 14), (9425, 12)), (0, 3)),
    (2100117, '【BOSS】药师兜', 0, 'kabuto', 150, 188, 700, 1400, 300, (*WATER, *WIND), ((9448, 14), (9440, 10)), (11, 10)),
    (2100118, '【BOSS】三代火影', 0, 'hiruzen', 150, 187, 650, 1300, 290, FIRE, ((9423, 14), (9437, 10)), (12, 9)),
    (2100119, '【BOSS】佐助·咒印', 10_000_044, '', 135, 192, 900, 1800, 400, THUNDER, ((9442, 18), (9429, 10)), (7, 8)),
    (2100120, '【BOSS】佐助·流浪', 10_000_114, '', 135, 194, 950, 1900, 420, THUNDER, ((9442, 18), (9445, 10)), (5, 7)),
    (2100121, '【BOSS】宇智波止水', 10_000_116, '', 135, 190, 800, 1600, 350, WIND, ((9449, 16), (9444, 10)), (6, 8)),
    (2100122, '【BOSS】终极六道斑', 10_000_070, '', 140, 198, 1400, 2600, 600, (*FIRE, *WIND), ((9439, 14), (9445, 14), (9435, 10)), (7, 6)),
    (2100123, '【BOSS】李洛克', 10_000_060, '', 135, 188, 700, 1400, 300, WIND, ((9432, 16), (9413, 12)), (9, 10)),
    (2100124, '【BOSS】日向宁次', 10_000_117, '', 135, 189, 720, 1450, 310, WIND, ((9446, 18), (9425, 8)), (9, 12)),
    (2100125, '【BOSS】奈良鹿丸', 10_000_057, '', 135, 187, 650, 1300, 290, WIND, ((9447, 18), (9424, 8)), (10, 12)),
    (2100126, '【BOSS】秋道丁次', 10_000_021, '', 135, 186, 700, 1350, 300, FIRE, ((9428, 16), (9426, 10)), (10, 11)),
    (2100127, '【BOSS】油女志乃', 10_000_063, '', 135, 186, 650, 1250, 280, WIND, ((9448, 18), (9440, 8)), (11, 9)),
    (2100128, '【BOSS】波风水门', 10_000_024, '', 135, 196, 1100, 2100, 480, (*THUNDER, *WIND), ((9449, 18), (9443, 12)), (13, 14)),
    (2100129, '【BOSS】野原琳', 10_000_101, '', 135, 186, 600, 1200, 280, WATER, ((9438, 14), (9433, 8)), (13, 16)),
    (2100130, '【BOSS】旗木卡卡西', 10_000_045, '', 135, 190, 800, 1600, 350, THUNDER, ((9442, 16), (9430, 8)), (13, 15)),
    (2100131, '【BOSS】白', 10_000_013, '', 135, 185, 600, 1150, 270, WATER, ((9438, 16), (9430, 10)), (15, 14)),
    (2100132, '【BOSS】辉夜姬', 10_000_080, '', 140, 200, 1600, 2800, 650, (*WIND, *WATER), ((9439, 14), (9444, 14), (9435, 10)), (16, 15)),
    (2100133, '【BOSS】狐忍鸣人', 10_000_064, '', 135, 192, 900, 1800, 400, WIND, ((9443, 18), (9431, 8)), (17, 18)),
    (2100134, '【BOSS】六道鸣人', 10_000_065, '', 135, 196, 1100, 2100, 480, WIND, ((9443, 16), (9435, 12)), (17, 19)),
    (2100135, '【BOSS】宇智波斑', 10_000_029, '', 140, 198, 1300, 2400, 560, (*FIRE, *WIND), ((9445, 16), (9439, 10), (9435, 10)), (19, 18)),
    (2100136, '【BOSS】重粒子鸣人', 10_000_205, '', 135, 199, 1400, 2500, 580, (*FIRE, *WIND), ((9443, 16), (9442, 10), (9436, 8)), (17, 18)),
    (2100137, '【BOSS】终极鸣人', 10_000_022, '', 135, 190, 800, 1600, 350, WIND, ((9443, 18),), (18, 17)),
)
RESPAWN_SECONDS = 900
BOSS_ARCS = tuple(
    Arc(FieldBoss(i, name, stem, height, level, dict(maxHP=hp * 1_000_000, atk=atk * 1000, bsk=2_500, exp=hp * 1_800, **{'def': df * 1000}),
                  jutsu, RESPAWN_SECONDS, (), 0.5),
        face, rows)
    for i, name, face, stem, height, level, hp, atk, df, jutsu, rows, _ in B
)
BOSS_MAPS = {row[0]: row[-1] for row in B}


def place_bosses(root, maps) -> None:
    """Every boss stands on the widest platform of each of his maps, spread out so two never share a spot."""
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


# --- assembling ---------------------------------------------------------------------------------------------------------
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
    swfs.update(zone.add_skills(root, SKILLS, SHEETS))
    for base, skill_id in OWN_SKILL.items():
        signature.attach(root, base, skill_id, signature.MONSTER_RATE)
    field_bosses.add_elites(root, NEW_ELITE_OF, NEW_NAMES)
    swfs.update(turtle.add_bosses(root, BOSS_ARCS, SHEETS))
    maps, parent = build_maps()
    for index, game_map in maps.items():
        zone.new_zone_map(root, game_map, parent=parent[index])
        swfs[f'swf/Back/Back_battlefield_{game_map.map_id}.swf'] = zone.zone_background_swf(game_map.stem, game_map.map_id, SHEETS)
    story.add_names(root, 'Map', {m.map_id: dict(mapName=m.name) for m in maps.values()})
    hubs = [maps[hub_index] for hub_index, _, _ in HUBS.values()]
    zone.add_camp_portals(root, hubs, zone.CAMP)
    for hub_index, _, children in HUBS.values():
        zone.add_camp_portals(root, [maps[c] for c in children], map_id(hub_index))
    field_bosses.seed_elites(root, tuple(m.map_id for m in maps.values()), ALL_ELITE_OF)
    place_bosses(root, maps)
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
