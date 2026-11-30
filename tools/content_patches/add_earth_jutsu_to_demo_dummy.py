"""Let the 【测试】忍术演示 dummy (2100174) cast the six 土遁 jutsu (9523-9528) too, after its first twenty.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'jutsu-demo-dummy-earth-v1'
DUMMY = 2_100_174
EARTH_JUTSU = range(9_523, 9_529)
LEVEL, RATE = 100, 10


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    mobs = fields(node)['Mob']
    record = unpack(fields(mobs)[str(DUMMY)])
    table = fields(fields(record)['info'])['skill']
    for skill_id in EARTH_JUTSU:
        put(table, str(max(int(key) for key in fields(table)) + 1),
            obj(stance='attack2', skill=skill_id, skillRate=RATE, level=LEVEL, attackAfter=800))
    put(mobs, str(DUMMY), story.pack(record))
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
