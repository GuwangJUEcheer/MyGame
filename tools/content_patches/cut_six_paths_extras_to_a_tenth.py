"""The extra attributes of the 准六道 (stage 11) and 六道 (stage 12) pieces have a tenth of their values.

Every row of those two stages in EquipSystem.plus (the lowest and the highest value a line can roll) is divided by ten, so
a line that rolled 100000-300000 now rolls 10000-30000. Base values, the fixed addAttr and the lower stages stay.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_five_kage_battlefield  # noqa: F401  (puts the shared helpers on the path)
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'six-paths-extras-a-tenth-v1'
STAGES = ('stage11', 'stage12')
SHARE = 10


def cut_stage(plus, stage: str) -> None:
    for part in fields(fields(plus)[stage]).values():
        for entry in fields(part).values():
            values = fields(entry)
            put(entry, 'valueFrom', max(1, round(values['valueFrom'] / SHARE)))
            put(entry, 'valueTo', max(1, round(values['valueTo'] / SHARE)))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already cut')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    equip = unpack(fields(root['Etc'])['EquipSystem'])
    for stage in STAGES:
        cut_stage(fields(equip)['plus'], stage)
    put(root['Etc'], 'EquipSystem', story.pack(equip))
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
