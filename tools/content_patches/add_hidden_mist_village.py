"""雾隐村: a new map in the Land of Water, three Hidden Mist monsters and the boss 干柿鬼鲛.

  map      112050000 雾隐村, entered through a new portal in 水之国大门 (112010000); the layout is that of
           雨中小路 (112040000), the background is newly painted (output/imagegen/mist-village)
  monsters 雾隐刀客 1000059, 雾隐幻术师 1000060, 鲛弹鲨 1000061: level 120-122, every one of them uses the 水遁
           class skills (水之刃, 水龙弹, 大瀑布之术); the art is drawn by the image model
  boss     【BOSS】干柿鬼鲛 2100052, level 120, art from his own transform-card model (Char_10000025);
           the server sends two 鲛弹鲨 at him when his HP falls to 70% and to 40%
  listing  world-boss entry 14 with its portrait Effect_Wang_14

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image

import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import character_art, fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'hidden-mist-village-and-kisame-v1'
MIST_ART = LIVE.parents[1] / 'output/imagegen/mist-village'

HUB, TEMPLATE_MAP, NEW_MAP = 112010000, 112040000, 112050000
NEW_MAP_NAME, BACKGROUND_STEM = '雾隐村', 'mist-village'
REQUIRED_LEVEL = 100
HUB_PORTAL = dict(key='5', source_key='2', name='east03', x=1900, y=248, target_name='west00')   # on the lower right platform
RETURN_PORTAL = ('0', HUB, 'east03')

# new monster: (template id, art/stat source, name, level, sprite sheet stem, sprite height, 水遁 skills)
WATER_BLADE, WATER_DRAGON, WATER_FALL = 2001001, 2001002, 2001003      # 水之刃, 水龙弹, 大瀑布之术
BLADE_ID, ILLUSIONIST_ID, SHARK_ID = 1000059, 1000060, 1000061
MONSTERS = (
    (BLADE_ID, 1000046, '雾隐刀客', 120, 'mist-swordsman', 118, (WATER_BLADE, WATER_DRAGON)),
    (ILLUSIONIST_ID, 1000046, '雾隐幻术师', 121, 'mist-illusionist', 112, (WATER_DRAGON, WATER_FALL)),
    (SHARK_ID, 1000047, '鲛弹鲨', 122, 'bullet-shark', 96, (WATER_DRAGON, WATER_FALL)),
)
BASE_LEVEL = 118
BASE_STATS = {'maxHP': 50443, 'atk': 4825, 'def': 740, 'exp': 4200, 'eva': 1870, 'bsk': 449}
JUTSU_RATE, BASIC_HIT = 45, 8000

KISAME, KISAME_SOURCE, KISAME_FACE = 2100052, 2100023, 10000025    # the 水影's record holds the same animation set
KISAME_NAME = '【BOSS】干柿鬼鲛'
KISAME_STATS = dict(level=120, maxHP=60_000_000, atk=240_000, exp=5200, boss=1, firstAttack=1, **{'def': 52_000})
KISAME_SCALE = 1.8
KISAME_ANIMATIONS = {'stand': 'stand', 'move': 'walk', 'jump': 'jump', 'hit1': 'hit', 'die1': 'dead',
                     'attack1': 'attack', 'attack2': 'stab1'}
BOSS_LIST_INDEX, WORLD_BOSS_TEMPLATE_INDEX = '14', '13'
BOSS_DESC = ('干柿鬼鲛，雾隐村的叛忍，“忍刀七人众”之一，被称为“带尾的尾兽”。手持鲛肌，擅长水遁·水牢之术和鲛弹之术，'
             '会召唤鲨鱼群围攻对手。')
BOSS_DROP_DESC = '一定几率获得120级高级装备、干柿鬼鲛卡、鲛肌相关奖励、稀有通灵兽、商城道具，以及大精华露、传说装备打造石'
BOSS_SPAWN_TIME = '19-30-00'
PORTRAIT_SIZE = (174, 116)


# --- monsters ---------------------------------------------------------------------------

def add_jutsu(info, skill_ids: tuple[int, ...], level: int) -> None:
    skills = fields(info)['skill']
    index = max(int(key) for key in fields(skills)) + 1
    for skill_id in skill_ids:
        put(skills, str(index), obj(stance='attack1', skill=skill_id, skillRate=JUTSU_RATE, level=level, attackAfter=600))
        index += 1


def new_monster(mobs, template_id, source_id, level, skill_ids) -> None:
    record = story.clone(unpack(fields(mobs)[str(source_id)]))
    info = fields(record)['info']
    factor = 1.07 ** (level - BASE_LEVEL)
    for field, base in BASE_STATS.items():
        put(info, field, round(base * factor))
    put(info, 'level', level)
    add_jutsu(info, skill_ids, level)
    put(mobs, str(template_id), story.pack(record))


def paint_monsters(mobs) -> None:
    """Fill the new monsters' animations and portraits from the model's sprite sheets (files go to the candidate folder)."""
    art.ART = MIST_ART
    art.CANDIDATE = MIST_ART / 'candidate'
    for template_id, source_id, name, level, stem, height, skill_ids in MONSTERS:
        new_monster(mobs, template_id, source_id, level, skill_ids)
        art.prepare_mob(mobs, template_id, source_id, name, stem, '', height)


# --- 干柿鬼鲛 ---------------------------------------------------------------------------

def char_frames(face, animation: str):
    """The model's frames of one animation: class name and origin of each."""
    frames = fields(fields(face)[animation])
    bodies = [fields(frames[key])['body'] for key in sorted(frames, key=int)]
    return [(fields(fields(body)['value'])['className'], fields(fields(body)['origin'])) for body in bodies]


