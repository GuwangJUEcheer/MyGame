"""Every map that asks for level 150 (the 四战 zone, the story arcs, the Turtle Island and Tailed Beasts maps) asks for 100.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'maps-level-150-to-100-v1'
OLD_LEVEL, NEW_LEVEL = 150, 100


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already lowered')
    node = story.amf.Parser(raw).value()
    maps = fields(node)['Map1']
    changed = []
    for map_id, packed in list(fields(maps).items()):
        game_map = unpack(packed) if isinstance(packed, (bytes, bytearray)) else packed
        info = fields(game_map)['info']
        if fields(info).get('reqLevel') == OLD_LEVEL:
            put(info, 'reqLevel', NEW_LEVEL)
            put(maps, map_id, story.pack(game_map))
            changed.append(map_id)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, changed


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, changed = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], len(changed), 'maps')
    if not apply:
        print('validated; use --apply to write')
        return
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
