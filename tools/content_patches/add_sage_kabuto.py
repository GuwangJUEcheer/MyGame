"""仙人兜 and the four Kage he raises with the Edo Tensei.

  仙人兜 (2100160)       a level-180 world boss standing in 神树之根 (listing entry 23, picture Effect_Wang_23); the numbers are those of
                         【BOSS】药师兜, the art is painted by the image model
  the four Kage          【秽土转生】三代雷影, 四代风影, 二代水影, 二代土影 (2100161-2100164): level 180, their own kit of jutsu and
                         one signature skill each; the server raises them beside him when he notices a player (fake_flash_server: BOSS_SUMMONS)
  the skills             9460-9465, six new ones with effects painted as 4 x 4 effect sheets (SKILLS); 9461 仙人模式 is a buff the server applies
                         (fake_flash_server: KAGE_SHIELD_SKILLS)

The painted sheets (16 poses each) and the panel picture are read from output/imagegen/sage-kabuto/originals.
Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import dataclass

from PIL import Image

import add_five_kage_skills as kage_skills
import add_four_war_zone as zone
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack
from prepare_sage_kabuto_art import ART

LIVE = story.LIVE
MARKER = 'sage-kabuto-and-four-edo-kage-v1'
SHEETS = ART / 'originals'
LEVEL = 180
HOME_MAP = zone.TREE_ROOTS
LISTING_INDEX, LISTING_TIME, PORTRAIT_STEM = '23', '22-30-00', 'wang-sage-kabuto'
LISTING_DROP_TEXT = '一定几率获得180级高级装备、各类礼包、卡片、点券卡、精魄、灵珠、打造石，以及10个元宝袋（共10万元宝）'
LISTING_DESC = '大战中以秽土转生术操纵亡者的药师兜，已经掌握了仙人模式。被他发现的人，会同时面对四位复活的影。'
STAND_OFFSET_FRACTION = 4          # he stands a quarter of the platform right of its middle, away from the white mask 带土


@dataclass(frozen=True)
class Figure:
    template_id: int
    name: str
    stem: str                     # the painted sprite sheet
    source: int                   # the record whose numbers and animation layout are taken
    stats: dict
    kit: tuple                    # his skill rows: (skill, stance, rate)


KABUTO_STATS = dict(maxHP=700_000_000, atk=1_400_000, **{'def': 300_000})
EDO_STATS = dict(maxHP=300_000_000, atk=700_000, **{'def': 150_000})
BASIC_ATTACK = obj(stance='attack1', skill=8000, skillRate=40, level=1, attackAfter=600)
JUTSU_RATE = 12


def jutsu_rows(trio: tuple) -> tuple:
    return tuple((skill, 'attack2', JUTSU_RATE) for skill in trio)


# 9460-9465 are his and the four Kage's own skills; 9402 砂之盾, 9404 尘盾, 9407 雷遁铠 and 9408 溶遁雾 are the 五影's, 9440 and 9448 药师兜's
SNAKE_FLOOD, SAGE_MODE, LIGHTNING_SPEAR, GOLD_DUST_WAVE, BOILING_SURGE, VEIL_OF_DUST = range(9460, 9466)
SAGE_KABUTO = Figure(2100160, '【四战】仙人兜', 'sage-kabuto', 2100117, KABUTO_STATS,
                     (*jutsu_rows(zone.WATER), *jutsu_rows(zone.WIND), (9448, 'attack2', 14), (9440, 'attack2', 10),
                      (SNAKE_FLOOD, 'attack2', 20), (SAGE_MODE, 'attack2', 8)))
EDO_KAGE = (
    Figure(2100161, '【秽土转生】三代雷影', 'edo-third-raikage', 2100083, EDO_STATS,
           (*jutsu_rows(zone.THUNDER), (9407, 'attack2', 10), (LIGHTNING_SPEAR, 'attack2', 22))),
    Figure(2100162, '【秽土转生】四代风影', 'edo-fourth-kazekage', 2100081, EDO_STATS,
           (*jutsu_rows(zone.WIND), (9402, 'attack2', 10), (GOLD_DUST_WAVE, 'attack2', 22))),
    Figure(2100163, '【秽土转生】二代水影', 'edo-second-mizukage', 2100084, EDO_STATS,
           (*jutsu_rows(zone.WATER), (9408, 'attack2', 12), (BOILING_SURGE, 'attack2', 22))),
    Figure(2100164, '【秽土转生】二代土影', 'edo-second-tsuchikage', 2100085, EDO_STATS,
           ((9404, 'attack2', 10), (3120, 'attack2', 15), (VEIL_OF_DUST, 'attack2', 22))),
)
FIGURES = (SAGE_KABUTO, *EDO_KAGE)
SKILLS = (
    kage_skills.KageSkill(SNAKE_FLOOD, 'sage-snake-flood', '仙人·白蛇群', 'attack', 'feet',
                          '仙人模式的兜从地下放出无数白蛇，缠住对手，使其中蛇毒，10秒内每秒损失5%的生命。', debuff=('poison', 5, 10000)),
    kage_skills.KageSkill(SAGE_MODE, 'sage-mode', '仙人模式', 'shield', 'body', '汲取自然能量，20秒内攻击力提高40%。',
                          buff=('add_atk', 40, 20)),
    kage_skills.KageSkill(LIGHTNING_SPEAR, 'lightning-spear', '雷遁·贯手', 'attack', 'body',
                          '裹着雷遁查克拉的贯手刺出，对手被电麻，攻击速度降低30%，持续10秒。', debuff=('reduce_atk_speed', 30, 10000)),
    kage_skills.KageSkill(GOLD_DUST_WAVE, 'gold-dust-wave', '砂金大浪', 'attack', 'body',
                          '金色的砂金化作大浪涌向对手，渗入装备的缝隙，使其防御降低25%，持续10秒。', debuff=('lose_eq_def', 25, 10000)),
    kage_skills.KageSkill(BOILING_SURGE, 'boiling-surge', '沸遁·巨浪', 'attack', 'body',
                          '滚沸的水浪裹着蒸汽扑来，对手被烫得行动迟缓，移动速度降低50%，持续5秒。', debuff=('slow', 50, 5000)),
    kage_skills.KageSkill(VEIL_OF_DUST, 'veil-of-dust', '无影之尘', 'attack', 'feet',
                          '一层细尘覆盖地面，在其中的人查克拉被吞没，10秒内无法使用忍术。', debuff=('lose_mp', 30, 10000)),
)


def stat_record(root, figure: Figure, boss: int = 1):
    """A copy of the record the figure is made from, with its stats and its skills; the art is not touched."""
    record = story.clone(unpack(fields(root['Mob'])[str(figure.source)]))
    info = fields(record)['info']
    for key, value in {**figure.stats, 'level': LEVEL, 'boss': boss, 'firstAttack': 0}.items():
        put(info, key, value)
    put(info, 'skill', obj(**{str(index): row for index, row in enumerate((BASIC_ATTACK, *skill_rows(figure)))}))
    return record


def figure_record(root, figure: Figure, sheets, boss: int = 1, body_height=None):
    record = stat_record(root, figure, boss)
    swfs = zone.sheet_art(record, figure, sheets, body_height)
    put(root['Mob'], str(figure.template_id), story.pack(record))
    return swfs


def skill_rows(figure: Figure) -> list:
    return [obj(stance=stance, skill=skill, skillRate=rate, level=LEVEL, attackAfter=800) for skill, stance, rate in figure.kit]


def stand_and_list(root) -> None:
    """He stands in his map and has a world-boss listing entry."""
    maps, etc = root['Map1'], root['Etc']
    arena = unpack(fields(maps)[str(zone.battlefield.ARENA_TEMPLATE)])
    template = next(e for e in fields(fields(arena)['life']).values() if fields(e).get('type') == 'm')
    home = unpack(fields(maps)[str(HOME_MAP)])
    foothold, left, right, y = zone.widest_platform(home)
    x = (left + right) // 2 + (right - left) // STAND_OFFSET_FRACTION
    entry = story.clone(template)
    for field, value in dict(id=str(SAGE_KABUTO.template_id), x=x, y=y, cy=y, fh=foothold, mobTime=0,
                             rx0=-zone.WORLD_PATROL, rx1=zone.WORLD_PATROL).items():
        put(entry, field, value)
    life = fields(home)['life']
    put(life, str(max(int(key) for key in fields(life)) + 1), entry)
    put(maps, str(HOME_MAP), story.pack(home))
    listing = unpack(fields(etc)['BossWang'])
    boss_table = fields(listing)['boss']
    if LISTING_INDEX in fields(boss_table):
        raise ValueError('The listing index is already used')
    row = story.clone(fields(boss_table)[zone.SOURCE_BOSS_ENTRY])
    for field, value in dict(mobid=SAGE_KABUTO.template_id, mapid=HOME_MAP, x=x, y=y, mobDesc=LISTING_DESC,
                             dropDesc=LISTING_DROP_TEXT, tag=zone.LISTING_TAG, levelDesc='影').items():
        put(row, field, value)
    put(row, 'realSpawnTimes', obj(**{'0': obj(time=LISTING_TIME)}))
    put(boss_table, LISTING_INDEX, row)
    put(etc, 'BossWang', story.pack(listing))


def map_picture(root) -> None:
    effects = unpack(fields(root['Etc'])['effects'])
    pictures = fields(effects)['wangBossPic']
    if LISTING_INDEX in fields(pictures):
        raise ValueError('The picture index is already mapped')
    name = f'Effect_Wang_{LISTING_INDEX}'
    put(pictures, LISTING_INDEX, obj(value=obj(swfName=name, className=name), origin=obj(x=0, y=0)))
    put(root['Etc'], 'effects', story.pack(effects))


def panel_picture(sheets) -> bytes:
    painted = Image.open(sheets / f'{PORTRAIT_STEM}.png').convert('RGBA').resize(zone.PORTRAIT_SIZE, Image.Resampling.LANCZOS)
    return art.single_swf(painted, f'Effect_Wang_{LISTING_INDEX}')


def patch(raw: bytes, manifest: dict, sheets=SHEETS):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    if any(str(figure.template_id) in fields(root['Mob']) for figure in FIGURES):
        raise ValueError('Template ids are already used')
    swfs = zone.add_skills(root, SKILLS, sheets)
    for figure in FIGURES:
        swfs.update(figure_record(root, figure, sheets))
    story.add_names(root, 'Mob', {figure.template_id: dict(name=figure.name) for figure in FIGURES})
    stand_and_list(root)
    map_picture(root)
    swfs[f'swf/Effect/Effect_Wang_{LISTING_INDEX}.swf'] = panel_picture(sheets)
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