def fill_missing_frames(face, pictures: dict, animations) -> None:
    """A model whose swf lacks a frame its definition names (阿凯's hit) shows its standing pose there."""
    standing = pictures[char_frames(face, 'stand')[0][0]]
    for animation in animations:
        for class_name, _ in char_frames(face, animation):
            pictures.setdefault(class_name, standing)


def kisame_art(root):
    """The boss record and the swfs of his art, built from his transform-card model."""
    mobs = root['Mob']
    record = story.clone(unpack(fields(mobs)[str(KISAME_SOURCE)]))
    info = fields(record)['info']
    for key, value in KISAME_STATS.items():
        put(info, key, value)
    put(info, 'bianyi', obj())
    add_jutsu(info, (WATER_BLADE, WATER_DRAGON, WATER_FALL), KISAME_STATS['level'])
    face = unpack(fields(root['M_Char'])[str(KISAME_FACE)])
    pictures = character_art((LIVE / f'swf/Char/Char_{KISAME_FACE}.swf').read_bytes())
    bundle, made = f'Mob_{KISAME}', {}
    for animation, char_animation in KISAME_ANIMATIONS.items():
        rebuilt, new = bundles.rebuild_animation(fields(fields(record)[animation]), animation,
                                                 char_frames(face, char_animation), pictures, KISAME_SCALE, bundle, len(made))
        put(record, animation, rebuilt)
        made.update(new)
    portrait_name = f'{bundle}_info_portrait'
    portrait = pictures[f'Char_{KISAME_FACE}_info_portrait'].convert('RGBA').resize((62, 62), Image.Resampling.LANCZOS)
    put(info, 'portrait', obj(value=obj(swfName=portrait_name, className=portrait_name), origin=obj(x=31, y=31)))
    swfs = {f'swf/Mob/{bundle}.swf': bundles.compile_swf(bundle, made),
            f'swf/Mob/{portrait_name}.swf': bundles.compile_swf(portrait_name, {portrait_name: portrait})}
    put(mobs, str(KISAME), story.pack(record))
    return pictures, swfs


# --- the map, its way in and the boss listing --------------------------------------------

def mist_background_swf() -> bytes:
    image = Image.open(MIST_ART / 'originals' / f'{BACKGROUND_STEM}.png').convert('RGBA').resize((2048, 1366), Image.Resampling.LANCZOS)
    return art.single_swf(image, f'Back_mist_{NEW_MAP}', opaque=True)


def add_background(root) -> None:
    name = f'Back_mist_{NEW_MAP}'
    back = obj(z=0, value=obj(swfName=name, className=name), origin=obj(x=1024, y=683))
    put(root['Back'], BACKGROUND_STEM, story.pack(obj(back=obj(**{'0': back}))))


def new_map(root) -> None:
    maps = root['Map1']
    if str(NEW_MAP) in fields(maps):
        raise ValueError('The map id is already used')
    game_map = story.clone(unpack(fields(maps)[str(TEMPLATE_MAP)]))
    put(fields(game_map)['info'], 'reqLevel', REQUIRED_LEVEL)
    put(game_map, 'back', obj(**{'0': obj(a=255, cx=0, rx=-15, type=0, cy=0, ry=-10, bS=BACKGROUND_STEM, no=0, y=-360, front=0, x=0, f=0)}))
    key, target_map, target_name = RETURN_PORTAL
    portal = fields(fields(game_map)['portal'])[key]
    put(portal, 'tm', target_map)
    put(portal, 'tn', target_name)
    replacements = {  # the monsters that stand in 雨中小路 -> the ones that stand here
        '1000045': str(BLADE_ID), '1000046': str(ILLUSIONIST_ID), '1000047': str(SHARK_ID), '1000048': str(BLADE_ID),
        str(KISAME_SOURCE): str(KISAME),
    }
    for entry in fields(fields(game_map)['life']).values():
        if fields(entry).get('type') == 'm':
            put(entry, 'id', replacements[str(fields(entry)['id'])])
    put(maps, str(NEW_MAP), story.pack(game_map))


