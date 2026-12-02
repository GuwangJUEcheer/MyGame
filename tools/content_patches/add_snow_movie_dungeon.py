"""雪姬忍法帖: a four-map dungeon from the first Naruto movie (the Land of Snow), entered through a portal that a 波之国 monster's death may open.

  maps      116010000 雪之国海岸 (a film set on the beach), 116020000 雪原隧道 (the railway tunnel), 116030000 冰雪要塞, 116040000 彩虹冰壁;
            each has four flat parallax layers painted by the image model (sky, far, mid, near; prepare_snow_movie_layers.py), the game's own ground tiles
            and the layout of an existing map; they link one after the other by portals
  monsters  six kinds, level 40-50, each with a jutsu (the 26 elemental jutsu or one of the four new 冰遁): 雪忍·甲兵, 雪忍·炮手, 雪狼, 雪忍·冰刃, 雪忍·封印僧, 热能守卫
  Bosses    狼牙雪崩 (46, 冰遁·狼牙雪崩 and 冰遁·一角白鲸), 鹤翼吹雪 (48), 冬熊 (49), and the last one, 风花怒涛 (50, 冰遁·黑龙暴风雪 and 冰遁·双龙暴风雪)
  jutsu     9529-9532 冰遁·黑龙暴风雪, 冰遁·双龙暴风雪, 冰遁·狼牙雪崩, 冰遁·一角白鲸 (seven painted frames each, generate_snow_jutsu_art.py)
  copy      Etc.FuBen_Hide 30001 lists the four maps; the server (fake_flash_server: SNOW_MOVIE_*) opens the entrance, gives every entry its own instance, doubles
            yuanbao / 柔拳秘籍 / card drops inside, adds 强化灵珠 and gift packs, and ends the run when 风花怒涛 falls

Every figure is a set of poses painted by the model (generate_snow_movie_art.py, generate_snow_movie_poses.py), cut out of their black and made into frames: stand 4,
move 4, jump 1 (Bosses), attack 5, cast 6, hit 2, die 4. Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import random
from dataclasses import dataclass
from pathlib import Path

from PIL import Image

import add_earth_jutsu as earth             # noqa: F401  (the table of 土遁 jutsu the Boss rows draw on)
import add_elemental_jutsu as plan
import add_nine_tails_chaos as bundles
import add_four_war_zone as zone
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
import paint_jutsu_frames as painted
from add_five_kage_skills import KageSkill, skill_record
from build_wood_golem_sheet import cut_out, matched_colour
from patch_tsuchikage_model import fields, obj, put, unpack
from prepare_elemental_jutsu_art import ELEMENT_OF_STEM
from redraw_wood_golem_motion import foot_x

LIVE = story.LIVE
MARKER = 'snow-movie-dungeon-v1'
ART = LIVE.parents[1] / 'output/imagegen/snow-movie'
COPY_ID, REQUIRED_LEVEL, RETURN_MAP = 30_001, 40, 104_010_000


# --- the four new jutsu ---------------------------------------------------------------------

@dataclass(frozen=True)
class SnowJutsu:
    skill_id: int
    stem: str
    name: str
    jutsu: plan.Jutsu
    size: int                  # the picture's longest side, in pixels


SNOW_JUTSU = (
    SnowJutsu(9529, 'black-dragon-blizzard', '冰遁·黑龙暴风雪',
              plan.Jutsu('black-dragon-blizzard', ('stun', None, 2000), '聚起查克拉召唤出一条黑色的暴风雪巨龙，被击中的人被冻住，眩晕2秒。'), 900),
    SnowJutsu(9530, 'twin-dragon-blizzard', '冰遁·双龙暴风雪',
              plan.Jutsu('twin-dragon-blizzard', ('stun', None, 3000), '两条黑色的暴风雪巨龙交叉袭来，被击中的人被冻结，眩晕3秒。'), 900),
    SnowJutsu(9531, 'wolf-avalanche', '冰遁·狼牙雪崩',
              plan.Jutsu('wolf-avalanche', ('slow', 60, 6000), '引发一场雪崩，崩落的积雪化作狼群扑出，被卷中的人移动速度降低60%，持续6秒。'), 760),
    SnowJutsu(9532, 'horned-whale', '冰遁·一角白鲸',
              plan.Jutsu('horned-whale', ('lose_eq_def', 25, 8000), '一块冰化作长着独角的白鲸跃出，被撞中的人防御降低25%，持续8秒。'), 760),
)
ICE_GAIN = '雪忍使用'


def add_snow_jutsu(root) -> dict:
    ELEMENT_OF_STEM.update({entry.stem: 'water' for entry in SNOW_JUTSU})       # ice counts as water: plan.described reads the element from this table
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    swfs, strings = {}, {}
    for entry in SNOW_JUTSU:
        key = f'{entry.skill_id:07d}'
        if key in fields(table):
            raise ValueError('Skill id already used')
        jutsu = entry.jutsu
        skill = KageSkill(entry.skill_id, entry.stem, entry.name, 'attack', 'body', plan.described(0, jutsu).replace('【水遁·', '【冰遁·'), debuff=jutsu.debuff)
        frames, origin = painted.frames_of(jutsu, entry.size)
        cuts = [painted.cut_to_picture(frame, origin) for frame in frames]
        bundle = f'Skill_000_skill_{key}_hit_0'
        record = skill_record(skill, root, bundle, len(frames), origin)
        hit = fields(fields(record)['hit'])['0']
        for frame, (_, frame_origin), delay in zip(fields(hit).values(), cuts, painted.FRAME_DELAYS):
            put(frame, 'delay', delay)
            put(frame, 'origin', obj(x=frame_origin[0], y=frame_origin[1]))
        put(table, key, record)
        swfs[f'swf/Skill/{bundle}.swf'] = bundles.compile_swf(bundle, bundles.distinct_pictures({f'{bundle}_{i}': cut for i, (cut, _) in enumerate(cuts)}))
        swfs[f'swf/Skill/Skill_000_skill_{key}.swf'] = art.single_swf(plan.shields.icon_image(frames[painted.ORDER.index(painted.PEAK_STAGE)]), f'Skill_000_skill_{key}_icon')
        strings[key] = dict(name=entry.name, desc=f'效果说明：{skill.text}', buffDesc=skill.text, gain=ICE_GAIN)
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', strings)
    return swfs


# --- the monsters ---------------------------------------------------------------------------

@dataclass(frozen=True)
class Figure:
    template_id: int
    name: str
    stem: str                  # the picture set: originals/<stem>.png and poses/<stem>-<pose>.png
    level: int
    height: int                # the standing figure's height in pixels
    jutsu: tuple[int, ...]
    boss: bool = False
    speed: int = 80
    stats: tuple = ()          # a Boss's own (maxHP, atk, def, exp)


# elemental jutsu: 9509 水喇叭, 9511 风之镰, 9516 蛇雷, 9515 雷兽追牙, 9510 爆水冲波, 9506 烈火爪, 9507 水碰波, 9513 旋风, 9512 大突破, 9523 土流壁, 9525 地割, 9526 岩雨
MOBS = (
    Figure(1_000_110, '雪忍·甲兵', 'mob_armour_ninja', 40, 118, (9509,)),
    Figure(1_000_111, '雪忍·炮手', 'mob_launcher_ninja', 42, 124, (9516,)),
    Figure(1_000_112, '雪狼', 'mob_snow_wolf', 43, 96, (9515,), speed=120),
    Figure(1_000_113, '雪忍·冰刃', 'mob_ice_blade', 45, 118, (9511,), speed=100),
    Figure(1_000_114, '雪忍·封印僧', 'mob_seal_priest', 47, 124, (9510, 9507)),
    Figure(1_000_115, '热能守卫', 'mob_heat_machine', 50, 112, (9506,)),
)
BOSSES = (
    Figure(2_100_210, '【BOSS】狼牙雪崩', 'boss_nadare_roga', 46, 175, (9531, 9532), True, 140, (900_000, 3_400, 240, 50_000)),
    Figure(2_100_211, '【BOSS】鹤翼吹雪', 'boss_fubuki', 48, 170, (9511, 9513, 9507), True, 140, (1_100_000, 3_500, 250, 60_000)),
    Figure(2_100_212, '【BOSS】冬熊', 'boss_mizore', 49, 225, (9523, 9526, 9525), True, 120, (1_500_000, 3_800, 260, 80_000)),
    Figure(2_100_213, '【BOSS】风花怒涛', 'boss_doto', 50, 220, (9529, 9530, 9512), True, 140, (3_500_000, 4_200, 270, 200_000)),
)
MOB_SOURCE, BOSS_SOURCE = 1_000_046, 2_100_023        # the records whose animation sets the new ones take over
JUTSU_RATE, BASIC_HIT, BASIC_RATE = 14, 8000, 100

# animation -> (poses of its frames, the length of each frame in ms)
CLIPS = {
    'stand': (('stand', 'stand', 'stand', 'stand'), (250, 200, 250, 200)),
    'move': (('walk_a', 'stand', 'walk_b', 'stand'), (120, 90, 120, 90)),
    'jump': (('stand',), (100,)),
    'attack1': (('attack_wind', 'attack_wind', 'attack_strike', 'attack_strike', 'stand'), (140, 100, 90, 110, 100)),
    'hit1': (('hit', 'hit'), (150, 150)),
    'die1': (('die_stagger', 'die_stagger', 'die_fall', 'die_fall'), (150, 150, 200, 350)),
}
CAST_MOB = (('stand', 'cast', 'cast', 'cast', 'cast', 'stand'), (120, 130, 130, 160, 160, 120))
CAST_BOSS = (('stand', 'cast', 'cast', 'cast_b', 'cast_b', 'stand'), (120, 130, 130, 160, 160, 120))
BOB = (0, 2, 3, 2)           # the standing figure rises and sinks a little


def stats_of(figure: Figure) -> dict:
    if figure.boss:
        hp, attack, defence, exp = figure.stats
        return dict(maxHP=hp, atk=attack, exp=exp, eva=1_000 + 4 * figure.level, boss=1, firstAttack=1, speed=figure.speed, level=figure.level, **{'def': defence})
    level = figure.level
    return dict(maxHP=380 * level, atk=28 * level, exp=11 * level, eva=13 * level, boss=0, firstAttack=1, speed=figure.speed, level=level, **{'def': 6 * level})


def poses_of(figure: Figure) -> dict[str, tuple[Image.Image, tuple[int, int]]]:
    """Every painted pose cut out of its black, in the standing pose's colours, scaled so the standing figure is `height` tall; with its foot point."""
    files = {'stand': ART / f'originals/{figure.stem}.png'}
    for path in sorted((ART / 'poses').glob(f'{figure.stem}-*.png')):
        files[path.stem.split('-', 1)[1]] = path
    cut = {pose: cut_out(path) for pose, path in files.items()}
    scale = figure.height / cut['stand'].height
    poses = {}
    for pose, picture in cut.items():
        if pose != 'stand':
            picture = matched_colour(picture, cut['stand'])
        picture = picture.resize((max(1, round(picture.width * scale)), max(1, round(picture.height * scale))), Image.Resampling.LANCZOS)
        poses[pose] = (picture, (foot_x(picture), picture.height))
    return poses


