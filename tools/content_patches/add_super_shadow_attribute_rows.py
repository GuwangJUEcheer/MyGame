"""超影 (stage 10) equipment can roll six extra attributes, so purple (5) and orange (6) pieces can have all of theirs.

EquipSystem.plus.<part>.stage10 listed only the 神 piece's three or four attributes, so an upgraded 超影 piece could not have more than
four. Every part with fewer than six rows gets the first rows of its own list again as the missing ones (the same attribute, the
same value range), so a 护额 rolls 防御, 闪避, 生命值上限, 查克拉上限, 防御 and 闪避.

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
MARKER = 'super-shadow-attribute-rows-v1'
STAGE = 'stage10'
ROWS_WANTED = 6


def add_rows(equip) -> None:
    stage = fields(fields(equip)['plus'])[STAGE]
    for part, rows in fields(stage).items():
        listed = [fields(rows)[key] for key in sorted(fields(rows), key=int)]
        for position in range(len(listed), ROWS_WANTED):
            put(rows, str(position), story.clone(listed[position - len(listed)]))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    equip = unpack(fields(root['Etc'])['EquipSystem'])
    add_rows(equip)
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