def add_hub_portal(root) -> None:
    maps = root['Map1']
    hub = unpack(fields(maps)[str(HUB)])
    portals = fields(hub)['portal']
    if HUB_PORTAL['key'] in fields(portals):
        raise ValueError('The hub portal key is already used')
    entry = story.clone(fields(portals)[HUB_PORTAL['source_key']])
    for field, value in dict(pn=HUB_PORTAL['name'], tm=NEW_MAP, tn=HUB_PORTAL['target_name'], x=HUB_PORTAL['x'], y=HUB_PORTAL['y']).items():
        put(entry, field, value)
    put(portals, HUB_PORTAL['key'], entry)
    put(maps, str(HUB), story.pack(hub))


def kisame_spot(root) -> tuple[int, int]:
    """Where the 水影 stood in 雨中小路 is where 鬼鲛 stands in 雾隐村."""
    game_map = unpack(fields(root['Map1'])[str(TEMPLATE_MAP)])
    entry = next(entry for entry in fields(fields(game_map)['life']).values() if fields(entry).get('id') == str(KISAME_SOURCE))
    return fields(entry)['x'], fields(entry)['y']


def add_boss_listing(root) -> None:
    etc = root['Etc']
    listing = unpack(fields(etc)['BossWang'])
    entries = fields(listing)['boss']
    if BOSS_LIST_INDEX in fields(entries):
        raise ValueError('The boss listing index is already used')
    x, y = kisame_spot(root)
    entry = story.clone(fields(entries)[WORLD_BOSS_TEMPLATE_INDEX])
    for field, value in dict(mobid=KISAME, mapid=NEW_MAP, x=x, y=y, mobDesc=BOSS_DESC, dropDesc=BOSS_DROP_DESC, tag='水').items():
        put(entry, field, value)
    put(entry, 'realSpawnTimes', obj(**{'0': obj(time=BOSS_SPAWN_TIME)}))
    put(entries, BOSS_LIST_INDEX, entry)
    put(etc, 'BossWang', story.pack(listing))


def boss_portrait_swf(pictures) -> bytes:
    scene = Image.open(MIST_ART / 'originals' / f'{BACKGROUND_STEM}.png').convert('RGBA').resize(PORTRAIT_SIZE, Image.Resampling.LANCZOS)
    model = pictures[f'Char_{KISAME_FACE}_stand_0_body'].convert('RGBA')
    model = model.crop(model.getchannel('A').getbbox())
    model.thumbnail((90, 105), Image.Resampling.LANCZOS)
    scene.alpha_composite(model, ((PORTRAIT_SIZE[0] - model.width) // 2, PORTRAIT_SIZE[1] - 1 - model.height))
    return art.single_swf(scene, f'Effect_Wang_{BOSS_LIST_INDEX}')


# --- assembling -------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    mobs = root['Mob']
    if any(str(template[0]) in fields(mobs) for template in MONSTERS) or str(KISAME) in fields(mobs):
        raise ValueError('Template ids are already occupied')
    paint_monsters(mobs)
    pictures, swfs = kisame_art(root)
    story.add_names(root, 'Mob', {template[0]: dict(name=template[2]) for template in MONSTERS} | {KISAME: dict(name=KISAME_NAME)})
    add_background(root)
    new_map(root)
    story.add_names(root, 'Map', {NEW_MAP: dict(mapName=NEW_MAP_NAME)})
    add_hub_portal(root)
    add_boss_listing(root)
    swfs[f'swf/Back/Back_mist_{NEW_MAP}.swf'] = mist_background_swf()
    swfs[f'swf/Effect/Effect_Wang_{BOSS_LIST_INDEX}.swf'] = boss_portrait_swf(pictures)
    for template in MONSTERS:
        for suffix in ('', '_info_portrait'):
            swfs[f'swf/Mob/Mob_{template[0]}{suffix}.swf'] = (art.CANDIDATE / f'swf/Mob/Mob_{template[0]}{suffix}.swf').read_bytes()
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
