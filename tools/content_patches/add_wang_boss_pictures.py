"""The world-boss list shows each boss's picture through Etc.effects.wangBossPic[list index].

Only indexes 0-13 were mapped, so the later world bosses (鬼鲛 14, the world Kage 15-19, 宇智波带土 20-22)
showed no picture. Map every later index to its own Effect_Wang_<index> swf.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'wang-boss-pictures-v1'
LIST_INDEXES = range(14, 23)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    effects = unpack(fields(root['Etc'])['effects'])
    pictures = fields(effects)['wangBossPic']
    for index in LIST_INDEXES:
        if str(index) in fields(pictures):
            raise ValueError('The picture index is already mapped')
        name = f'Effect_Wang_{index}'
        put(pictures, str(index), obj(value=obj(swfName=name, className=name), origin=obj(x=0, y=0)))
    put(root['Etc'], 'effects', story.pack(effects))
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
