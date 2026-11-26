"""A stack of 精魄 or 写轮眼祝福丹 holds at most 32767, the biggest count the client reads (readShort is signed).

set_talisman_use_all_and_spirit_stack.py and set_sharingan_blessing_pill_stack.py raised these stacks to 65535, which the client
reads as a negative number: using such a stack raised an error. Both ranges go back to 32767.

  15022001-15022014  叛忍精魄 .. 岩甲精魄
  15025002-15025010  写轮眼祝福丹（小） .. （尊）

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'big-stacks-lowered-to-client-limit-v1'
STACKS = (*range(15_022_001, 15_022_015), *range(15_025_002, 15_025_011))
CLIENT_STACK_MAX = 0x7FFF


def lower_stacks(items) -> None:
    for item_id in STACKS:
        record = unpack(fields(items)[str(item_id)])
        put(fields(record)['info'], 'slotMax', CLIENT_STACK_MAX)
        put(items, str(item_id), story.pack(record))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already lowered')
    node = story.amf.Parser(raw).value()
    lower_stacks(fields(node)['TeShuWuPin'])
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
