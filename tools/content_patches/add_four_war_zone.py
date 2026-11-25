"""More of the 四战: three maps full of level-170 monsters, and 宇智波带土 as three world bosses.

  maps      115080000 联军前线, 115090000 神树之根, 115100000 神威空间, each with the layout of an existing field map,
            a new painted background and 170-level monsters; three more portals in the 联军营地 lead to them
  monsters  白绝, 神树根兽, 秽土转生忍者, 漩涡面具兵, 求道玉 (1000062-1000066): level 170, every one casts class jutsu
  bosses    【四战】橙面具带土 (阿飞), 【四战】白面具带土 and 【四战】六道带土 (2100090-2100092): each a world boss standing in
            one of the three maps, with its own listing picture (Effect_Wang_20-22); the first two are built from the
            transform-card models, the Six Paths one is painted by the image model
  skills    9411 神威 (he is untouchable for 3 seconds) and 9412 求道玉, besides 雷霆豪火球, 神罗天罡, 万象天引,
            地爆天星 and the 火遁 class jutsu

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import dataclass

from PIL import Image

import add_five_kage_battlefield as battlefield
import add_five_kage_skills as kage_skills
import add_hidden_mist_village as mist
import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack
import prepare_four_war_zone_art as zone_art

LIVE = story.LIVE
MARKER = 'four-war-zone-and-obito-v2'
ZONE_ART = zone_art.ART
SHEETS = ZONE_ART / 'originals'
CAMP = battlefield.CAMP
ZONE_LEVEL, ZONE_REQUIRED_LEVEL = 170, 150
ZONE_STATS = dict(maxHP=20_000_000, atk=180_000, eva=15_000, bsk=500, exp=150_000, **{'def': 50_000})


@dataclass(frozen=True)
class ZoneMap:
    map_id: int
    name: str
    stem: str
    template_map: int         # the existing field map whose layout and monster spots are used
    camp_portal: str          # the name of the camp portal that leads here
    monsters: tuple[int, ...] # the zone monsters that stand in it, in turn


WHITE_ZETSU, ROOT_BEAST, EDO_NINJA, MASK_SOLDIER, TRUTH_ORB = 1000062, 1000063, 1000064, 1000065, 1000066
FRONT_LINE, TREE_ROOTS, KAMUI_SPACE = 115080000, 115090000, 115100000
ZONE_MAPS = (
    ZoneMap(FRONT_LINE, '联军前线', 'front-line', 105040000, 'east04', (WHITE_ZETSU, EDO_NINJA, MASK_SOLDIER)),
    ZoneMap(TREE_ROOTS, '神树之根', 'tree-roots', 111040000, 'east05', (ROOT_BEAST, WHITE_ZETSU, TRUTH_ORB)),
    ZoneMap(KAMUI_SPACE, '神威空间', 'kamui-space', 112040000, 'west03', (MASK_SOLDIER, TRUTH_ORB, EDO_NINJA)),
)

# monster id -> (name, sprite sheet stem, sprite height, source record, class jutsu)
FIRE, WATER, WIND, THUNDER = (1001001, 1001002, 1001003), (2001001, 2001002, 2001003), (4001001, 4001002, 4001003), (3001001, 3001002, 3001003)
MONSTERS = (
    (WHITE_ZETSU, '白绝', 'white-zetsu', 118, 1000046, (*WIND, 3120)),
    (ROOT_BEAST, '神树根兽', 'tree-root-beast', 126, 1000047, (*WATER, 3120)),
    (EDO_NINJA, '秽土转生忍者', 'edo-tensei-ninja', 118, 1000046, (*FIRE, *THUNDER)),
    (MASK_SOLDIER, '漩涡面具兵', 'spiral-mask-soldier', 116, 1000046, (*WIND, *THUNDER)),
    (TRUTH_ORB, '求道玉', 'truth-seeking-orb', 96, 1000047, (*THUNDER, FIRE[2])),
)

KAMUI, TRUTH_SEEKING_ORBS = 9411, 9412
SKILLS = (
    kage_skills.KageSkill(KAMUI, 'kamui', '神威', 'shield', 'body', '以神威将身体置于另一个空间，3秒内谁也碰不到他。',
                          buff=('damage_reduce', 100, 3)),
    kage_skills.KageSkill(TRUTH_SEEKING_ORBS, 'truth-seeking-orbs', '求道玉', 'attack', 'body',
                          '数枚求道玉飞来，炸开成一片湮灭万物的黑色冲击波。'),
)


@dataclass(frozen=True)
class ObitoVersion:
    template_id: int
    name: str
    stats: dict
    face: int                 # transform-card model to build the art from (0: the sprite sheet `stem` painted by the image model)
    stem: str
    map_id: int               # where he stands
    index: str                # his world-boss listing entry and its picture Effect_Wang_<index>
    time: str
    jutsu: tuple[int, ...]
    rows: tuple               # his other skills: (skill, stance, rate)
    desc: str


OBITO_SOURCE = 2100023                              # the 水影's record is the layout of animations the model art fills in
OBITO_VERSIONS = (
    ObitoVersion(2100090, '【四战】橙面具带土', dict(level=172, maxHP=320_000_000, atk=800_000, **{'def': 180_000}), 10_000_018, '',
                 FRONT_LINE, '20', '19-30-00', FIRE, ((9411, 'attack2', 12), (9029, 'attack2', 16)),
                 '戴着橙色漩涡面具的神秘人，自称“宇智波斑”的阿飞。神威让他的身体虚化，火遁与手里剑从不落空。'),
    ObitoVersion(2100091, '【四战】白面具带土', dict(level=175, maxHP=400_000_000, atk=900_000, **{'def': 200_000}), 10_000_204, '',
                 TREE_ROOTS, '21', '20-30-00', FIRE, ((9411, 'attack2', 12), (9412, 'attack2', 18), (9029, 'attack2', 12), (4010, 'attack2', 10)),
                 '战争中戴上白色面具的带土，写轮眼与轮回眼同在。求道玉能湮灭一切，地爆天星将对手拖向他。'),
    ObitoVersion(2100092, '【四战】六道带土', dict(level=185, maxHP=600_000_000, atk=1_200_000, **{'def': 280_000}), 0, 'six-paths-obito',
                 KAMUI_SPACE, '22', '21-30-00', FIRE,
                 ((9411, 'attack2', 10), (9412, 'attack2', 18), (8014, 'attack2', 12), (8015, 'attack2', 12), (4010, 'attack2', 10),
                  (8201, 'attack2', 8)),
                 '成为十尾人柱力的六道带土。神罗天罡、万象天引、求道玉，没有什么能近他的身。'),
)
LISTING_DROP_TEXT = '一定几率获得170级以上高级装备、宇智波带土卡与变身卡、点券卡、各类礼包、精魄、灵珠、打造石，以及10个元宝袋（共10万元宝）'
LISTING_TAG = '暗'
PORTRAIT_SIZE = (174, 116)
WORLD_PATROL = 500
SOURCE_BOSS_ENTRY = '13'
SHEET_CLIPS = {'stand': (0, 1, 2, 3), 'move': (4, 5, 6, 7), 'jump': (0,), 'attack1': (8, 9, 10, 11), 'attack2': (8, 9, 10, 11),
               'hit1': (12,), 'die1': (13, 14, 15)}
SHEET_BODY_HEIGHT = 210


# --- the monsters -------------------------------------------------------------------------------

def paint_zone_monsters(mobs, monsters=MONSTERS, art_folder=ZONE_ART, level=ZONE_LEVEL, stats=ZONE_STATS) -> None:
    art.ART = art_folder
    art.CANDIDATE = art_folder / 'candidate'
    for template_id, name, stem, height, source_id, jutsu in monsters:
        record = story.clone(unpack(fields(mobs)[str(source_id)]))
        info = fields(record)['info']
        for key, value in stats.items():
            put(info, key, value)
        put(info, 'level', level)
        mist.add_jutsu(info, jutsu, level)
        put(mobs, str(template_id), story.pack(record))
        art.prepare_mob(mobs, template_id, source_id, name, stem, '', height)


def zone_monster_swfs(monsters=MONSTERS) -> dict:
    swfs = {}
    for template_id, *_ in monsters:
        for suffix in ('', '_info_portrait'):
            swfs[f'swf/Mob/Mob_{template_id}{suffix}.swf'] = (art.CANDIDATE / f'swf/Mob/Mob_{template_id}{suffix}.swf').read_bytes()
    return swfs


# --- the maps and the way in ------------------------------------------------------------------------

def repopulate(root, game_map, templates: tuple[int, ...]) -> None:
    """The map's monster spots now hold the zone monsters in turn (its bosses are dropped)."""
    mobs = root['Mob']
    life = fields(game_map)['life']
    kept, turn = [], 0
    for entry in fields(life).values():
        if fields(entry).get('type') == 'm':
            record = unpack(fields(mobs)[str(fields(entry)['id'])])
            if fields(fields(record)['info']).get('boss'):
                continue
            put(entry, 'id', str(templates[turn % len(templates)]))
            turn += 1
        kept.append(entry)
    life.dynamic[:] = [(str(index), entry) for index, entry in enumerate(kept)]


