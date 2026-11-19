"""The Turtle Island arc (Naruto Shippuden: Kisame and Guy hunt Naruto while he trains with Killer Bee).

  maps      龟岛海岸 (the hub, reached from the 联军营地) and, through it, 龟岛瀑布, 海上战场, 修行洞窟, 渔村海港
  monsters  云隐忍者, 鲛弹之鲨, 海岛巨蟹, 修行武僧 (1000078-1000081, level 175) and a 【精英】 version of each (1000082-1000085)
  bosses    迈特凯 (2100103), 鬼鲛 (2100104), 奇拉比 (2100105), 八尾·牛鬼 (2100106) and 大和 (2100107), standing in several of the maps
  skills    9413 昼虎, 9414 夕象, 9415 八门遁甲 (his attack doubles for 30 seconds), 9416 大鲛弹之术

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import dataclass

import add_elites_and_field_bosses as field_bosses
from add_elites_and_field_bosses import FieldBoss
import add_five_kage_battlefield as battlefield
import add_five_kage_skills as kage_skills
import add_four_war_zone as zone
import build_fire_temple_gameplay as story
import fix_char_boss_facing_and_size as char_fix
from patch_tsuchikage_model import fields, obj, put, unpack
import prepare_turtle_island_art as briefs

LIVE = story.LIVE
MARKER = 'turtle-island-arc-v1'
SHEETS = briefs.ART / 'originals'
MONSTER_LEVEL = 175
MONSTER_STATS = dict(maxHP=28_000_000, atk=230_000, eva=18_000, bsk=600, exp=200_000, **{'def': 65_000})
FIRE, WATER, WIND, THUNDER = zone.FIRE, zone.WATER, zone.WIND, zone.THUNDER

CLOUD_NINJA, SHARK, CRAB, MONK = 1000078, 1000079, 1000080, 1000081
MONSTERS = (
    (CLOUD_NINJA, '云隐忍者', 'cloud-ninja', 122, 1000046, THUNDER),
    (SHARK, '鲛弹之鲨', 'shark-bullet', 110, 1000047, (*WATER, WIND[2])),
    (CRAB, '海岛巨蟹', 'island-crab', 124, 1000046, (*WATER, FIRE[2])),
    (MONK, '修行武僧', 'taijutsu-monk', 118, 1000047, (*WIND, THUNDER[2])),
)
ELITE_OF = {base: 1000082 + position for position, (base, *_) in enumerate(MONSTERS)}
BASE_NAMES = {m[0]: m[1] for m in MONSTERS}

HUB, WATERFALL, SEA, CAVE, VILLAGE = 115220000, 115230000, 115240000, 115250000, 115260000
HUB_PORTAL_IN_CAMP = 'east11'
HUB_MAP = zone.ZoneMap(HUB, '龟岛海岸', 'turtle-coast', 101020000, HUB_PORTAL_IN_CAMP, (CRAB, SHARK))
CHILD_MAPS = (
    zone.ZoneMap(WATERFALL, '龟岛瀑布', 'turtle-waterfall', 111030000, 'tide1', (CLOUD_NINJA, MONK)),
    zone.ZoneMap(SEA, '海上战场', 'sea-battlefield', 114030000, 'tide2', (SHARK, CLOUD_NINJA, CRAB)),
    zone.ZoneMap(CAVE, '修行洞窟', 'training-cave', 109040000, 'tide3', (MONK, CRAB, CLOUD_NINJA)),
    zone.ZoneMap(VILLAGE, '渔村海港', 'fishing-village', 104020000, 'tide4', (CLOUD_NINJA, SHARK)),
)
ALL_MAPS = (HUB_MAP, *CHILD_MAPS)

DAY_TIGER, EVENING_ELEPHANT, EIGHT_GATES, SHARK_BOMB = 9413, 9414, 9415, 9416
SKILLS = (
    kage_skills.KageSkill(DAY_TIGER, 'day-tiger', '昼虎', 'attack', 'body', '凝聚的拳风化作一头猛虎冲向对手，造成大量伤害。'),
    kage_skills.KageSkill(EVENING_ELEPHANT, 'evening-elephant', '夕象', 'attack', 'body', '连续的拳击压缩空气，形成巨象撞向对手。'),
    kage_skills.KageSkill(EIGHT_GATES, 'eight-gates', '八门遁甲', 'shield', 'body', '开启体内的八门，30秒内攻击力提高100%。',
                          buff=('add_atk', 100, 30)),
    kage_skills.KageSkill(SHARK_BOMB, 'shark-bomb', '大鲛弹之术', 'attack', 'body', '以大量查克拉化出巨大的鲛鱼水弹，把对手卷入其中。'),
)

GUY, KISAME, BEE, EIGHT_TAILS, YAMATO = 2100103, 2100104, 2100105, 2100106, 2100107
EIGHT_TAILS_SOURCE = 2100051                      # the existing 八尾·牛鬼 whose art is reused
BOSS_SOURCE = 2100023


@dataclass(frozen=True)
class Arc:
    boss: FieldBoss
    face: int                                      # transform-card model (0: painted sprite sheet or reused art)
    rows: tuple = ()                               # his other skills: (skill, rate)


ARC_BOSSES = (
    Arc(FieldBoss(GUY, '【BOSS】迈特凯', 'guy', 135, 188,
                  dict(maxHP=700_000_000, atk=1_400_000, bsk=3_000, exp=1_500_000, **{'def': 320_000}),
                  WIND, 900, (HUB, SEA, CAVE), 0.25),
        10_000_059, ((EIGHT_GATES, 8), (DAY_TIGER, 16), (EVENING_ELEPHANT, 16))),
    Arc(FieldBoss(KISAME, '【BOSS】鬼鲛·鲛肌', 'kisame', 135, 186,
                  dict(maxHP=600_000_000, atk=1_200_000, bsk=2_500, exp=1_400_000, **{'def': 280_000}),
                  WATER, 900, (SEA, HUB, VILLAGE), 0.70),
        10_000_025, ((SHARK_BOMB, 18),)),
    Arc(FieldBoss(BEE, '【BOSS】奇拉比', 'bee', 135, 187,
                  dict(maxHP=650_000_000, atk=1_300_000, bsk=2_500, exp=1_400_000, **{'def': 300_000}),
                  (*THUNDER, *WATER), 900, (WATERFALL, CAVE), 0.45),
        10_000_010),
    Arc(FieldBoss(EIGHT_TAILS, '【BOSS】八尾·牛鬼', 'eight-tails', 0, 190,
                  dict(maxHP=1_000_000_000, atk=1_600_000, bsk=4_000, exp=2_500_000, **{'def': 400_000}),
                  (), 1200, (CAVE, WATERFALL), 0.85),
        0),
    Arc(FieldBoss(YAMATO, '【BOSS】大和', 'yamato', 150, 183,
                  dict(maxHP=550_000_000, atk=1_000_000, bsk=2_000, exp=1_300_000, **{'def': 250_000}),
                  (*WATER, *WIND), 900, (HUB, VILLAGE), 0.55),
        0),
)
PLAIN_ATTACK_WEIGHT = 5


# --- the bosses ------------------------------------------------------------------------------------

def new_boss_record(root, arc: Arc):
    boss = arc.boss
    if arc.boss.template_id == EIGHT_TAILS:
        record = story.clone(unpack(fields(root['Mob'])[str(EIGHT_TAILS_SOURCE)]))
        info = fields(record)['info']
        for key, value in {**boss.stats, 'level': boss.level, 'boss': 1, 'firstAttack': 0}.items():
            put(info, key, value)
        return record
    kage = battlefield.Kage(boss.template_id, boss.name, boss.level, boss.stats, BOSS_SOURCE, boss.jutsu, arc.face)
    record = story.clone(unpack(fields(root['Mob'])[str(BOSS_SOURCE)]))
    battlefield.set_stats(record, kage)
    put(fields(record)['info'], 'firstAttack', 0)
    put(fields(record)['info'], 'skill',
        obj(**{'0': obj(stance='attack1', skill=8000, skillRate=PLAIN_ATTACK_WEIGHT, level=1, attackAfter=600)}))
    battlefield.add_jutsu(record, kage)
    table = fields(fields(record)['info'])['skill']
    index = max(int(key) for key in fields(table)) + 1
    for skill_id, rate in arc.rows:
        put(table, str(index), obj(stance='attack2', skill=skill_id, skillRate=rate, level=boss.level, attackAfter=800))
        index += 1
    return record


def add_bosses(root, arcs=ARC_BOSSES, sheets=SHEETS) -> dict:
    swfs = {}
    for arc in arcs:
        boss = arc.boss
        if str(boss.template_id) in fields(root['Mob']):
            raise ValueError('Boss template id already used')
        record = new_boss_record(root, arc)
        put(root['Mob'], str(boss.template_id), story.pack(record))
        if arc.face:
            kage = battlefield.Kage(boss.template_id, boss.name, boss.level, boss.stats, BOSS_SOURCE, boss.jutsu, arc.face)
            swfs.update(battlefield.model_art(root, record, kage))                 # also builds the portrait
            put(root['Mob'], str(boss.template_id), story.pack(record))
            char_fix.BOSS_HEIGHT = boss.height
            swfs.update(char_fix.redraw(root, boss.template_id, arc.face))         # mirrored to face left, boss-sized
        elif boss.template_id != EIGHT_TAILS:
            version = zone.ObitoVersion(boss.template_id, boss.name, boss.stats, 0, boss.stem, 0, '', '', (), (), '')
            record = unpack(fields(root['Mob'])[str(boss.template_id)])
            swfs.update(zone.sheet_art(record, version, sheets, boss.height))
            put(root['Mob'], str(boss.template_id), story.pack(record))
    story.add_names(root, 'Mob', {a.boss.template_id: dict(name=a.boss.name) for a in arcs})
    return swfs


# --- assembling -----------------------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    mobs = root['Mob']
    if any(str(m[0]) in fields(mobs) for m in MONSTERS):
        raise ValueError('Template ids are already used')
    swfs = {}
    zone.paint_zone_monsters(mobs, MONSTERS, briefs.ART, MONSTER_LEVEL, MONSTER_STATS)
    swfs.update(zone.zone_monster_swfs(MONSTERS))
    story.add_names(root, 'Mob', {m[0]: dict(name=m[1]) for m in MONSTERS})
    field_bosses.add_elites(root, ELITE_OF, BASE_NAMES)
    swfs.update(zone.add_skills(root, SKILLS, SHEETS))
    swfs.update(add_bosses(root))
    zone.new_zone_map(root, HUB_MAP, parent=zone.CAMP)
    for child in CHILD_MAPS:
        zone.new_zone_map(root, child, parent=HUB)
    for game_map in ALL_MAPS:
        swfs[f'swf/Back/Back_battlefield_{game_map.map_id}.swf'] = zone.zone_background_swf(game_map.stem, game_map.map_id, SHEETS)
    story.add_names(root, 'Map', {m.map_id: dict(mapName=m.name) for m in ALL_MAPS})
    zone.add_camp_portals(root, (HUB_MAP,), zone.CAMP)
    zone.add_camp_portals(root, CHILD_MAPS, HUB)
    field_bosses.seed_elites(root, tuple(m.map_id for m in ALL_MAPS), ELITE_OF)
    field_bosses.place_bosses(root, tuple(a.boss for a in ARC_BOSSES))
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
