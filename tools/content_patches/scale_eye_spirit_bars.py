"""写轮眼 stages 1-14 asked for far too many 精魄 (20,000 for the first stage, rising to 80,000): every stage's bar becomes a
hundredth (the first stage takes 200).

A stage's attributes grow with the filled share of its bar, so each 精魄 is now worth a hundred times as much and a full stage
gives exactly what it gave before. The 15th stage (三大瞳术掌握, a 100,000 bar of its own) is left alone.

Run with --apply to write the live files (a backup must already exist), then run patch_skill_effects_gamedata.py on the data and
write the new sha256 into nya211-gamedata-authority.json, or the server refuses to start.
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'eye-spirit-bars-hundredth-v1'
SYSTEM = 'XieLunYan'
SCALED_STAGES = tuple(f'stage{number}' for number in range(1, 15))
DIVISOR = 100


def scaled(value) -> int:
    return max(1, int(value) // DIVISOR)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already scaled')
    node = story.amf.Parser(raw).value()
    etc = fields(node)['Etc']
    config = unpack(fields(etc)[SYSTEM])
    for stage_name in SCALED_STAGES:
        level_up = fields(fields(config)[stage_name])['levelUp']
        put(level_up, 'maxItemCnt', scaled(fields(level_up)['maxItemCnt']))
    put(etc, SYSTEM, story.pack(config))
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
