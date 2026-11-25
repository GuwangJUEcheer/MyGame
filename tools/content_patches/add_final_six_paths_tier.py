"""准六道 and 六道: the level-160 set is renamed 准六道, and a final 六道 tier (27 items, level 180, stage 12) is added above it.

  the 27 level-160 items   named (六道) before, now (准六道)
  the 27 level-180 items   (六道), made by 六道仙人 from a 准六道 piece (see FakeFlashSession.SIX_PATHS_UPGRADES). Monsters never drop them.
                           Stage 12 has its own rows in EquipSystem: a base value 100 x the 神 piece's (the 准六道's is 54 x) and extra
                           attributes twice the 准六道's ranges; the fixed addAttr is twice the 准六道 piece's with ignore_def 40.
  the texts                六道仙人's speech, the 升阶灵石 and 升阶灵珠 descriptions and the 精炼锤 text name the new step

The icons are written by repaint_top_tiers.py (recoloured, step 5) and then replaced by the painted ones.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_five_kage_battlefield  # noqa: F401  (puts the shared helpers on the path)
import add_six_paths_gear as set_150
import add_six_paths_stats as stats_160
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'final-six-paths-tier-v1'
QUASI_SUFFIX, FINAL_SUFFIX = '(准六道)', '(六道)'
QUASI_NOTE_OLD, QUASI_NOTE_NEW = '由超影装备在木叶村的六道仙人处升阶而来。', '由准六道装备在木叶村的六道仙人处升阶而来。'
LEVEL, STAGE, PRICE, ID_STEP_FROM_GOD = 180, 12, 400_000, 30
BASE_MULTIPLIER = 100                    # against the 神 (stage 9) base value
EXTRA_MULTIPLIER = 2                     # against the 准六道 (stage 11) extra attribute ranges
ADD_ATTR_MULTIPLIER, IGNORE_DEF = 2, 40
QUASI_STAGE = stats_160.SIX_PATHS_STAGE

SAGE_SPEECH = ('我是六道仙人，在这世上看了很久的战斗。把你的装备带来：神装升超影，超影升准六道，各需15个升阶灵石和20个升阶灵珠；'
               '准六道升六道，需要40个升阶灵石和50个升阶灵珠。')
STONE, BEAD = '16000122', '16000019'
OLD_TAILS = {
    STONE: ('神装升超影、超影升六道，请交给木叶村的六道仙人（每次15个）。', '神装升超影、超影升准六道（每次15个），准六道升六道（每次40个），请交给木叶村的六道仙人。'),
    BEAD: ('神装升超影、超影升六道，请交给木叶村的六道仙人（每次20个）。', '神装升超影、超影升准六道（每次20个），准六道升六道（每次50个），请交给木叶村的六道仙人。'),
}
HAMMER_OLD, HAMMER_NEW = '160级的六道装备20星后', '160级以上的准六道、六道装备20星后'


def item_key(item_id: int) -> str:
    return f'0{item_id}'


def scaled_add_attr(text: str) -> str:
    result = []
    for pair in text.split(';'):
        name, value = pair.split(':')
        result.append(f'{name}:{IGNORE_DEF if name == "ignore_def" else int(value) * ADD_ATTR_MULTIPLIER}')
    return ';'.join(result)


def add_stage_rows(root) -> None:
    equip = unpack(fields(root['Etc'])['EquipSystem'])
    basic, plus = fields(equip)['basic'], fields(equip)['plus']
    twelve = obj()
    for part in stats_160.PARTS:
        row = fields(basic)[part]
        base = fields(fields(row)['stage9'])['attribute']
        put(row, f'stage{STAGE}', stats_160.stage_row(round(base * BASE_MULTIPLIER), stats_160.ENDURE))
        extras = fields(fields(fields(plus)[f'stage{QUASI_STAGE}'])[part])
        put(twelve, part, obj(**{key: stats_160.scaled_entry(entry, EXTRA_MULTIPLIER) for key, entry in extras.items()}))
    put(plus, f'stage{STAGE}', twelve)
    put(root['Etc'], 'EquipSystem', story.pack(equip))


def add_items(root) -> dict[str, str]:
    """Rename the level-160 set and add the level-180 set; returns the swf names of the new icons by item key."""
    zhuang_bei = root['ZhuangBei']
    names = unpack(fields(root['String'])['ZhuangBei'])
    new_names, swf_names = {}, {}
    for god_id in set_150.ICON_OF:
        quasi_id, final_id = god_id + 20, god_id + ID_STEP_FROM_GOD
        if item_key(final_id) in fields(zhuang_bei):
            raise ValueError('Equipment id already used')
        quasi_text = fields(fields(names)[str(quasi_id)])
        if FINAL_SUFFIX not in quasi_text['name']:
            raise ValueError('The level-160 names are not what this patch expects')
        final_text = dict(name=quasi_text['name'], desc=quasi_text['desc'].replace(QUASI_NOTE_OLD, QUASI_NOTE_NEW))
        put(fields(names)[str(quasi_id)], 'name', quasi_text['name'].replace(FINAL_SUFFIX, QUASI_SUFFIX))

        record = story.clone(unpack(fields(zhuang_bei)[item_key(quasi_id)]))
        info = fields(record)['info']
        swf_name = f'ZhuangBei_{item_key(final_id)}_info'
        put(info, 'icon', obj(value=obj(className=f'{swf_name}_icon', swfName=swf_name), origin=obj(x=17, y=17),
                              size=obj(height=34, width=34)))
        put(info, 'reqLevel', LEVEL)
        put(info, 'stage', STAGE)
        put(info, 'price', PRICE)
        put(info, 'addAttr', scaled_add_attr(fields(info)['addAttr']))
        put(zhuang_bei, item_key(final_id), story.pack(record))
        new_names[str(final_id)] = final_text
        swf_names[item_key(final_id)] = swf_name
    put(root['String'], 'ZhuangBei', story.pack(names))
    story.add_names(root, 'ZhuangBei', new_names)
    return swf_names


def say_the_new_step(root) -> None:
    strings = fields(root['String'])
    items = unpack(strings['FuZhuWuPin'])
    for key, (old, new) in OLD_TAILS.items():
        entry = fields(items)[key]
        put(entry, 'desc', fields(entry)['desc'].replace(old, new))
    put(root['String'], 'FuZhuWuPin', story.pack(items))
    special = unpack(strings['TeShuWuPin'])
    hammer = fields(special)[str(stats_160.REFINE_MATERIAL)]
    put(hammer, 'desc', fields(hammer)['desc'].replace(HAMMER_OLD, HAMMER_NEW))
    put(root['String'], 'TeShuWuPin', story.pack(special))
    npcs = unpack(strings['Npc'])
    put(fields(npcs)['00000082'], 'd0', SAGE_SPEECH)
    put(root['String'], 'Npc', story.pack(npcs))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    add_stage_rows(root)
    add_items(root)
    say_the_new_step(root)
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
