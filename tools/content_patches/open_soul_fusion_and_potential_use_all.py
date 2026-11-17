"""Open 融魂 for every tail beast, and give the 通灵潜力符 the one-click "use all" button.

* Pet 401..409 (the nine tails) carry info.evolution.enable = 0; it becomes 1.
* The four 通灵潜力符 get info.useAll like 小精华露; the server then repeats the use for the whole
  stack with the attribute the player picked first (see FakeFlashSession's use-item handler).

Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'open-soul-fusion-and-potential-charm-use-all-v1'
TAIL_BEAST_PET_IDS = range(401, 410)
POTENTIAL_CHARM_IDS = (15023001, 15023002, 15023003, 15023004)
REFERENCE_ITEM_ID = 15009006   # 小精华露, which already has useAll


def read_node(value):
    return unpack(value) if isinstance(value, (bytes, bytearray)) else value


def write_node(template_value, node):
    return story.pack(node) if isinstance(template_value, (bytes, bytearray)) else node


def open_soul_fusion(pets) -> None:
    for pet_id in TAIL_BEAST_PET_IDS:
        key = f'{pet_id:08d}'
        original = fields(pets)[key]
        record = read_node(original)
        evolution = fields(fields(record)['info'])['evolution']
        put(evolution, 'enable', 1)
        put(pets, key, write_node(original, record))


def enable_use_all(items) -> None:
    reference = read_node(fields(items)[str(REFERENCE_ITEM_ID)])
    use_all_value = fields(fields(reference)['info'])['useAll']
    for item_id in POTENTIAL_CHARM_IDS:
        original = fields(items)[str(item_id)]
        record = read_node(original)
        put(fields(record)['info'], 'useAll', use_all_value)
        put(items, str(item_id), write_node(original, record))


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    open_soul_fusion(root['Pet'])
    enable_use_all(root['TeShuWuPin'])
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
