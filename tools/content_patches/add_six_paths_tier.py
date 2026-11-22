"""超影 and 六道: the level-150 set is renamed 超影, and a new 六道 tier (27 items, level 160) is added above it.

  the 27 level-150 items   named (六道) before, now (超影); they still drop from monsters of level 145+
  the 27 level-160 items   (六道), one tier above: every stat x1.5 of the 超影 piece, ignore_def 30, price 240000.
                           Monsters never drop them (see GameDataCatalog.drop_candidates_by_kind): a 超影 piece is
                           carried to 六道仙人 in Konoha, who changes it for 15 升阶灵石 and 20 升阶灵珠
                           (FakeFlashSession._send_six_paths_menu)
  六道仙人 (NPC 82)        stands in Konoha between 木叶丸 and 三代火影; his looks are the painted 六道仙人 boss (2100146)

The icons come from three painted sheets (output/imagegen/six-paths-tier, see prepare_six_paths_tier_art.py) when they
exist; until then each is the 超影 icon recoloured to the light palette.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

from PIL import Image, ImageChops, ImageFilter, ImageOps

import add_five_kage_battlefield  # noqa: F401  (puts the shared helpers on the path)
import add_six_paths_gear as set_150
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack
import prepare_six_paths_tier_art as briefs

LIVE = story.LIVE
MARKER = 'six-paths-tier-and-sage-npc-v1'
SHEETS = briefs.ART / 'originals'
OLD_SUFFIX, NEW_SUFFIX = '(六道)', '(超影)'     # the level-150 names; the new level-160 items take over the old one
LEVEL, PRICE, STAT_MULTIPLIER, IGNORE_DEF, ID_STEP = 160, 240_000, 1.5, 30, 10
ICON_SIZE = 34
UPGRADE_NOTE = '由超影装备在木叶村的六道仙人处升阶而来。'

SAGE_NPC = 82
SAGE_BOSS = 2_100_146
KONOHA, NEIGHBOUR_NPC, SAGE_X = 100_000_000, 32, 2_350
SAGE_SPEECH = ('我是六道仙人，在这世上看了很久的战斗。把你的超影装备带来，再备好15个升阶灵石和20个升阶灵珠，'
               '我就能让它变成六道装备。')


def item_key(item_id: int) -> str:
    return f'0{item_id}'


def scaled_attributes(text: str) -> str:
    result = []
    for pair in text.split(';'):
        name, value = pair.split(':')
        result.append(f'{name}:{IGNORE_DEF if name == "ignore_def" else round(int(value) * STAT_MULTIPLIER)}')
    return ';'.join(result)


# --- the icons -----------------------------------------------------------------------------------------

def sheet_icons() -> dict[str, Image.Image]:
    """Cut every icon out of its 3 x 3 sheet (empty when the sheets have not been painted yet)."""
    icons = {}
    for sheet, items in briefs.SHEETS.items():
        if not (SHEETS / f'{sheet}.png').exists():
            return {}
        image = Image.open(SHEETS / f'{sheet}.png').convert('RGBA')
        cell = image.width // 3
        for index, (stem, _) in enumerate(items):
            column, row = index % 3, index // 3
            icons[stem] = image.crop((column * cell, row * cell, (column + 1) * cell, (row + 1) * cell))
    return icons


def provisional_icon(super_shadow_id: int) -> Image.Image:
    """Until the painted icons exist: the 超影 icon in light blue and white with a thin pale-gold rim."""
    old = art.art_from_swf((LIVE / f'swf/ZhuangBei/ZhuangBei_{item_key(super_shadow_id)}_info.swf').read_bytes())
    icon = list(old.values())[0].convert('RGBA')
    grey = ImageOps.autocontrast(ImageOps.grayscale(icon.convert('RGB')))
    light = ImageOps.colorize(grey, black=(96, 122, 160), white=(252, 252, 246), mid=(196, 214, 236))
    result = light.convert('RGBA')
    result.putalpha(icon.getchannel('A'))
    alpha = icon.getchannel('A')
    rim = ImageChops.subtract(alpha.filter(ImageFilter.MaxFilter(3)), alpha).point(lambda value: min(220, value))
    gold = Image.merge('RGBA', (*Image.new('RGB', icon.size, (255, 224, 128)).split(), rim))
    gold.alpha_composite(result)
    return gold


# --- the items ------------------------------------------------------------------------------------------

def add_items(root) -> dict:
    zhuang_bei = root['ZhuangBei']
    names_table = unpack(fields(root['String'])['ZhuangBei'])
    icons = sheet_icons()
    swfs, new_names = {}, {}
    for god_id, stem in set_150.ICON_OF.items():
        super_shadow_id = god_id + ID_STEP
        six_paths_id = super_shadow_id + ID_STEP
        if item_key(six_paths_id) in fields(zhuang_bei):
            raise ValueError('Equipment id already used')
        old_text = fields(fields(names_table)[str(super_shadow_id)])
        if OLD_SUFFIX not in old_text['name']:
            raise ValueError('The level-150 names are not what this patch expects')
        put(fields(names_table)[str(super_shadow_id)], 'name', old_text['name'].replace(OLD_SUFFIX, NEW_SUFFIX))

        record = story.clone(unpack(fields(zhuang_bei)[item_key(super_shadow_id)]))
        info = fields(record)['info']
        swf_name = f'ZhuangBei_{item_key(six_paths_id)}_info'
        put(info, 'icon', obj(value=obj(className=f'{swf_name}_icon', swfName=swf_name), origin=obj(x=17, y=17),
                              size=obj(height=ICON_SIZE, width=ICON_SIZE)))
        put(info, 'reqLevel', LEVEL)
        put(info, 'price', PRICE)
        put(info, 'addAttr', scaled_attributes(fields(info)['addAttr']))
        put(zhuang_bei, item_key(six_paths_id), story.pack(record))

        new_names[str(six_paths_id)] = dict(name=old_text['name'], desc=old_text['desc'] + UPGRADE_NOTE)   # the old (六道) name moves up
        icon = set_150.game_icon(icons[stem]) if stem in icons else provisional_icon(super_shadow_id)
        swfs[f'swf/ZhuangBei/{swf_name}.swf'] = art.single_swf(icon, f'{swf_name}_icon')
    put(root['String'], 'ZhuangBei', story.pack(names_table))
    story.add_names(root, 'ZhuangBei', new_names)
    return swfs


# --- the NPC ----------------------------------------------------------------------------------------------

def add_sage(root) -> None:
    """六道仙人 (NPC 82): the painted boss's stand animation and portrait, in a clone of an existing NPC's record."""
    if str(SAGE_NPC).zfill(8) in fields(root['Npc']):
        raise ValueError('NPC id already used')
    boss = unpack(fields(root['Mob'])[str(SAGE_BOSS)])
    record = story.clone(unpack(fields(root['Npc'])['00000077']))
    put(record, 'stand', story.clone(fields(boss)['stand']))
    put(fields(record)['info'], 'portrait', story.clone(fields(fields(boss)['info'])['portrait']))
    put(root['Npc'], str(SAGE_NPC).zfill(8), story.pack(record))
    story.add_names(root, 'Npc', {str(SAGE_NPC).zfill(8): dict(name='六道仙人', d0=SAGE_SPEECH)})

    konoha = unpack(fields(root['Map1'])[str(KONOHA)])
    life = fields(konoha)['life']
    neighbour = next(entry for entry in fields(life).values()
                     if fields(entry).get('type') == 'n' and fields(entry).get('id') == str(NEIGHBOUR_NPC).zfill(8))
    entry = story.clone(neighbour)
    put(entry, 'id', str(SAGE_NPC).zfill(8))
    put(entry, 'x', SAGE_X)
    put(entry, 'rx0', SAGE_X)
    put(entry, 'rx1', SAGE_X)
    put(life, str(max(int(key) for key in fields(life)) + 1), entry)
    put(root['Map1'], str(KONOHA), story.pack(konoha))


# --- assembling ---------------------------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs = add_items(root)
    add_sage(root)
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
