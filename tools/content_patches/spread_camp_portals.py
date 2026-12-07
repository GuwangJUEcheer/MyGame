"""The 联军营地 had 17 portals (west02 and the 16 zone and arc portals added after it) all standing on one spot, (1157, 750), so only one of them could be entered, and two more standing 45 and 51 pixels from older ones.

The older portal of each stack (or of each pair closer than 110 pixels) stays; every other one moves to the free spot farthest from all the portals of the map (battlefield.free_portal_spot), one after the other.
Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from collections import defaultdict

import add_five_kage_battlefield as battlefield
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'camp-portals-spread-v1'
MIN_GAP = 110              # pixels between two portals: closer than this and they overlap


def crowded_portals(portals) -> list:
    """The portals that stand closer than MIN_GAP to a portal with a lower key: the lower one is the older and stays."""
    kept, crowded = [], []
    for key in sorted(fields(portals), key=int):
        entry = fields(portals)[key]
        spot = (fields(entry)['x'], fields(entry)['y'])
        if any((spot[0] - x) ** 2 + (spot[1] - y) ** 2 < MIN_GAP ** 2 for x, y in kept):
            crowded.append(entry)
        else:
            kept.append(spot)
    return crowded


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already spread')
    node = story.amf.Parser(raw).value()
    maps = fields(node)['Map1']
    camp = unpack(fields(maps)[str(battlefield.CAMP)])
    for entry in crowded_portals(fields(camp)['portal']):
        x, y = battlefield.free_portal_spot(camp)
        put(entry, 'x', x)
        put(entry, 'y', y)
    put(maps, str(battlefield.CAMP), story.pack(camp))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest = patch((LIVE / 'dat/GameData.dat').read_bytes(), json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'])
    if not apply:
        print('validated; use --apply to write')
        return
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
