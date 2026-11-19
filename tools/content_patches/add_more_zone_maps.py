"""Eight more 四战 battlefield maps, each held by two or three kinds of the level-170 monsters.

Layouts come from existing field maps with many monster spots; the portals are in the 联军营地.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_edo_army as edo
import add_four_war_zone as zone
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields
import prepare_more_zone_maps_art as art_briefs

LIVE = story.LIVE
MARKER = 'more-zone-maps-v1'
SHEETS = art_briefs.ART / 'originals'
ROOT_BEAST, WHITE_ZETSU, EDO_NINJA, MASK_SOLDIER, TRUTH_ORB = (
    zone.ROOT_BEAST, zone.WHITE_ZETSU, zone.EDO_NINJA, zone.MASK_SOLDIER, zone.TRUTH_ORB)
SWORDSMAN, JUTSU_USER, BRUTE = edo.SWORDSMAN, edo.JUTSU_USER, edo.BRUTE

# stem -> (layout map, camp portal, monsters)
LAYOUTS = {
    'ten-tails-forest': (112030000, 'east07', (ROOT_BEAST, WHITE_ZETSU, EDO_NINJA)),
    'river-front': (112050000, 'east08', (SWORDSMAN, JUTSU_USER)),
    'coast-fortress': (112020000, 'west06', (MASK_SOLDIER, BRUTE, TRUTH_ORB)),
    'snow-field': (101030000, 'west07', (WHITE_ZETSU, SWORDSMAN, JUTSU_USER)),
    'leaf-ruins': (102020000, 'east09', (EDO_NINJA, BRUTE)),
    'cloud-pass': (102030000, 'east10', (MASK_SOLDIER, SWORDSMAN, TRUTH_ORB)),
    'desert-battlefield': (111020000, 'west08', (BRUTE, JUTSU_USER, WHITE_ZETSU)),
    'barren-mountains': (106040000, 'west09', (ROOT_BEAST, BRUTE, EDO_NINJA)),
}
MAPS = tuple(
    zone.ZoneMap(art_briefs.MAPS[stem][0], art_briefs.MAPS[stem][1], stem, layout, portal, monsters)
    for stem, (layout, portal, monsters) in LAYOUTS.items()
)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs = {}
    for game_map in MAPS:
        zone.new_zone_map(root, game_map)
        swfs[f'swf/Back/Back_battlefield_{game_map.map_id}.swf'] = zone.zone_background_swf(game_map.stem, game_map.map_id, SHEETS)
    story.add_names(root, 'Map', {m.map_id: dict(mapName=m.name) for m in MAPS})
    zone.add_camp_portals(root, MAPS)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swfs


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs')
    if not apply:
        print('validated; use --apply to write')
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