def zone_background_swf(stem: str, map_id: int, sheets=SHEETS) -> bytes:
    image = Image.open(sheets / f'{stem}.png').convert('RGBA').resize((2048, 1366), Image.Resampling.LANCZOS)
    return art.single_swf(image, f'Back_battlefield_{map_id}', opaque=True)


def new_zone_map(root, zone: ZoneMap, parent: int = CAMP) -> None:
    maps = root['Map1']
    if str(zone.map_id) in fields(maps):
        raise ValueError('Map id already used')
    game_map = story.clone(unpack(fields(maps)[str(zone.template_map)]))
    put(fields(game_map)['info'], 'reqLevel', ZONE_REQUIRED_LEVEL)
    battlefield.set_background(root, game_map, zone.stem, zone.map_id)
    portal = fields(fields(game_map)['portal'])['0']
    put(portal, 'tm', parent)
    put(portal, 'tn', zone.camp_portal)
    repopulate(root, game_map, zone.monsters)
    put(maps, str(zone.map_id), story.pack(game_map))


def add_camp_portals(root, zones=ZONE_MAPS, parent: int = CAMP) -> None:
    """One more portal in the parent map (the 联军营地 unless another is given) for each zone map."""
    maps = root['Map1']
    camp = unpack(fields(maps)[str(parent)])
    portals = fields(camp)['portal']
    for zone in zones:
        if any(fields(p).get('pn') == zone.camp_portal for p in fields(portals).values()):
            raise ValueError('The camp portal name is already used')
        x, y = battlefield.free_portal_spot(camp)
        entry = story.clone(next(iter(fields(portals).values())))
        for field, value in dict(pn=zone.camp_portal, tm=zone.map_id, tn='west00', x=x, y=y).items():
            put(entry, field, value)
        put(portals, str(max(int(k) for k in fields(portals)) + 1), entry)
    put(maps, str(parent), story.pack(camp))