def sized_frames(frames, delays: tuple[int, ...]):
    """The animation's frame list made as long as `delays`: copies of its first frame, each with its length."""
    first = story.clone(fields(frames)[sorted(fields(frames), key=int)[0]])
    result = {}
    for index, delay in enumerate(delays):
        record = story.clone(first)
        put(record, 'delay', delay)
        result[str(index)] = record
    return obj(**result)


def dress(record, figure: Figure) -> dict[str, bytes]:
    """The monster record's animations and portrait rebuilt from the figure's poses; returns the swfs."""
    poses = poses_of(figure)
    pictures = {pose: picture for pose, (picture, _) in poses.items()}
    cast = CAST_BOSS if figure.boss else CAST_MOB
    clips = {**CLIPS, 'attack2': cast}
    if not figure.boss:
        clips.pop('jump')
    bundle, made = f'Mob_{figure.template_id}', {}
    for animation, (clip, delays) in clips.items():
        if animation not in fields(record):
            put(record, animation, story.clone(fields(record)['attack1']))
        frames = sized_frames(fields(record)[animation], delays)
        source = []
        for position, pose in enumerate(clip):
            foot_x_value, foot_y = poses[pose][1]
            lift = BOB[position] if animation == 'stand' else 0
            source.append((pose, {'x': foot_x_value, 'y': foot_y + lift}))
        rebuilt, new = bundles.rebuild_animation(fields(frames), animation, source, pictures, 1.0, bundle, len(made))
        put(record, animation, rebuilt)
        made.update(new)
    portrait_name = f'{bundle}_info_portrait'
    portrait = pictures['stand'].copy()
    portrait.thumbnail((60, 60), Image.Resampling.LANCZOS)
    canvas = Image.new('RGBA', (62, 62))
    canvas.alpha_composite(portrait, ((62 - portrait.width) // 2, 61 - portrait.height))
    put(fields(record)['info'], 'portrait', obj(value=obj(swfName=portrait_name, className=portrait_name), origin=obj(x=31, y=31)))
    return {f'swf/Mob/{bundle}.swf': bundles.compile_swf(bundle, made),
            f'swf/Mob/{portrait_name}.swf': bundles.compile_swf(portrait_name, {portrait_name: canvas})}


def add_monster(root, figure: Figure) -> dict[str, bytes]:
    mobs = root['Mob']
    if str(figure.template_id) in fields(mobs):
        raise ValueError('Monster id already used')
    record = story.clone(unpack(fields(mobs)[str(BOSS_SOURCE if figure.boss else MOB_SOURCE)]))
    info = fields(record)['info']
    for key, value in stats_of(figure).items():
        put(info, key, value)
    put(info, 'bianyi', obj())
    rows = {'0': obj(stance='attack1', skill=BASIC_HIT, skillRate=BASIC_RATE, level=1, attackAfter=600)}
    for index, skill_id in enumerate(figure.jutsu, start=1):
        rows[str(index)] = obj(stance='attack2', skill=skill_id, skillRate=JUTSU_RATE, level=figure.level, attackAfter=700)
    put(info, 'skill', obj(**rows))
    swfs = dress(record, figure)
    put(mobs, str(figure.template_id), story.pack(record))
    return swfs


# --- the maps -------------------------------------------------------------------------------

@dataclass(frozen=True)
class SnowMap:
    map_id: int
    name: str
    stem: str                  # the Back set: Back_<stem>_back_<0 sky, 1 far, 2 mid, 3 near>
    art: str                   # ready/<art>-<layer>.png
    template: int              # the existing map whose layout, ground tiles and monster spots it takes
    mobs: tuple[tuple[int, int], ...]       # (monster, how many spots)
    bosses: tuple[int, ...]


MAPS = (
    SnowMap(116_010_000, '雪之国海岸', 'snow-coast', 'map1_coast', 101_030_000, ((1_000_110, 8), (1_000_111, 6), (1_000_112, 8)), ()),
    SnowMap(116_020_000, '雪原隧道', 'snow-tunnel', 'map2_tunnel', 115_170_000, ((1_000_112, 6), (1_000_111, 6), (1_000_113, 8)), (2_100_210,)),
    SnowMap(116_030_000, '冰雪要塞', 'snow-fortress', 'map3_fortress', 108_020_000,
            ((1_000_110, 4), (1_000_113, 6), (1_000_114, 8), (1_000_115, 6)), (2_100_211, 2_100_212)),
    SnowMap(116_040_000, '彩虹冰壁', 'snow-icewall', 'map4_ice_wall', 113_040_000, ((1_000_114, 3), (1_000_115, 3)), (2_100_213,)),
)
# where a layer's bottom edge stands relative to the map's main floor (px below it): the ground tiles hide the rest
LAYER_BOTTOM = {'sky': None, 'far': 30, 'mid': 12, 'near': 70}
LAYER_PARALLAX = {'sky': 0, 'far': -8, 'mid': -14, 'near': -20}
LAYER_ORDER = ('sky', 'far', 'mid', 'near')
SKY_OVER = 200                 # the sky reaches this far above the top of the map's view


def main_floor_y(game_map) -> int:
    return zone.widest_platform(game_map)[3]


def back_layers(root, snow: SnowMap, game_map) -> dict[str, bytes]:
    """The four layers of the map's background: their Back swfs, the Back record and the map's own `back` entries."""
    info = fields(fields(game_map)['info'])
    view_bottom, view_top = info['VRBottom'], info['VRTop']
    floor = main_floor_y(game_map)
    swfs, records, entries = {}, {}, {}
    for number, layer in enumerate(LAYER_ORDER):
        picture = Image.open(ART / f'ready/{snow.art}-{layer}.png').convert('RGBA')
        if layer == 'sky':
            picture = picture.resize((picture.width, view_bottom - view_top + SKY_OVER), Image.Resampling.LANCZOS)
        name = f'Back_{snow.stem}_back_{number}'
        swfs[f'swf/Back/{name}.swf'] = art.single_swf(picture, name, opaque=layer == 'sky')
        half_height = picture.height // 2
        records[str(number)] = obj(z=0, value=obj(swfName=name, className=name), origin=obj(x=picture.width // 2, y=half_height))
        bottom = view_bottom if LAYER_BOTTOM[layer] is None else floor + LAYER_BOTTOM[layer]
        entries[str(number)] = obj(a=255, cx=0, rx=LAYER_PARALLAX[layer], type=1, cy=0, ry=0, bS=snow.stem, no=number,
                                   y=bottom - view_bottom - half_height, front=0, x=0, f=0)
    put(root['Back'], snow.stem, story.pack(obj(back=obj(**records))))
    put(game_map, 'back', obj(**entries))
    return swfs


def link_portals(maps_root, built: dict) -> None:
    """Each map's way back (its entry portal) and way on (a new portal at the right end of its widest floor)."""
    ids = [snow.map_id for snow in MAPS]
    for position, snow in enumerate(MAPS):
        game_map = built[snow.map_id]
        portals = fields(game_map)['portal']
        entry = next(p for p in fields(portals).values() if fields(p).get('pn') in {'west00', 'east00'})
        previous = RETURN_MAP if position == 0 else ids[position - 1]
        put(entry, 'tm', previous)
        put(entry, 'tn', 'sp' if position == 0 else 'east00')
        if position + 1 < len(MAPS):
            _, left, right, y = zone.widest_platform(game_map)
            forward = story.clone(entry)
            for field, value in dict(pn='east00', tm=ids[position + 1], tn=fields(next(iter(fields(fields(built[ids[position + 1]])['portal']).values()))).get('pn', 'west00'),
                                     x=right - 90, y=y - 17).items():
                put(forward, field, value)
            put(portals, str(max(int(k) for k in fields(portals)) + 1), forward)


def populate(root, snow: SnowMap, game_map) -> None:
    """The map's monster spots now hold this map's monsters in turn (its own monsters, NPCs and Bosses are dropped), then the Bosses stand on the far platforms."""
    mobs = root['Mob']
    life = fields(game_map)['life']
    spots = []
    for entry in fields(life).values():
        if fields(entry).get('type') != 'm':
            continue
        record = unpack(fields(mobs)[str(fields(entry)['id'])])
        if not fields(fields(record)['info']).get('boss'):
            spots.append(entry)
    wanted = sum(count for _, count in snow.mobs)
    spots.sort(key=lambda entry: fields(entry)['x'])
    chosen = [spots[round(index * (len(spots) - 1) / max(1, wanted - 1))] for index in range(min(wanted, len(spots)))]
    pool = [template for template, count in snow.mobs for _ in range(count)]
    random.Random(snow.map_id).shuffle(pool)
    kept = []
    for entry, template in zip(chosen, pool):
        put(entry, 'id', str(template))
        kept.append(entry)
    if snow.bosses:
        template_entry = chosen[0]
        platforms = sorted(zone.level_platforms(game_map), key=lambda platform: platform[2], reverse=True)
        for number, boss in enumerate(snow.bosses):
            foothold, left, right, y = platforms[number % len(platforms)]
            entry = story.clone(template_entry)
            x = max(left + 60, right - 220 - 380 * number)
            for field, value in dict(id=str(boss), x=x, y=y, cy=y, fh=foothold, mobTime=0, rx0=-260, rx1=260).items():
                put(entry, field, value)
            kept.append(entry)
    life.dynamic[:] = [(str(index), entry) for index, entry in enumerate(kept)]


def add_maps(root) -> dict[str, bytes]:
    maps = root['Map1']
    swfs, built = {}, {}
    for snow in MAPS:
        if str(snow.map_id) in fields(maps):
            raise ValueError('Map id already used')
        game_map = story.clone(unpack(fields(maps)[str(snow.template)]))
        info = fields(game_map)['info']
        put(info, 'reqLevel', REQUIRED_LEVEL)
        put(info, 'returnMap', RETURN_MAP)
        swfs.update(back_layers(root, snow, game_map))
        populate(root, snow, game_map)
        built[snow.map_id] = game_map
    link_portals(maps, built)
    for snow in MAPS:
        put(maps, str(snow.map_id), story.pack(built[snow.map_id]))
    story.add_names(root, 'Map', {snow.map_id: dict(mapName=snow.name) for snow in MAPS})
    return swfs


# --- the copy -------------------------------------------------------------------------------

def add_copy(root) -> None:
    """Etc.FuBen_Hide 30001: the server reads its maps, level and way back (type 104 = the snow dungeon)."""
    etc = root['Etc']
    table = unpack(fields(etc)['FuBen_Hide'])
    if str(COPY_ID) in fields(table):
        raise ValueError('Copy id already used')
    strings = obj(beginCopyMessage='击败沿途的雪忍，穿过隧道和要塞，在彩虹冰壁打倒风花怒涛！', finishCopyMessage='恭喜通关雪姬忍法帖！')
    put(table, str(COPY_ID), obj(name='雪姬忍法帖', desc='', prizeDesc='', reqLevel=str(REQUIRED_LEVEL), teamType='2', enter=obj(free=0, freeVip=0, needItemId=0),
                                 prize=obj(), stars=3.5, maps=obj(**{str(index): obj(mapid=float(snow.map_id), isFinishMap=int(index == len(MAPS) - 1))
                                                                      for index, snow in enumerate(MAPS)}),
                                 type=104, returnMap=RETURN_MAP, string=strings, id=COPY_ID))
    put(etc, 'FuBen_Hide', story.pack(table))


# --- assembling -----------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs = add_snow_jutsu(root)
    for figure in (*MOBS, *BOSSES):
        swfs.update(add_monster(root, figure))
    story.add_names(root, 'Mob', {figure.template_id: dict(name=figure.name) for figure in (*MOBS, *BOSSES)})
    swfs.update(add_maps(root))
    add_copy(root)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swfs


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs', round(sum(map(len, swfs.values())) / 1e6), 'MB')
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
