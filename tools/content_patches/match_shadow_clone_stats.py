"""The copies of 【四战】鸣人影分身 (2100173) have exactly his numbers in the game: 50 million life, 1,000,000 attack and defence.

His own record holds 62.5 million / 1.25 million because a Boss's raw numbers are scaled by BOSS_STAT_PERCENT; a copy is not a Boss, so its
record holds the real numbers.
Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'shadow-clone-stats-v1'
COPY = 2_100_173
STATS = dict(maxHP=50_000_000, atk=1_000_000, **{'def': 1_000_000})


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    mobs = fields(node)['Mob']
    record = unpack(fields(mobs)[str(COPY)])
    info = fields(record)['info']
    for key, value in STATS.items():
        put(info, key, value)
    put(mobs, str(COPY), story.pack(record))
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