# --- the skills --------------------------------------------------------------------------------------

def add_skills(root, new_skills=SKILLS, sheets=SHEETS) -> dict:
    skills = unpack(fields(root['Skill'])['000'])
    skill_table = fields(skills)['skill']
    swfs = {}
    for skill in new_skills:
        if f'{skill.skill_id:07d}' in fields(skill_table):
            raise ValueError('Skill id already used')
        pictures, origin, frames = kage_skills.frames_for(skill, sheets)
        part = 'effect' if skill.kind == 'shield' else 'hit_0'
        bundle = f'Skill_000_skill_{skill.skill_id:07d}_{part}'
        put(skill_table, f'{skill.skill_id:07d}', kage_skills.skill_record(skill, root, bundle, len(pictures), origin))
        swfs[f'swf/Skill/{bundle}.swf'] = bundles.compile_swf(bundle, {f'{bundle}_{i}': p for i, p in enumerate(pictures)})
        icon_swf = f'Skill_000_skill_{skill.skill_id:07d}'
        swfs[f'swf/Skill/{icon_swf}.swf'] = art.single_swf(kage_skills.shields.icon_image(frames[6]), f'{icon_swf}_icon')
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', {f'{s.skill_id:07d}': kage_skills.skill_strings(s) for s in new_skills})
    return swfs


