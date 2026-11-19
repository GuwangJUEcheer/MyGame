"""元宝袋: an item that, picked up from the ground, adds 10000 yuanbao (the paid balance) at once.

It is made like the 金币袋子(满) (item 15015002) but with its own use type, which the server turns into the
yuanbao on pickup (fake_flash_server: YUANBAO_BAG_USE_TYPE). The icon is painted by the image model.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

from PIL import Image, ImageFilter

import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'yuanbao-bag-v1'
ICON_SOURCE = LIVE.parents[1] / 'output/imagegen/yuanbao-bag/originals/yuanbao-bag.png'
TEMPLATE_ITEM, NEW_ITEM, SECTION = '15015002', '15050001', 'TeShuWuPin'
USE_TYPE, YUANBAO_PER_BAG = 'yuanbao_bag', 10_000
ICON_SIZE = 34
OUTLINE = (58, 18, 8, 255)
NAME, DESCRIPTION = '元宝袋', f'捡起后直接获得元宝{YUANBAO_PER_BAG}，元宝就是充值得到的货币，可以在商城里使用。'


def icon_image() -> Image.Image:
    """The painted bag at game-icon size: sharpened, with a one-pixel dark outline so it stays readable."""
    source = Image.open(ICON_SOURCE).convert('RGBA')
    box = source.getchannel('A').point(lambda value: 255 if value >= 40 else 0).getbbox()
    bag = source.crop(box)
    inner = ICON_SIZE - 2
    bag.thumbnail((inner, inner), Image.Resampling.LANCZOS)
    bag = bag.filter(ImageFilter.UnsharpMask(radius=0.7, percent=140, threshold=2))
    canvas = Image.new('RGBA', (ICON_SIZE, ICON_SIZE), (0, 0, 0, 0))
    canvas.alpha_composite(bag, ((ICON_SIZE - bag.width) // 2, ICON_SIZE - 1 - bag.height))
    alpha = canvas.getchannel('A').point(lambda value: 255 if value >= 96 else 0)
    outline_alpha = alpha.filter(ImageFilter.MaxFilter(3))
    outlined = Image.new('RGBA', canvas.size, OUTLINE)
    outlined.putalpha(outline_alpha)
    outlined.alpha_composite(canvas)
    return outlined


def item_record(root):
    record = story.clone(unpack(fields(root[SECTION])[TEMPLATE_ITEM]))
    spec = fields(record)['spec']
    put(spec, 'type', USE_TYPE)
    put(spec, 'params', obj(amount=YUANBAO_PER_BAG))
    swf = f'{SECTION}_{NEW_ITEM}_info'
    info = fields(record)['info']
    put(info, 'icon', obj(value=obj(swfName=swf, className=f'{swf}_icon'), origin=obj(x=17, y=17), size=obj(height=ICON_SIZE, width=ICON_SIZE)))
    put(info, 'useAll', 0)
    put(info, 'price', 0)
    return record


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    if NEW_ITEM in fields(root[SECTION]):
        raise ValueError('The item id is already occupied')
    put(root[SECTION], NEW_ITEM, story.pack(item_record(root)))
    story.add_names(root, SECTION, {NEW_ITEM: dict(name=NAME, desc=DESCRIPTION, detaildesc='')})
    swf = f'{SECTION}_{NEW_ITEM}_info'
    swfs = {f'swf/{SECTION}/{swf}.swf': art.single_swf(icon_image(), f'{swf}_icon')}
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
    print('sha256', manifest['runtimeGameDataSha256'])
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
