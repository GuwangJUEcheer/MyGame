"""四战战场: a camp and five arenas where the five Kage are fought, entered from the 晓组织基地.

  maps      115010000 联军营地 (the camp: a hub of the 水之国大门's layout with no monsters),
            115020000 水影战场, 115030000 雷影战场, 115040000 火影战场, 115050000 风影战场, 115060000 土影战场
            (each arena has the layout of 土影之殿 and its Kage alone in it, back after 30 minutes)
  entrance  one more portal in the 晓组织基地 (110010000); the base is not otherwise touched
  Kage      水影·照美冥 2100070, 雷影·艾 2100071, 火影·纲手 2100072, 风影·我爱罗 2100073 (turns into the
            一尾 守鹤 2100074 when he falls), 土影·大野木 2100075; their numbers are in KAGE below
  art       the backgrounds are painted by the image model (output/imagegen/five-kage-battlefield); 水影, 雷影 and
            土影 keep the art of the world bosses, 纲手 and 我爱罗 are built from their transform-card models

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import dataclass

from PIL import Image

import add_hidden_mist_village as mist
import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import character_art, fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'five-kage-battlefield-v1'
SHEETS = LIVE.parents[1] / 'output/imagegen/five-kage-battlefield/originals'

AKATSUKI_BASE, HUB_TEMPLATE, ARENA_TEMPLATE = 110010000, 112010000, 113040000
CAMP = 115010000
REQUIRED_LEVEL = 100
RESPAWN_SECONDS = 1800
ENTRANCE_PORTAL_NAME = 'east02'
PLATFORM_PORTAL_RISE = 17           # a portal stands this far above its platform


@dataclass(frozen=True)
class Arena:
    map_id: int
    name: str
    stem: str                 # the background's file stem
    hub_portal_key: str       # the camp's portal that leads here
    boss_id: int


ARENAS = (
    Arena(115020000, '水影战场', 'mizukage-field', '0', 2100070),
    Arena(115030000, '雷影战场', 'raikage-field', '1', 2100071),
    Arena(115040000, '火影战场', 'hokage-field', '2', 2100072),
    Arena(115050000, '风影战场', 'kazekage-field', '4', 2100073),
    Arena(115060000, '土影战场', 'tsuchikage-field', '5', 2100075),
)
CAMP_STEM, CAMP_NAME = 'allied-camp', '联军营地'
CAMP_RETURN_PORTAL_KEY = '3'


@dataclass(frozen=True)
class Kage:
    template_id: int
    name: str
    level: int
    stats: dict               # maxHP, atk, def, and anything else that differs from the source
    source: int               # the record the Kage is cloned from
    jutsu: tuple[int, ...]    # class jutsu he casts
    model_face: int = 0       # a transform-card model to build the art from (0 = keep the source's art)


GAARA_SECOND_FORM, SHUKAKU_SOURCE = 2100074, 6000000
KAGE = (
    Kage(2100070, '【五影】水影·照美冥', 140, dict(maxHP=100_000_000, atk=300_000, **{'def': 80_000}), 2100023, (2001001, 2001002, 2001003)),
    Kage(2100071, '【五影】雷影·艾', 145, dict(maxHP=140_000_000, atk=380_000, **{'def': 100_000}), 2100022, (3001001, 3001002, 3001003)),
    Kage(2100072, '【五影】火影·纲手', 150, dict(maxHP=180_000_000, atk=450_000, bsk=5_000, **{'def': 110_000}), 2100023, (), 10_000_009),
    Kage(2100073, '【五影】风影·我爱罗', 150, dict(maxHP=200_000_000, atk=500_000, **{'def': 120_000}), 2100023, (4001001, 4001002, 4001003), 10_000_007),
    Kage(2100075, '【五影】土影·大野木', 155, dict(maxHP=250_000_000, atk=700_000, **{'def': 150_000}), 2100024, ()),
)
SHUKAKU = Kage(GAARA_SECOND_FORM, '【五影】一尾·守鹤', 150, dict(maxHP=250_000_000, atk=600_000, **{'def': 120_000}), SHUKAKU_SOURCE, ())
CHAR_ANIMATIONS = {'stand': 'stand', 'move': 'walk', 'jump': 'jump', 'hit1': 'hit', 'die1': 'dead',
                   'attack1': 'attack', 'attack2': 'stab1'}
CHAR_SCALE = 1.8
JUTSU_RATE = 12
BOSS_DESCRIPTIONS = {}


# --- the Kage ----------------------------------------------------------------------------

def set_stats(record, kage: Kage) -> None:
    info = fields(record)['info']
    put(info, 'level', kage.level)
    for key, value in kage.stats.items():
        put(info, key, value)
    put(info, 'boss', 1)
    put(info, 'firstAttack', 1)


def add_jutsu(record, kage: Kage) -> None:
    """The Kage's class jutsu are added to the skills he already has."""
    if kage.jutsu:
        info = fields(record)['info']
        skills = fields(info)['skill']
        index = max(int(key) for key in fields(skills)) + 1
        for skill_id in kage.jutsu:
            put(skills, str(index), obj(stance='attack2', skill=skill_id, skillRate=JUTSU_RATE, level=kage.level, attackAfter=700))
            index += 1


