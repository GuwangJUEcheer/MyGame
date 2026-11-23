"""神 (level 140) and 超影 (level 150) equipment get a next tier, so 升阶灵石 can carry a piece all the way: 神 -> 超影 -> 六道.

Equipment of the first stages already chains through `info.next` (100 -> 120 -> 130 -> 140), and the forge's 快速进阶 (stones that fill
the stage bar) follows that chain; the chain ended at 神. Each 神 and 超影 piece now points at the piece with the id ten higher, which
is the same slot and class one tier up. The client's menu and the server's rules for which stages may use the quick upgrade are in
patch_quick_stage_up_client.py and QUICK_STAGE_UP_STAGES.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'god-and-super-shadow-next-tier-v1'
TIER_LEVELS = (140, 150)
ID_STEP = 10


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already linked')
    node = story.amf.Parser(raw).value()
    pieces = fields(fields(node)['ZhuangBei'])
    records = {key: unpack(blob) for key, blob in pieces.items()}
    level_of = {key: fields(fields(record)['info']).get('reqLevel') for key, record in records.items()}
    linked = 0
    for key, record in records.items():
        info = fields(record)['info']
        level = level_of[key]
        target_key = str(int(key) + ID_STEP).zfill(len(key))
        if level in TIER_LEVELS and fields(info).get('next') == 0 and level_of.get(target_key) == level + 10:
            put(info, 'next', int(target_key))
            put(fields(node)['ZhuangBei'], key, story.pack(record))
            linked += 1
    if not linked:
        raise ValueError('nothing to link')
    print('linked', linked, 'pieces')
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
