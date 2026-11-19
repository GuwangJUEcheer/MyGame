"""The five Kage together in one arena, and each of them as a world boss in his home map.

  五影战场 115070000   all five Kage stand together on the long ground of one map; reached by a new portal in
                       the 联军营地 (the five single arenas stay)
  世界 Boss             【四战】火影·纲手 (木叶村), 风影·我爱罗 (砂之国边境; the 一尾·守鹤 when he falls), 雷影·艾 (雷之国),
                       水影·照美冥 (水之国大门), 土影·大野木 (土之国大门); the numbers and skills are those of the arenas;
                       each has a world-boss listing entry and its own portrait picture

The 雷影 and 水影 are built from their transform-card models and the 土影 is tinted, so none of them looks like the
older world-boss Kage; 纲手, 我爱罗 and 守鹤 share the art of the arena versions.
Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import dataclass

from PIL import Image

import add_boss_second_phases as second_phases
import add_five_kage_battlefield as battlefield
import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
import rework_kakuzu as kakuzu
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'five-kage-joint-arena-and-world-bosses-v1'
SHEETS = battlefield.SHEETS

CAMP = battlefield.CAMP
JOINT_ARENA, JOINT_STEM, JOINT_NAME = 115070000, 'five-kage-joint-field', '五影战场'
GROUND_FOOTHOLD, GROUND_Y = 1, 1108                        # the long floor of the arena map
JOINT_X = (900, 1200, 1500, 1800, 2100)
JOINT_PATROL = 300
JOINT_BOSSES = (2100070, 2100071, 2100072, 2100073, 2100075)       # the arena Kage, in the order they stand
CAMP_PORTAL_NAME = 'west02'
SOURCE_BOSS_ENTRY = '13'                                            # the 土影 listing entry the new ones are made from
TINT = (230, 185, 80)                                              # the world 土影's armour is tinted gold
EARTH_KAGE_ART = 'Mob_2100024'


@dataclass(frozen=True)
class WorldKage:
    template_id: int
    name: str
    arena_template: int          # whose numbers, skills and rows this Kage has
    home_map: int
    index: str                   # the world-boss listing entry (and its portrait Effect_Wang_<index>)
    background: str              # the stem of the arena background used behind the portrait
    face: int                    # transform-card model to build the art from (0: art of the arena version / tinted)
    tag: str
    time: str
    desc: str


WORLD_KAGE = (
    WorldKage(2100080, '【四战】火影·纲手', 2100072, 100000000, '15', 'hokage-field', 0, '火', '12-00-00',
              '千手一族的传人，五代目火影，百豪之术的施术者。一身怪力，拳出山崩，暴击不断。'),
    WorldKage(2100081, '【四战】风影·我爱罗', 2100073, 106010000, '16', 'kazekage-field', 0, '风', '14-00-00',
              '砂隐村的五代目风影，人柱力。砂之盾、砂瀑送葬，倒下之后一尾守鹤将暴走现身。'),
    WorldKage(2100083, '【四战】雷影·艾', 2100071, 111010000, '17', 'raikage-field', 10_000_076, '雷', '16-00-00',
              '云隐村的四代目雷影，雷遁铠加身，速度和力量都是影级之最。'),
    WorldKage(2100085, '【四战】土影·大野木', 2100075, 113010000, '18', 'tsuchikage-field', 0, '土', '18-00-00',
              '岩隐村的三代目土影，土遁与尘遁的大师。尘盾护体，尘遁·原界剥离能把防御与闪避不足的人直接化为尘埃。'),
    WorldKage(2100084, '【四战】水影·照美冥', 2100070, 112010000, '19', 'mizukage-field', 10_000_054, '水', '20-00-00',
              '雾隐村的五代目水影，溶遁与沸遁的使用者，酸雾会让一切缓缓溶解。'),
)
WORLD_SHUKAKU = 2100082
WORLD_SHUKAKU_NAME, ARENA_SHUKAKU = '【四战】一尾·守鹤', 2100074
LISTING_DROP_TEXT = '一定几率获得150级高级装备、本影专属卡片与变身卡、点券卡、各类礼包、精魄、灵珠、打造石，以及10个元宝袋（共10万元宝）'
PORTRAIT_SIZE = (174, 116)
WORLD_PATROL = 500


# --- the world Kage -------------------------------------------------------------------------------

def world_record(root, kage: WorldKage):
    """The arena Kage's record, under a new template; returns it and the art swfs it needs."""
    record = story.clone(unpack(fields(root['Mob'])[str(kage.arena_template)]))
    put(fields(record)['info'], 'firstAttack', 0)
    swfs = {}
    if kage.face:
        swfs = battlefield.model_art(root, record, battlefield.Kage(kage.template_id, kage.name, 0, {}, 0, (), kage.face))
    elif kage.arena_template == 2100075:
        source, target = EARTH_KAGE_ART, f'Mob_{kage.template_id}'
        kakuzu.rename_art(record, source, target)
        portrait = (LIVE / f'swf/Mob/{source}_info_portrait.swf').read_bytes()
        swfs = {f'swf/Mob/{target}.swf': kakuzu.tinted_swf(source, target, TINT),
                f'swf/Mob/{target}_info_portrait.swf': second_phases.rename_swf(portrait, source, target)}
    return record, swfs


