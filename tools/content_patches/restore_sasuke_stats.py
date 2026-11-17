"""Put 佐助的试炼's attack and defence back to the values before rework_sasuke_skills_and_stats.py.

The new skills stay; only atk/def go back: phase one 100000/604, phase two 20 times that
(2000000/12080), phase three ten times phase two (20000000/120800).

Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'sasuke-stats-restored-v1'
STATS = {  # template: (attack, defence)
    5200200: (100_000, 604),
    5200201: (2_000_000, 12_080),
    5200202: (20_000_000, 120_800),
}


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already restored')
    node = story.amf.Parser(raw).value()
    mobs = fields(node)['Mob']
    for template, (attack, defence) in STATS.items():
        record = unpack(fields(mobs)[str(template)])
        info = fields(record)['info']
        put(info, 'atk', attack)
        put(info, 'def', defence)
        put(mobs, str(template), story.pack(record))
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