def model_art(root, record, kage: Kage):
    """Rebuild the record's animations from a transform-card model; returns the art swfs."""
    face = unpack(fields(root['M_Char'])[str(kage.model_face)])
    pictures = character_art((LIVE / f'swf/Char/Char_{kage.model_face}.swf').read_bytes())
    mist.fill_missing_frames(face, pictures, CHAR_ANIMATIONS.values())
    bundle, made = f'Mob_{kage.template_id}', {}
    for animation, char_animation in CHAR_ANIMATIONS.items():
        rebuilt, new = bundles.rebuild_animation(fields(fields(record)[animation]), animation, mist.char_frames(face, char_animation),
                                                 pictures, CHAR_SCALE, bundle, len(made))
        put(record, animation, rebuilt)
        made.update(new)
    portrait_name = f'{bundle}_info_portrait'
    portrait = pictures[f'Char_{kage.model_face}_info_portrait'].convert('RGBA').resize((62, 62), Image.Resampling.LANCZOS)
    put(fields(record)['info'], 'portrait', obj(value=obj(swfName=portrait_name, className=portrait_name), origin=obj(x=31, y=31)))
    return {f'swf/Mob/{bundle}.swf': bundles.compile_swf(bundle, made),
            f'swf/Mob/{portrait_name}.swf': bundles.compile_swf(portrait_name, {portrait_name: portrait})}


def new_kage(root, kage: Kage):
    record = story.clone(unpack(fields(root['Mob'])[str(kage.source)]))
    set_stats(record, kage)
    add_jutsu(record, kage)
    swfs = model_art(root, record, kage) if kage.model_face else {}
    put(root['Mob'], str(kage.template_id), story.pack(record))
    return swfs


def shukaku_form(root):
    record = story.clone(unpack(fields(root['Mob'])[str(SHUKAKU.source)]))
    set_stats(record, SHUKAKU)
    put(root['Mob'], str(SHUKAKU.template_id), story.pack(record))


# --- the maps ----------------------------------------------------------------------------

def platforms(game_map) -> list[tuple[int, int, int]]:
    """(left, right, y) of every level foothold of a map."""
    found = []

    def walk(node):
        if type(node).__name__ == 'Obj':
            values = fields(node)
            if 'x1' in values and 'x2' in values:
                if values['y1'] == values['y2'] and values['x1'] != values['x2']:
                    found.append((min(values['x1'], values['x2']), max(values['x1'], values['x2']), values['y1']))
            else:
                for child in values.values():
                    walk(child)

    walk(fields(game_map)['foothold'])
    return found


PORTAL_SPOT_STEP, PORTAL_SPOT_MARGIN = 100, 80      # candidate spots lie every 100 pixels along a wide platform, 80 pixels in from its ends


def free_portal_spot(game_map) -> tuple[int, int]:
    """The spot on a wide platform that is farthest from every portal already in the map (each new portal therefore goes to a spot of its own)."""
    portals = [(fields(p)['x'], fields(p)['y']) for p in fields(fields(game_map)['portal']).values()]
    spots = [(x, y - PLATFORM_PORTAL_RISE)
             for left, right, y in platforms(game_map) if right - left >= 300
             for x in range(left + PORTAL_SPOT_MARGIN, right - PORTAL_SPOT_MARGIN + 1, PORTAL_SPOT_STEP)]
    return max(spots, key=lambda spot: min((spot[0] - x) ** 2 + (spot[1] - py) ** 2 for x, py in portals))


def add_entrance(root) -> None:
    """One more portal in the 晓组织基地, to the camp; nothing else in the base changes."""
    maps = root['Map1']
    base = unpack(fields(maps)[str(AKATSUKI_BASE)])
    portals = fields(base)['portal']
    key = str(max(int(k) for k in fields(portals)) + 1)
    if any(fields(p).get('pn') == ENTRANCE_PORTAL_NAME for p in fields(portals).values()):
        raise ValueError('The entrance portal name is already used')
    x, y = free_portal_spot(base)
    entry = story.clone(next(iter(fields(portals).values())))
    hub = unpack(fields(maps)[str(HUB_TEMPLATE)])
    return_portal_name = fields(fields(fields(hub)['portal'])[CAMP_RETURN_PORTAL_KEY])['pn']
    for field, value in dict(pn=ENTRANCE_PORTAL_NAME, tm=CAMP, tn=return_portal_name, x=x, y=y).items():
        put(entry, field, value)
    put(portals, key, entry)
    put(maps, str(AKATSUKI_BASE), story.pack(base))


