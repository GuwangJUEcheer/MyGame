"""【BOSS】日向宁次 (2100124) uses only his three moves: 黑球炮 (9425), 八卦六十四掌 (9446) and 回天 (9478).

His basic attack and the three 风遁 jutsu of his class are taken out of his skill table.
Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'neji-three-moves-v1'
NEJI = 2_100_124
RATES = {9425: 45, 9446: 45, 9478: 10}        # skill -> how often it is chosen


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    mobs = fields(node)['Mob']
    record = unpack(fields(mobs)[str(NEJI)])
    table = fields(record)['info']
    skills = fields(table)['skill']
    rows = {fields(row)['skill']: row for row in fields(skills).values() if fields(row).get('skill') in RATES}
    if set(rows) != set(RATES):
        raise ValueError(f'He lacks some of his three moves: has {sorted(rows)}')
    for skill_id, row in rows.items():
        put(row, 'skillRate', RATES[skill_id])
    skills.dynamic = [(str(index), rows[skill_id]) for index, skill_id in enumerate(RATES)]
    put(mobs, str(NEJI), story.pack(record))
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
