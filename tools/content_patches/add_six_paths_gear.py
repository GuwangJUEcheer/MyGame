"""A new top equipment tier: level 150, 六道 (27 items, one more tier above 仙 130 and 神 140).

Each item copies its level-140 counterpart (same slot and class) and moves one tier up: every stat is x1.5 (the step
between the existing tiers), ignore_def 20, stage 10, price 160000. Monsters and bosses of level 145+ drop the highest
tier they can, so these drop from the 四战 monsters, elites and bosses without any other change.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

from PIL import Image, ImageChops, ImageFilter, ImageOps

import add_five_kage_battlefield  # noqa: F401  (puts the shared helpers on the path)
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack
import prepare_six_paths_gear_art as briefs

LIVE = story.LIVE
MARKER = 'six-paths-gear-v1'
SHEETS = briefs.ART / 'originals'
LEVEL, STAGE, PRICE, STAT_MULTIPLIER, IGNORE_DEF = 150, 10, 160_000, 1.5, 20
ID_STEP = 10                       # 1010091 -> 1010101: the next tier's id
TIER_SUFFIX_OLD, TIER_SUFFIX_NEW = '(神)', '(六道)'
ICON_SIZE = 34

# the level-140 item -> the stem of its icon in the sheets
ICON_OF = {
    **{1_010_090 + n: f'weapon-{n}' for n in range(1, 5)}, 1_020_090: 'gloves',
    **{1_030_090 + n: f'clothes-{n}' for n in range(1, 5)}, **{1_040_090 + n: f'headband-{n}' for n in range(1, 5)},
    **{1_050_090 + n: f'belt-{n}' for n in range(1, 5)}, **{1_060_090 + n: f'shoes-{n}' for n in range(1, 5)},
    1_070_090: 'hat', 1_080_090: 'necklace', 1_090_090: 'ring', 1_100_090: 'bracelet', 1_110_090: 'bag', 1_120_090: 'cloak',
}


def item_key(item_id: int) -> str:
    return f'0{item_id}'


def scaled_attributes(text: str) -> str:
    result = []
    for pair in text.split(';'):
        name, value = pair.split(':')
        result.append(f'{name}:{IGNORE_DEF if name == "ignore_def" else round(int(value) * STAT_MULTIPLIER)}')
    return ';'.join(result)


# --- the icons ------------------------------------------------------------------------------------------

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


def game_icon(cell: Image.Image) -> Image.Image:
    """The icon trimmed to its drawing and fitted into the game's 34 x 34 slot."""
    alpha = cell.getchannel('A').point(lambda value: 0 if value < 16 else value)
    cell = cell.copy()
    cell.putalpha(alpha)
    cell = cell.crop(cell.getchannel('A').getbbox())
    cell.thumbnail((ICON_SIZE - 2, ICON_SIZE - 2), Image.Resampling.LANCZOS)
    canvas = Image.new('RGBA', (ICON_SIZE, ICON_SIZE))
    canvas.alpha_composite(cell, ((ICON_SIZE - cell.width) // 2, (ICON_SIZE - cell.height) // 2))
    return canvas


def provisional_icon(old_id: int) -> Image.Image:
    """Until the painted icons exist: the level-140 icon recoloured to pearl white with a faint orange-red rim."""
    old = art.art_from_swf((LIVE / f'swf/ZhuangBei/ZhuangBei_{item_key(old_id)}_info.swf').read_bytes())
    icon = list(old.values())[0].convert('RGBA')
    grey = ImageOps.grayscale(icon.convert('RGB'))
    pearl = ImageOps.colorize(ImageOps.autocontrast(grey), black=(35, 30, 45), white=(250, 246, 238), mid=(190, 190, 205))
    colour = Image.blend(icon.convert('RGB'), pearl, 0.7)
    result = colour.convert('RGBA')
    result.putalpha(icon.getchannel('A'))
    rim = icon.getchannel('A').filter(ImageFilter.MaxFilter(3))
    glow = Image.new('RGBA', icon.size, (255, 120, 60, 0))
    glow.putalpha(ImageChops.subtract(rim, icon.getchannel('A')).point(lambda value: value // 2))
    glow.alpha_composite(result)
    return glow


# --- the items -------------------------------------------------------------------------------------------

def add_items(root) -> dict:
    zhuang_bei = root['ZhuangBei']
    names_table = unpack(fields(root['String'])['ZhuangBei'])
    icons = sheet_icons()
    swfs, new_names = {}, {}
    for old_id, stem in ICON_OF.items():
        new_id = old_id + ID_STEP
        if item_key(new_id) in fields(zhuang_bei):
            raise ValueError('Equipment id already used')
        record = story.clone(unpack(fields(zhuang_bei)[item_key(old_id)]))
        info = fields(record)['info']
        swf_name = f'ZhuangBei_{item_key(new_id)}_info'
        put(info, 'icon', obj(value=obj(className=f'{swf_name}_icon', swfName=swf_name), origin=obj(x=17, y=17),
                              size=obj(height=ICON_SIZE, width=ICON_SIZE)))
        put(info, 'reqLevel', LEVEL)
        put(info, 'stage', STAGE)
        put(info, 'price', PRICE)
        put(info, 'addAttr', scaled_attributes(fields(info)['addAttr']))
        put(zhuang_bei, item_key(new_id), story.pack(record))
        old_text = fields(fields(names_table)[str(old_id)])
        new_names[str(new_id)] = dict(name=old_text['name'].replace(TIER_SUFFIX_OLD, TIER_SUFFIX_NEW), desc=old_text['desc'])
        icon = game_icon(icons[stem]) if stem in icons else provisional_icon(old_id)
        swfs[f'swf/ZhuangBei/{swf_name}.swf'] = art.single_swf(icon, f'{swf_name}_icon')
    story.add_names(root, 'ZhuangBei', new_names)
    return swfs


# --- assembling ---------------------------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    swfs = add_items(fields(node))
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
