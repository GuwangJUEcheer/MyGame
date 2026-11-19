"""The new bosses used their plain attacks (8000, 8027, 8028) for 38-40% of their swings and rarely cast jutsu.
Cut the plain attacks' weight to 5 so jutsu are cast most of the time.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'new-bosses-favour-jutsu-v1'
BOSSES = (2100052, 2100070, 2100071, 2100072, 2100073, 2100075, 2100080, 2100081, 2100083, 2100084, 2100085,
          2100074, 2100082, 2100090, 2100091, 2100092)
PLAIN_ATTACKS = (8000, 8027, 8028)
PLAIN_WEIGHT = 5


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already set')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    for template_id in BOSSES:
        record = unpack(fields(root['Mob'])[str(template_id)])
        for row in fields(fields(fields(record)['info'])['skill']).values():
            if fields(row)['skill'] in PLAIN_ATTACKS:
                put(row, 'skillRate', PLAIN_WEIGHT)
        put(root['Mob'], str(template_id), story.pack(record))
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
