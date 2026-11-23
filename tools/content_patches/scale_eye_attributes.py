"""写轮眼 and 轮回眼 gave too much when full: every stage's main attributes become a tenth of what they were.

The client's eye pages read these stage attributes, so the pages show the new numbers and the server (which reads the same
data) gives them. The small counters (反弹, 减伤, 暗器触发, skill levels) are left alone: a tenth of them would round to
nothing. Nothing below 1 is ever produced from a positive value.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'eye-attributes-tenth-v1'
SYSTEMS = ('XieLunYan', 'LunHuiYan')
SCALED_TYPES = frozenset({'maxhp', 'maxmp', 'atk', 'def', 'avd', 'bsk', 'atkspeed', 'wlkspeed'})
DIVISOR = 10


def tenth(value) -> int:
    value = int(value)
    return max(1, value // DIVISOR) if value > 0 else value


def scale_system(root, system: str) -> None:
    config = unpack(fields(root['Etc'])[system])
    for stage_name, stage in fields(config).items():
        if not stage_name.startswith('stage'):
            continue
        for attribute in fields(fields(stage)['attrs']).values():
            if fields(attribute)['type'] in SCALED_TYPES:
                put(attribute, 'value', tenth(fields(attribute)['value']))
    put(root['Etc'], system, story.pack(config))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already scaled')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    for system in SYSTEMS:
        scale_system(root, system)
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
