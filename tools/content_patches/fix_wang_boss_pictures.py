"""Repair the world-Boss panel pictures after 角都 and 飞段 joined the list.

The panel looks pictures up by list index (Etc.effects.wangBossPic), so inserting
two Bosses after 迪达拉 shifted every later picture onto the wrong Boss. This
re-keys the pictures by Boss and adds painted ones for the two new entries.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct
import zlib

from PIL import Image

import add_fire_temple_world_bosses as listing
import build_fire_temple_gameplay as story
from gen_gear_icons import JPEG3, LOSSLESS2, encode_bitmap, write_tags
from patch_tsuchikage_model import fields, obj, put, read_swf, unpack
from prepare_fire_temple import ART

LIVE = story.LIVE
MARKER = 'fire-temple-kakuzu-hidan-world-boss-panel-pictures-v1'
BITMAP_TAGS = (6, 20, 21, JPEG3, LOSSLESS2)
PANEL_SIZE = (174, 116)
TEMPLATE_PICTURE = 'Effect_Wang_10'
NEW_PICTURES = {2100025: ('Effect_Wang_12', 'wang-kakuzu'), 2100026: ('Effect_Wang_13', 'wang-hidan')}


def fit_to_panel(stem: str) -> Image.Image:
    image = Image.open(ART / 'originals' / f'{stem}.png').convert('RGBA')
    width, height = PANEL_SIZE
    crop_height = round(image.width * height / width)
    top = (image.height - crop_height) // 2
    return image.crop((0, top, image.width, top + crop_height)).resize(PANEL_SIZE, Image.Resampling.LANCZOS)


def build_picture_swf(template: bytes, name: str, stem: str) -> bytes:
    header, tags = read_swf(template)
    bitmap_tags = [payload for code, payload in tags if code in BITMAP_TAGS]
    if len(bitmap_tags) != 1:
        raise ValueError('Expected the original single-bitmap Wang panel picture')
    bitmap_id = struct.unpack_from('<H', bitmap_tags[0])[0]
    picture = fit_to_panel(stem)
    rebuilt = [(LOSSLESS2, encode_bitmap(LOSSLESS2, bitmap_id, picture)) if code in BITMAP_TAGS else (code, payload)
               for code, payload in tags]
    body = write_tags(header, rebuilt).replace(TEMPLATE_PICTURE.encode(), name.encode())
    return b'CWS' + template[3:4] + struct.pack('<I', len(body) + 8) + zlib.compress(body, 9)


def rekey_pictures(root) -> None:
    """Give each Boss its own picture back, and the new Bosses their painted ones."""
    boss_ids = [fields(row)['mobid'] for row in listing.boss_rows(fields(unpack(fields(root['Etc'])['BossWang']))['boss'])]
    original_order = [mob_id for mob_id in boss_ids if mob_id not in NEW_PICTURES]
    effects = unpack(fields(root['Etc'])['effects'])
    old_pictures = fields(fields(effects)['wangBossPic'])
    picture_by_boss = {mob_id: old_pictures[str(index)] for index, mob_id in enumerate(original_order)}
    for mob_id, (name, _) in NEW_PICTURES.items():
        picture_by_boss[mob_id] = obj(origin=obj(x=0, y=0), value=obj(swfName=name, className=name))
    put(effects, 'wangBossPic', obj(**{str(index): picture_by_boss[mob_id] for index, mob_id in enumerate(boss_ids)}))
    put(root['Etc'], 'effects', story.pack(effects))


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already fixed')
    node = story.amf.Parser(raw).value()
    rekey_pictures(fields(node))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result


def install_picture_swfs() -> None:
    template = (LIVE / f'swf/Effect/{TEMPLATE_PICTURE}.swf').read_bytes()
    for name, stem in NEW_PICTURES.values():
        (LIVE / f'swf/Effect/{name}.swf').write_bytes(build_picture_swf(template, name, stem))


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
    install_picture_swfs()
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
