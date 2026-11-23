"""Say where the tier upgrades are done: 六道仙人's speech and the descriptions of 升阶灵石 and 升阶灵珠.

升阶灵石 is not used from the bag; the 六道仙人 in 木叶村 takes 15 stones and 20 beads and lifts a 神 piece to 超影 or a 超影 piece to 六道.
Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'tier-upgrade-descriptions-v1'
SAGE_SPEECH = ('我是六道仙人，在这世上看了很久的战斗。把你的神装或超影装备带来，再备好15个升阶灵石和20个升阶灵珠：'
               '神装可以升为超影装备，超影装备可以升为六道装备。')
STONE, BEAD = '16000122', '16000019'
STONE_TAIL = '神装升超影、超影升六道，请交给木叶村的六道仙人（每次15个）。'
BEAD_TAIL = '神装升超影、超影升六道，请交给木叶村的六道仙人（每次20个）。'


def append_description(strings, key: str, tail: str) -> None:
    entry = fields(strings)[key]
    description = fields(entry)['desc']
    if tail not in description:
        put(entry, 'desc', description + tail)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already set')
    node = story.amf.Parser(raw).value()
    strings = fields(node)['String']

    items = unpack(fields(strings)['FuZhuWuPin'])
    append_description(items, STONE, STONE_TAIL)
    append_description(items, BEAD, BEAD_TAIL)
    put(strings, 'FuZhuWuPin', story.pack(items))

    npcs = unpack(fields(strings)['Npc'])
    put(fields(npcs)['00000082'], 'd0', SAGE_SPEECH)
    put(strings, 'Npc', story.pack(npcs))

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