# --- 宇智波带土 ---------------------------------------------------------------------------------------

def sheet_art(record, version, sheets=SHEETS, body_height=None) -> dict:
    """The record's animations filled from a painted sprite sheet (16 poses); returns the art swfs."""
    cells = kage_skills.shields.sheet_frames(version.stem, sheets)
    pictures = {f'{version.stem}_{index}': cell for index, cell in enumerate(cells)}
    standing = [cell.getchannel('A').point(lambda value: 255 if value >= 100 else 0).getbbox() for cell in cells[:4]]
    scale = (body_height or SHEET_BODY_HEIGHT) / max(box[3] - box[1] for box in standing)
    foot = {'x': kage_skills.shields.CELL // 2, 'y': 230}
    bundle, made = f'Mob_{version.template_id}', {}
    for animation, clip in SHEET_CLIPS.items():
        rebuilt, new = bundles.rebuild_animation(fields(fields(record)[animation]), animation,
                                                 [(f'{version.stem}_{index}', foot) for index in clip], pictures, scale, bundle, len(made))
        put(record, animation, rebuilt)
        made.update(new)
    portrait_name = f'{bundle}_info_portrait'
    portrait = cells[0].crop(cells[0].getchannel('A').getbbox())
    portrait.thumbnail((60, 60), Image.Resampling.LANCZOS)
    canvas = Image.new('RGBA', (62, 62))
    canvas.alpha_composite(portrait, ((62 - portrait.width) // 2, 61 - portrait.height))
    put(fields(record)['info'], 'portrait', obj(value=obj(swfName=portrait_name, className=portrait_name), origin=obj(x=31, y=31)))
    return {f'swf/Mob/{bundle}.swf': bundles.compile_swf(bundle, made),
            f'swf/Mob/{portrait_name}.swf': bundles.compile_swf(portrait_name, {portrait_name: canvas})}


def obito_records(root) -> dict:
    """Every version: stats, skills and the art; returns the art swfs."""
    swfs = {}
    for version in OBITO_VERSIONS:
        stats = {key: value for key, value in version.stats.items() if key != 'level'}
        kage = battlefield.Kage(version.template_id, version.name, version.stats['level'], stats, OBITO_SOURCE, version.jutsu, version.face)
        record = story.clone(unpack(fields(root['Mob'])[str(OBITO_SOURCE)]))
        battlefield.set_stats(record, kage)
        put(fields(record)['info'], 'firstAttack', 0)
        put(fields(record)['info'], 'skill', obj(**{'0': obj(stance='attack1', skill=8000, skillRate=40, level=1, attackAfter=600)}))
        battlefield.add_jutsu(record, kage)
        table = fields(fields(record)['info'])['skill']
        index = max(int(key) for key in fields(table)) + 1
        for skill_id, stance, rate in version.rows:
            put(table, str(index), obj(stance=stance, skill=skill_id, skillRate=rate, level=kage.level, attackAfter=800))
            index += 1
        swfs.update(battlefield.model_art(root, record, kage) if version.face else sheet_art(record, version))
        put(root['Mob'], str(version.template_id), story.pack(record))
    return swfs


def widest_platform(game_map) -> tuple[int, int, int, int]:
    """(foothold id, left, right, y) of the widest level platform of a map."""
    return max(level_platforms(game_map), key=lambda platform: platform[2] - platform[1])


def level_platforms(game_map) -> list[tuple[int, int, int, int]]:
    """(foothold id, left, right, y) of every level platform of a map."""
    found = []

    def walk(node, path):
        if type(node).__name__ != 'Obj':
            return
        values = fields(node)
        if 'x1' in values and 'x2' in values:
            if values['y1'] == values['y2'] and values['x1'] != values['x2']:
                found.append((int(path[-1]), min(values['x1'], values['x2']), max(values['x1'], values['x2']), values['y1']))
        else:
            for key, child in values.items():
                walk(child, path + (key,))

    walk(fields(game_map)['foothold'], ())
    return found


def stand_and_list(root) -> None:
    """Each version stands in his map and has a world-boss listing entry."""
    maps, etc = root['Map1'], root['Etc']
    arena = unpack(fields(maps)[str(battlefield.ARENA_TEMPLATE)])
    template = next(e for e in fields(fields(arena)['life']).values() if fields(e).get('type') == 'm')
    listing = unpack(fields(etc)['BossWang'])
    boss_table = fields(listing)['boss']
    for version in OBITO_VERSIONS:
        if version.index in fields(boss_table):
            raise ValueError('The listing index is already used')
        home = unpack(fields(maps)[str(version.map_id)])
        foothold, left, right, y = widest_platform(home)
        x = (left + right) // 2
        entry = story.clone(template)
        for field, value in dict(id=str(version.template_id), x=x, y=y, cy=y, fh=foothold, mobTime=0, rx0=-WORLD_PATROL, rx1=WORLD_PATROL).items():
            put(entry, field, value)
        life = fields(home)['life']
        put(life, str(max(int(key) for key in fields(life)) + 1), entry)
        put(maps, str(version.map_id), story.pack(home))
        row = story.clone(fields(boss_table)[SOURCE_BOSS_ENTRY])
        for field, value in dict(mobid=version.template_id, mapid=version.map_id, x=x, y=y, mobDesc=version.desc,
                                 dropDesc=LISTING_DROP_TEXT, tag=LISTING_TAG, levelDesc='影').items():
            put(row, field, value)
        put(row, 'realSpawnTimes', obj(**{'0': obj(time=version.time)}))
        put(boss_table, version.index, row)
    put(etc, 'BossWang', story.pack(listing))


def portrait_swf(root, version: ObitoVersion, new_swfs: dict) -> bytes:
    """The listing picture: the map he stands in with his model in front."""
    zone = next(z for z in ZONE_MAPS if z.map_id == version.map_id)
    scene = Image.open(SHEETS / f'{zone.stem}.png').convert('RGBA').resize(PORTRAIT_SIZE, Image.Resampling.LANCZOS)
    record = unpack(fields(root['Mob'])[str(version.template_id)])
    first = fields(fields(fields(record)['stand'])['0'])['value']
    swf, class_name = fields(first)['swfName'], fields(first)['className']
    model = art.art_from_swf(new_swfs[f'swf/Mob/{swf}.swf'])[class_name].convert('RGBA')
    model = model.crop(model.getchannel('A').getbbox())
    model.thumbnail((100, 108), Image.Resampling.LANCZOS)
    scene.alpha_composite(model, ((PORTRAIT_SIZE[0] - model.width) // 2, PORTRAIT_SIZE[1] - 1 - model.height))
    return art.single_swf(scene, f'Effect_Wang_{version.index}')


# --- assembling ---------------------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    mobs = root['Mob']
    if any(str(t) in fields(mobs) for t in (*(v.template_id for v in OBITO_VERSIONS), *(m[0] for m in MONSTERS))):
        raise ValueError('Template ids are already used')
    swfs = {}
    paint_zone_monsters(mobs)
    swfs.update(zone_monster_swfs())
    swfs.update(add_skills(root))
    swfs.update(obito_records(root))
    story.add_names(root, 'Mob', {m[0]: dict(name=m[1]) for m in MONSTERS} | {v.template_id: dict(name=v.name) for v in OBITO_VERSIONS})
    for zone in ZONE_MAPS:
        new_zone_map(root, zone)
        swfs[f'swf/Back/Back_battlefield_{zone.map_id}.swf'] = zone_background_swf(zone.stem, zone.map_id)
    story.add_names(root, 'Map', {z.map_id: dict(mapName=z.name) for z in ZONE_MAPS})
    add_camp_portals(root)
    stand_and_list(root)
    for version in OBITO_VERSIONS:
        swfs[f'swf/Effect/Effect_Wang_{version.index}.swf'] = portrait_swf(root, version, swfs)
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