def background_swf(stem: str, map_id: int) -> bytes:
    image = Image.open(SHEETS / f'{stem}.png').convert('RGBA').resize((2048, 1366), Image.Resampling.LANCZOS)
    return art.single_swf(image, f'Back_battlefield_{map_id}', opaque=True)


def set_background(root, game_map, stem: str, map_id: int) -> None:
    name = f'Back_battlefield_{map_id}'
    back = obj(z=0, value=obj(swfName=name, className=name), origin=obj(x=1024, y=683))
    put(root['Back'], stem, story.pack(obj(back=obj(**{'0': back}))))
    put(game_map, 'back', obj(**{'0': obj(a=255, cx=0, rx=-15, type=0, cy=0, ry=-10, bS=stem, no=0, y=-360, front=0, x=0, f=0)}))


def drop_monsters(game_map) -> None:
    life = fields(game_map)['life']
    kept = [entry for entry in fields(life).values() if fields(entry).get('type') != 'm']
    life.dynamic[:] = [(str(index), entry) for index, entry in enumerate(kept)]


def new_camp(root) -> None:
    maps = root['Map1']
    camp = story.clone(unpack(fields(maps)[str(HUB_TEMPLATE)]))
    put(fields(camp)['info'], 'reqLevel', REQUIRED_LEVEL)
    set_background(root, camp, CAMP_STEM, CAMP)
    drop_monsters(camp)
    portals = fields(fields(camp)['portal'])
    for arena in ARENAS:
        put(portals[arena.hub_portal_key], 'tm', arena.map_id)
        put(portals[arena.hub_portal_key], 'tn', 'west00')
    put(portals[CAMP_RETURN_PORTAL_KEY], 'tm', AKATSUKI_BASE)
    put(portals[CAMP_RETURN_PORTAL_KEY], 'tn', ENTRANCE_PORTAL_NAME)
    put(maps, str(CAMP), story.pack(camp))


def new_arena(root, arena: Arena) -> None:
    maps = root['Map1']
    game_map = story.clone(unpack(fields(maps)[str(ARENA_TEMPLATE)]))
    camp = unpack(fields(maps)[str(HUB_TEMPLATE)])
    camp_portal = fields(fields(fields(camp)['portal'])[arena.hub_portal_key])
    put(fields(game_map)['info'], 'reqLevel', REQUIRED_LEVEL)
    set_background(root, game_map, arena.stem, arena.map_id)
    portal = fields(fields(game_map)['portal'])['0']
    put(portal, 'tm', CAMP)
    put(portal, 'tn', camp_portal['pn'])
    life = fields(game_map)['life']
    boss_entries = [entry for entry in fields(life).values() if fields(entry).get('id') == '2100024']
    spot = boss_entries[0]
    put(spot, 'id', str(arena.boss_id))
    put(spot, 'mobTime', RESPAWN_SECONDS)
    life.dynamic[:] = [('0', spot)]
    put(maps, str(arena.map_id), story.pack(game_map))


# --- assembling ------------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    occupied = [str(a.map_id) for a in ARENAS] + [str(CAMP)]
    if any(key in fields(root['Map1']) for key in occupied):
        raise ValueError('Map ids are already used')
    if any(str(k.template_id) in fields(root['Mob']) for k in (*KAGE, SHUKAKU)):
        raise ValueError('Template ids are already used')
    swfs = {}
    for kage in KAGE:
        swfs.update(new_kage(root, kage))
    shukaku_form(root)
    story.add_names(root, 'Mob', {k.template_id: dict(name=k.name) for k in (*KAGE, SHUKAKU)})
    new_camp(root)
    for arena in ARENAS:
        new_arena(root, arena)
        swfs[f'swf/Back/Back_battlefield_{arena.map_id}.swf'] = background_swf(arena.stem, arena.map_id)
    swfs[f'swf/Back/Back_battlefield_{CAMP}.swf'] = background_swf(CAMP_STEM, CAMP)
    story.add_names(root, 'Map', {CAMP: dict(mapName=CAMP_NAME)} | {a.map_id: dict(mapName=a.name) for a in ARENAS})
    add_entrance(root)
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
