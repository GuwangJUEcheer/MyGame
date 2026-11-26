"""The ten 修炼灵符 can be used all at once, and a stack of 精魄 holds up to what the wire format carries.

  15012001-15012010  修炼灵符（小） .. （仙）  useAll 1, like the 精魄 and the gift packs: one action uses the whole stack
  15022001-15022014  叛忍精魄 .. 岩甲精魄      slotMax 65535 (the item count on the wire is an unsigned 16-bit number, so a stack cannot be bigger)

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'talisman-use-all-and-spirit-stack-v1'
TALISMANS = range(15_012_001, 15_012_011)
SPIRITS = range(15_022_001, 15_022_015)
WIRE_STACK_MAX = 0xFFFF


def set_info(items, item_ids, **values) -> None:
    for item_id in item_ids:
        record = unpack(fields(items)[str(item_id)])
        for key, value in values.items():
            put(fields(record)['info'], key, value)
        put(items, str(item_id), story.pack(record))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already set')
    node = story.amf.Parser(raw).value()
    items = fields(node)['TeShuWuPin']
    set_info(items, TALISMANS, useAll=1)
    set_info(items, SPIRITS, slotMax=WIRE_STACK_MAX)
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
