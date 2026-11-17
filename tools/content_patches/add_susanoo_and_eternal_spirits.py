"""Give 须佐二阶 / 完全体须佐 / 永恒万花筒 their own spirits, two of them brand new.

  须佐一阶    傀儡精魄   (unchanged)
  须佐二阶    狂蛇精魄   (moved here from 永恒万花筒)
  完全体须佐  地怨虞精魄 (new, from the 火之寺 monsters)
  永恒万花筒  岩甲精魄   (new, from the 土之国 monsters)

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct
import zlib

from PIL import Image

import build_fire_temple_gameplay as story
from gen_gear_icons import LOSSLESS2, encode_bitmap, write_tags
from patch_tsuchikage_model import fields, obj, put, read_swf, unpack
from prepare_fire_temple import ART

LIVE = story.LIVE
MARKER = 'susanoo-and-eternal-kaleidoscope-own-spirits-v1'

TEMPLATE_ITEM_ID = 15022006
KUILEI, KUANGSHE = 15022006, 15022008
NEW_SPIRITS = {
    15022013: dict(name='地怨虞精魄', source='地怨虞', stage='完全体须佐能乎', icon='spirit-diyuanyu'),
    15022014: dict(name='岩甲精魄', source='岩甲土蛊', stage='永恒万花筒', icon='spirit-yanjia'),
}
# stage number -> (spirit item, mob that drops it, map to hunt in)
STAGE_SPIRITS = {
    7: (KUANGSHE, 1000032, 108040000),
    8: (15022013, 1000058, 114040000),
    10: (15022014, 1000049, 113010000),
}
REWORDED_DESCRIPTIONS = {
    KUILEI: '击杀傀儡人偶有几率获得，使用后可以提升写轮眼-须佐之男一阶段的实力',
    KUANGSHE: '击杀剧毒狂蛇有几率获得，使用后可以提升写轮眼-须佐之男二阶段的实力',
}
ICON_SIZE = (34, 34)
BITMAP_TAGS = (6, 20, 21, 35, 36)


def read_node(value):
    return unpack(value) if isinstance(value, (bytes, bytearray)) else value


def write_node(template_value, node):
    return story.pack(node) if isinstance(template_value, (bytes, bytearray)) else node


def add_items(root) -> None:
    items = root['TeShuWuPin']
    template = fields(items)[str(TEMPLATE_ITEM_ID)]
    for item_id in NEW_SPIRITS:
        record = story.clone(read_node(template))
        icon = fields(fields(fields(record)['info'])['icon'])['value']
        put(icon, 'className', f'TeShuWuPin_{item_id}_info_icon')
        put(icon, 'swfName', f'TeShuWuPin_{item_id}_info')
        put(items, str(item_id), write_node(template, record))


def describe(spirit: dict) -> str:
    return f"击杀{spirit['source']}有几率获得，使用后可以提升写轮眼-{spirit['stage']}的实力"


def add_names(root) -> None:
    strings = root['String']
    template = fields(strings)['TeShuWuPin']
    names = read_node(template)
    for item_id, spirit in NEW_SPIRITS.items():
        put(names, str(item_id), obj(desc=describe(spirit), detaildesc=f"击杀{spirit['source']}有几率获得",
                                     name=spirit['name']))
    for item_id, description in REWORDED_DESCRIPTIONS.items():
        put(fields(names)[str(item_id)], 'desc', description)
    put(strings, 'TeShuWuPin', write_node(template, names))


def assign_stage_spirits(root) -> None:
    config = unpack(fields(root['Etc'])['XieLunYan'])
    for stage, (item_id, mob_id, map_id) in STAGE_SPIRITS.items():
        level_up = fields(fields(config)[f'stage{stage}'])['levelUp']
        for key, value in dict(itemId=item_id, mobid=mob_id, mapid=map_id).items():
            put(level_up, key, value)
    put(root['Etc'], 'XieLunYan', story.pack(config))


def fit_icon(stem: str) -> Image.Image:
    image = Image.open(ART / 'originals' / f'{stem}.png').convert('RGBA')
    return image.crop(image.getchannel('A').getbbox()).resize(ICON_SIZE, Image.Resampling.LANCZOS)


def build_icon_swf(template: bytes, item_id: int, stem: str) -> bytes:
    header, tags = read_swf(template)
    bitmap_tags = [payload for code, payload in tags if code in BITMAP_TAGS]
    if len(bitmap_tags) != 1:
        raise ValueError('Expected the original single-bitmap spirit icon')
    bitmap_id = struct.unpack_from('<H', bitmap_tags[0])[0]
    rebuilt = [(LOSSLESS2, encode_bitmap(LOSSLESS2, bitmap_id, fit_icon(stem))) if code in BITMAP_TAGS else (code, payload)
               for code, payload in tags]
    body = write_tags(header, rebuilt).replace(str(TEMPLATE_ITEM_ID).encode(), str(item_id).encode())
    return b'CWS' + template[3:4] + struct.pack('<I', len(body) + 8) + zlib.compress(body, 9)


def install_icons() -> None:
    template = (LIVE / f'swf/TeShuWuPin/TeShuWuPin_{TEMPLATE_ITEM_ID}_info.swf').read_bytes()
    for item_id, spirit in NEW_SPIRITS.items():
        (LIVE / f'swf/TeShuWuPin/TeShuWuPin_{item_id}_info.swf').write_bytes(
            build_icon_swf(template, item_id, spirit['icon']))


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    if any(str(item_id) in fields(root['TeShuWuPin']) for item_id in NEW_SPIRITS):
        raise ValueError('New spirit ids are already occupied')
    for step in (add_items, add_names, assign_stage_spirits):
        step(root)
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
    install_icons()
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
