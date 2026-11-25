"""The Tailed Beasts arc has no 九尾九喇嘛 and no 六道仙人 boss: the nine-tails is not hunted and the 六道仙人 is an NPC.

Their standing places (listed as life entries in 外道魔像洞窟 and 六道仙人之境) are removed from the maps. The two templates stay in
GameData: the 九尾 still comes as the ninth beast of the 尾兽来袭 event (fake_flash_server: TAIL_BEAST_EVENT_TEMPLATES).

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_tailed_arc as arc
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'tailed-arc-without-nine-tails-and-sage-v1'
REMOVED_BOSSES = ('2100145', '2100146')       # 【BOSS】九尾九喇嘛, 【BOSS】六道仙人
ARC_MAP_COUNT = 5


def remove_standing_places(game_maps) -> int:
    removed = 0
    for index in range(ARC_MAP_COUNT):
        key = str(arc.map_id(index))
        game_map = unpack(fields(game_maps)[key])
        life = fields(game_map)['life'].dynamic          # a list of (number, entry) pairs
        kept = [(number, entry) for number, entry in life if str(fields(entry).get('id')) not in REMOVED_BOSSES]
        removed += len(life) - len(kept)
        life[:] = kept
        put(game_maps, key, story.pack(game_map))
    return removed


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already removed')
    node = story.amf.Parser(raw).value()
    if remove_standing_places(fields(node)['Map1']) != len(REMOVED_BOSSES) * 2:
        raise ValueError('Expected each of the two bosses to stand on two maps')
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
