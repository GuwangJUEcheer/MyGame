"""秽土转生·初代火影 is the strongest of the field bosses: level 190, 1.2 billion HP, 2.5 million attack, 500 thousand defence.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'first-hokage-stronger-v1'
TEMPLATE = 2100098
STATS = {'level': 190, 'maxHP': 1_200_000_000, 'atk': 2_500_000, 'def': 500_000, 'bsk': 4_000, 'exp': 3_000_000}


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already raised')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    record = unpack(fields(root['Mob'])[str(TEMPLATE)])
    for key, value in STATS.items():
        put(fields(record)['info'], key, value)
    put(root['Mob'], str(TEMPLATE), story.pack(record))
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
