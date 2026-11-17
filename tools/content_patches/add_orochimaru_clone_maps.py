"""The 大蛇丸分身 can also appear in the 火之寺 and the 土之国大门.

The event's candidate maps (Huodong.monster row 0) get the two new maps; the server always
picks them (see MONSTER_EVENT_FIXED_MAPS) and fills the rest of the round at random.

Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'orochimaru-clone-fire-temple-and-earth-country-maps-v1'
EVENT_ID = '0'
NEW_MAPS = (114040000, 113010000)   # 火之寺, 土之国大门


def add_maps(huodong) -> None:
    events = unpack(fields(huodong)['monster'])
    maps = fields(fields(events)[EVENT_ID])['maps']
    present = set(fields(maps).values())
    if present & set(NEW_MAPS):
        raise ValueError('The new maps are already candidates')
    next_index = max(int(key) for key in fields(maps)) + 1
    for offset, map_id in enumerate(NEW_MAPS):
        put(maps, str(next_index + offset), map_id)
    put(huodong, 'monster', story.pack(events))


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    add_maps(fields(node)['Huodong'])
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
