"""The stats of 超影 (stage 10) and 六道 (stage 11) equipment: base values, ten extra attributes and the stars up to 25.

The 超影 items were added without a row for their stage in EquipSystem.basic and .plus, so they had a base value of 1, a
durability of 100 and no extra attributes. This adds the rows for both stages:

  basic.<part>.stage10    1.5 x the 神 (stage 9) base value (超影), durability 460
  basic.<part>.stage11    54 x the 神 base value (六道): 99,630 attack on a weapon, so the 20-star bonus alone is ~4.5 million
  plus.<part>.stage10     the 神 extra attributes x1.5
  plus.<part>.stage11     TEN extra attributes: 3 x attack (30,000-300,000), 3 x critical (300-3,000), defence, maximum
                          life, evasion and maximum chakra, all in the tens of thousands up to millions
  strength.level12-25     stars 12-20 (a 强化灵珠 stack and 4 升阶灵珠, 30%) and the refining stars 21-25 (one 精炼锤, 30%);
                          every star adds 4.65 x the base value, as in the 11-star rule

and makes the 27 六道 items stage 11 with fixed addAttr ten times the 超影 piece's. Stars above 10 and the refining to 25
are only for equipment of level 160 and up (see FakeFlashSession.HIGH_STAR_MIN_LEVEL and the client patch
patch_high_star_client.py).

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_five_kage_battlefield  # noqa: F401  (puts the shared helpers on the path)
import add_six_paths_gear as set_150
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'six-paths-stats-v1'
SUPER_SHADOW_STAGE, SIX_PATHS_STAGE = 10, 11
BASE_MULTIPLIER = {SUPER_SHADOW_STAGE: 1.5, SIX_PATHS_STAGE: 54}
ENDURE = 460
EXTRA_MULTIPLIER = 1.5                   # the 超影 extra attributes against the 神's
ADD_ATTR_MULTIPLIER, IGNORE_DEF = 10, 30  # the 六道 fixed addAttr against the 超影's
PARTS = tuple(f'Equip{letter}' for letter in 'ABCDEFGHIJKL') + ('EquipS1',)

# the ten extra attributes of a 六道 piece: (attribute, lowest, highest)
SIX_PATHS_EXTRAS = (
    ('atk', 30_000, 120_000), ('bsk', 300, 1_200), ('atk', 100_000, 300_000), ('bsk', 1_000, 3_000),
    ('def', 30_000, 120_000), ('maxhp', 300_000, 1_200_000), ('avd', 1_000, 4_000), ('maxmp', 100_000, 400_000),
    ('atk', 50_000, 200_000), ('bsk', 500, 2_000),
)

STAR_BASELINE_STAGE = 11                 # the level whose addRatio the high stars build on
MIN_LEVEL = 160
STRENGTH_TO_20_COST = (16_000_016, 180, 15)      # 强化灵珠: 180 at the 12th star, 15 more for each star after
STAGE_MATERIAL = (16_000_019, 4)                 # 升阶灵珠 for every strengthening star
REFINE_MATERIAL, SUCCESS_PERCENT = 15_028_002, 30  # 精炼锤, for the stars 21-25
LAST_STAR = 25
HAMMER_TEXT = ('双击打开精炼面板：可将紫色及以上品质的10星装备精炼到11星；160级的六道装备20星后可继续精炼到25星。'
               '星级精炼每次消耗1个精炼锤；也可用于精炼附加属性。')
SIX_PATHS_NOTE = '可强化到20星，之后用精炼锤精炼到25星，附加属性10条。'


def stage_row(attribute: int, endure: int):
    return obj(attribute=attribute, endure=endure)


def add_basic(equip) -> None:
    basic = fields(equip)['basic']
    for part in PARTS:
        row = fields(basic)[part]
        base = fields(fields(row)['stage9'])['attribute']
        for stage, multiplier in BASE_MULTIPLIER.items():
            put(row, f'stage{stage}', stage_row(round(base * multiplier), ENDURE))


def scaled_entry(entry, multiplier: float):
    values = fields(entry)
    return obj(type=values['type'], valueFrom=round(values['valueFrom'] * multiplier), valueTo=round(values['valueTo'] * multiplier))


def add_plus(equip) -> None:
    plus = fields(equip)['plus']
    nine, ten, eleven = fields(plus)['stage9'], obj(), obj()
    for part in PARTS:
        extras = fields(fields(nine)[part])
        put(ten, part, obj(**{key: scaled_entry(entry, EXTRA_MULTIPLIER) for key, entry in extras.items()}))
        put(eleven, part, obj(**{str(index): obj(type=name, valueFrom=low, valueTo=high)
                                 for index, (name, low, high) in enumerate(SIX_PATHS_EXTRAS)}))
    put(plus, f'stage{SUPER_SHADOW_STAGE}', ten)
    put(plus, f'stage{SIX_PATHS_STAGE}', eleven)


def star_row(baseline, star: int):
    row = story.clone(baseline)
    ratio = fields(baseline)['addRatio']
    put(row, 'addRatio', (100 + ratio) * (star - 10) - 100)
    put(row, 'minEquipLevel', MIN_LEVEL)
    if star <= 20:
        item_id, first, step = STRENGTH_TO_20_COST
        put(row, 'needItemId', item_id)
        put(row, 'needItemCnt', first + (star - 12) * step)
        put(row, 'prob', SUCCESS_PERCENT)
        put(row, 'stageItemId', STAGE_MATERIAL[0])
        put(row, 'stageItemCnt', STAGE_MATERIAL[1])
    else:
        put(row, 'needItemId', REFINE_MATERIAL)
        put(row, 'needItemCnt', 1)
        put(row, 'prob', SUCCESS_PERCENT)
    return row


def add_stars(equip) -> None:
    strength = fields(equip)['strength']
    baseline = fields(strength)[f'level{STAR_BASELINE_STAGE}']
    if 'level12' in fields(strength):
        raise ValueError('The high stars are already configured')
    for star in range(12, LAST_STAR + 1):
        put(strength, f'level{star}', star_row(baseline, star))


def scaled_add_attr(text: str) -> str:
    result = []
    for pair in text.split(';'):
        name, value = pair.split(':')
        result.append(f'{name}:{IGNORE_DEF if name == "ignore_def" else int(value) * ADD_ATTR_MULTIPLIER}')
    return ';'.join(result)


def restate_six_paths_items(root) -> None:
    """The 27 level-160 items: stage 11 and an addAttr ten times the 超影 piece's."""
    zhuang_bei = root['ZhuangBei']
    names = unpack(fields(root['String'])['ZhuangBei'])
    for god_id in set_150.ICON_OF:
        shadow_id, six_paths_id = god_id + 10, god_id + 20
        shadow = fields(fields(unpack(fields(zhuang_bei)[f'0{shadow_id}']))['info'])
        record = unpack(fields(zhuang_bei)[f'0{six_paths_id}'])
        info = fields(record)['info']
        put(info, 'stage', SIX_PATHS_STAGE)
        put(info, 'addAttr', scaled_add_attr(shadow['addAttr']))
        put(zhuang_bei, f'0{six_paths_id}', story.pack(record))
        text = fields(fields(names)[str(six_paths_id)])
        put(fields(names)[str(six_paths_id)], 'desc', text['desc'] + SIX_PATHS_NOTE)
    put(root['String'], 'ZhuangBei', story.pack(names))


def patch_hammer_text(root) -> None:
    special = unpack(fields(root['String'])['TeShuWuPin'])
    put(fields(special)[str(REFINE_MATERIAL)], 'desc', HAMMER_TEXT)
    put(root['String'], 'TeShuWuPin', story.pack(special))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    equip = unpack(fields(root['Etc'])['EquipSystem'])
    add_basic(equip)
    add_plus(equip)
    add_stars(equip)
    put(root['Etc'], 'EquipSystem', story.pack(equip))
    restate_six_paths_items(root)
    patch_hammer_text(root)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'])
    if not apply:
        print('validated; use --apply to write')
        return
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