def add_world_kage(root) -> dict:
    mobs = root['Mob']
    swfs = {}
    for kage in WORLD_KAGE:
        record, art_swfs = world_record(root, kage)
        put(mobs, str(kage.template_id), story.pack(record))
        swfs.update(art_swfs)
    form = story.clone(unpack(fields(mobs)[str(ARENA_SHUKAKU)]))
    put(fields(form)['info'], 'firstAttack', 0)
    put(mobs, str(WORLD_SHUKAKU), story.pack(form))
    story.add_names(root, 'Mob', {k.template_id: dict(name=k.name) for k in WORLD_KAGE} | {WORLD_SHUKAKU: dict(name=WORLD_SHUKAKU_NAME)})
    return swfs


# --- the listing ----------------------------------------------------------------------------------------

def widest_platform(game_map) -> tuple[int, int, int, int]:
    """(foothold id, left, right, y) of the widest level platform of a map."""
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
    return max(found, key=lambda platform: platform[2] - platform[1])


def home_spot(root, map_id: int) -> tuple[int, int, int]:
    """Where the world boss stands in his home map: the middle of its widest platform (x, y, foothold id)."""
    foothold, left, right, y = widest_platform(unpack(fields(root['Map1'])[str(map_id)]))
    return (left + right) // 2, y, foothold


def add_home_entries(root) -> None:
    """A standing place for each world Kage in his home map (his listing entry says when he appears)."""
    maps = root['Map1']
    arena = unpack(fields(maps)[str(battlefield.ARENA_TEMPLATE)])      # its boss entry is the model of every standing place
    template = next(entry for entry in fields(fields(arena)['life']).values() if fields(entry).get('type') == 'm')
    for kage in WORLD_KAGE:
        home = unpack(fields(maps)[str(kage.home_map)])
        life = fields(home)['life']
        entry = story.clone(template)
        x, y, foothold = home_spot(root, kage.home_map)
        for field, value in dict(id=str(kage.template_id), x=x, y=y, cy=y, fh=foothold, mobTime=0, rx0=-WORLD_PATROL, rx1=WORLD_PATROL).items():
            put(entry, field, value)
        put(life, str(max((int(key) for key in fields(life)), default=-1) + 1), entry)
        put(maps, str(kage.home_map), story.pack(home))


def add_listing(root) -> None:
    etc = root['Etc']
    listing = unpack(fields(etc)['BossWang'])
    boss_table = fields(listing)['boss']
    entries = fields(boss_table)
    for kage in WORLD_KAGE:
        if kage.index in entries:
            raise ValueError('The listing index is already used')
        x, y, _ = home_spot(root, kage.home_map)
        entry = story.clone(entries[SOURCE_BOSS_ENTRY])
        for field, value in dict(mobid=kage.template_id, mapid=kage.home_map, x=x, y=y, mobDesc=kage.desc, dropDesc=LISTING_DROP_TEXT,
                                 tag=kage.tag, levelDesc='影').items():
            put(entry, field, value)
        put(entry, 'realSpawnTimes', obj(**{'0': obj(time=kage.time)}))
        put(boss_table, kage.index, entry)
    put(etc, 'BossWang', story.pack(listing))


