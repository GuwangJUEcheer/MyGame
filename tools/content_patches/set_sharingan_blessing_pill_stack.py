"""A stack of 写轮眼祝福丹 holds up to what the wire format carries.

  15025002-15025010  写轮眼祝福丹（小） .. （尊）  slotMax 65535 (too big for the client: lowered to 32767 by lower_big_stacks_to_client_limit.py)

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'sharingan-blessing-pill-stack-v1'
PILLS = range(15_025_002, 15_025_011)
WIRE_STACK_MAX = 0xFFFF


def raise_stack(items) -> None:
    for item_id in PILLS:
        record = unpack(fields(items)[str(item_id)])
        put(fields(record)['info'], 'slotMax', WIRE_STACK_MAX)
        put(items, str(item_id), story.pack(record))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already set')
    node = story.amf.Parser(raw).value()
    raise_stack(fields(node)['TeShuWuPin'])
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
