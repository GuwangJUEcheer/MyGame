"""白绝 also fill 秽土军阵 and 金光战场 (they stood only in 忍联军本阵 and 神树之根).

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_four_war_zone as zone
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'white-zetsu-in-edo-maps-v1'
MONSTERS_OF = {   # map id -> the monsters standing in it, in turn
    115110000: (1000067, 1000068, zone.EDO_NINJA, zone.WHITE_ZETSU),
    115120000: (1000069, zone.MASK_SOLDIER, 1000067, zone.WHITE_ZETSU),
}


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    for map_id, templates in MONSTERS_OF.items():
        game_map = unpack(fields(root['Map1'])[str(map_id)])
        zone.repopulate(root, game_map, templates)
        put(root['Map1'], str(map_id), story.pack(game_map))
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