def portrait_swf(kage: WorldKage, model: Image.Image) -> bytes:
    """The listing picture: the Kage's battlefield with his model standing in it."""
    scene = Image.open(SHEETS / f'{kage.background}.png').convert('RGBA').resize(PORTRAIT_SIZE, Image.Resampling.LANCZOS)
    model = model.convert('RGBA')
    model = model.crop(model.getchannel('A').getbbox())
    model.thumbnail((100, 108), Image.Resampling.LANCZOS)
    scene.alpha_composite(model, ((PORTRAIT_SIZE[0] - model.width) // 2, PORTRAIT_SIZE[1] - 1 - model.height))
    return art.single_swf(scene, f'Effect_Wang_{kage.index}')


# --- the joint arena --------------------------------------------------------------------------------------

def new_joint_arena(root) -> None:
    maps = root['Map1']
    if str(JOINT_ARENA) in fields(maps):
        raise ValueError('The joint arena id is already used')
    game_map = story.clone(unpack(fields(maps)[str(battlefield.ARENA_TEMPLATE)]))
    put(fields(game_map)['info'], 'reqLevel', battlefield.REQUIRED_LEVEL)
    battlefield.set_background(root, game_map, JOINT_STEM, JOINT_ARENA)
    portal = fields(fields(game_map)['portal'])['0']
    put(portal, 'tm', CAMP)
    put(portal, 'tn', CAMP_PORTAL_NAME)
    life = fields(game_map)['life']
    template = next(entry for entry in fields(life).values() if fields(entry).get('type') == 'm')
    entries = []
    for x, boss in zip(JOINT_X, JOINT_BOSSES):
        entry = story.clone(template)
        for field, value in dict(id=str(boss), x=x, y=GROUND_Y, cy=GROUND_Y, fh=GROUND_FOOTHOLD, mobTime=battlefield.RESPAWN_SECONDS,
                                 rx0=-JOINT_PATROL, rx1=JOINT_PATROL).items():
            put(entry, field, value)
        entries.append(entry)
    life.dynamic[:] = [(str(index), entry) for index, entry in enumerate(entries)]
    put(maps, str(JOINT_ARENA), story.pack(game_map))


def add_camp_portal(root) -> None:
    """One more portal in the camp, to the joint arena."""
    maps = root['Map1']
    camp = unpack(fields(maps)[str(CAMP)])
    portals = fields(camp)['portal']
    key = str(max(int(k) for k in fields(portals)) + 1)
    x, y = battlefield.free_portal_spot(camp)
    entry = story.clone(next(iter(fields(portals).values())))
    for field, value in dict(pn=CAMP_PORTAL_NAME, tm=JOINT_ARENA, tn='west00', x=x, y=y).items():
        put(entry, field, value)
    put(portals, key, entry)
    put(maps, str(CAMP), story.pack(camp))


# --- assembling ---------------------------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    ids = [str(k.template_id) for k in WORLD_KAGE] + [str(WORLD_SHUKAKU)]
    if any(i in fields(root['Mob']) for i in ids):
        raise ValueError('World template ids are already used')
    swfs = add_world_kage(root)
    add_listing(root)
    add_home_entries(root)
    new_joint_arena(root)
    story.add_names(root, 'Map', {JOINT_ARENA: dict(mapName=JOINT_NAME)})
    add_camp_portal(root)
    swfs[f'swf/Back/Back_battlefield_{JOINT_ARENA}.swf'] = battlefield.background_swf(JOINT_STEM, JOINT_ARENA)
    for kage in WORLD_KAGE:
        swfs[f'swf/Effect/Effect_Wang_{kage.index}.swf'] = portrait_swf(kage, standing_picture(root, kage, swfs))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swfs


def standing_picture(root, kage: WorldKage, new_swfs: dict) -> Image.Image:
    """The standing picture of a world Kage: from the art being built now, or from the installed art."""
    record = unpack(fields(root['Mob'])[str(kage.template_id)])
    first = fields(fields(fields(record)['stand'])['0'])['value']
    swf, class_name = fields(first)['swfName'], fields(first)['className']
    body = new_swfs.get(f'swf/Mob/{swf}.swf') or (LIVE / f'swf/Mob/{swf}.swf').read_bytes()
    return art.art_from_swf(body)[class_name]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], {name: len(body) for name, body in swfs.items()})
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
