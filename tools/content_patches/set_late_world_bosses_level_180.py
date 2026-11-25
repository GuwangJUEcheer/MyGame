"""The world bosses from 雷影 on (the 四战 Kage and the three 宇智波带土) are all level 180.

The numbers stay as they were; only the level changes (宇智波带土 in his three versions was 172, 175 and 185).
Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'late-world-bosses-level-180-v1'
LEVEL = 180
LATE_WORLD_BOSSES = (2100083, 2100080, 2100081, 2100082, 2100085, 2100090, 2100091, 2100092)   # 雷影 纲手 我爱罗 守鹤 大野木 and 带土 x3


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already set')
    node = story.amf.Parser(raw).value()
    mobs = fields(node)['Mob']
    for template_id in LATE_WORLD_BOSSES:
        record = unpack(fields(mobs)[str(template_id)])
        put(fields(record)['info'], 'level', LEVEL)
        put(mobs, str(template_id), story.pack(record))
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
