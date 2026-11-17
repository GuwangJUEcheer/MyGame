"""One-click use for 精华露 (all three sizes) and 轮回精魄盒.

The client shows its use-all button for items whose info.useAll is 1 (小精华露 already has it);
the server then spends the whole stack, see FakeFlashSession's use-item handler.

Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'use-all-essence-and-lunhui-box-v1'
ITEM_IDS = (15009003, 15009004, 15009005, 15036001)   # 精华露, 大精华露, 终极精华露, 轮回精魄盒
REFERENCE_ITEM_ID = 15009006                          # 小精华露, which already has useAll


def read_node(value):
    return unpack(value) if isinstance(value, (bytes, bytearray)) else value


def write_node(template_value, node):
    return story.pack(node) if isinstance(template_value, (bytes, bytearray)) else node


def info_of(items, item_id):
    return fields(read_node(fields(items)[str(item_id)]))['info']


def enable(root) -> None:
    items = root['TeShuWuPin']
    use_all_value = fields(info_of(items, REFERENCE_ITEM_ID))['useAll']
    for item_id in ITEM_IDS:
        original = fields(items)[str(item_id)]
        record = read_node(original)
        put(fields(record)['info'], 'useAll', use_all_value)
        put(items, str(item_id), write_node(original, record))


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    enable(fields(node))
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
