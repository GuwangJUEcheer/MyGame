"""The essence dews give more chakra essence (second pass): 精华露 50000, 大精华露 100000, 终极精华露 500000.

The descriptions state the new amounts. The cap itself (MAX_ZQ in the server, UIConfig.ZQ_MAX in the client) is raised
by the server edit and patch_zq_max_client.py.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'essence-dew-values-v2'
AMOUNTS = {'15009003': 50_000, '15009004': 100_000, '15009005': 500_000}      # 精华露, 大精华露, 终极精华露
DESCRIPTION = '使用后可直接获得内含的查克拉精华，内含精华{amount}'


def set_amounts(root) -> None:
    items = root['TeShuWuPin']
    for item_id, amount in AMOUNTS.items():
        record = unpack(fields(items)[item_id])
        put(fields(fields(record)['spec'])['params'], 'capacity', amount)
        put(items, item_id, story.pack(record))


def set_descriptions(root) -> None:
    table = unpack(fields(root['String'])['TeShuWuPin'])
    for item_id, amount in AMOUNTS.items():
        put(fields(table)[item_id], 'desc', DESCRIPTION.format(amount=amount))
    put(root['String'], 'TeShuWuPin', story.pack(table))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already set')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    set_amounts(root)
    set_descriptions(root)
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
