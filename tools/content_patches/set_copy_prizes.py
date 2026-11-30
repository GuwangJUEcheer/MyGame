"""The clear prizes of three copies, in GameData (the client's prize list) as well as on the server.

  第1演习场   雏田礼包 x10, 手里剑木桩 x99, 手里剑替身木桩 x20, 柔拳灵符 x99
  秽土转生    写轮眼祝福丹（大） x5
  血之羁绊    幸运符 x50

The counts are the counts paid: FakeFlashSession._copy_prize leaves them alone (COPY_FIXED_ITEM_COUNTS) instead of multiplying them.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_five_kage_battlefield  # noqa: F401  (puts the shared helpers on the path)
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'copy-prizes-v1'
# copy id - 1 (the FuBen row) -> ((item id, count), ...), and the line shown beside the prize
PRIZES = {
    0: (((11_010_057, 10), (16_000_032, 99), (16_000_036, 20), (16_000_057, 99)),
        '可获得高额经验；通关奖励：雏田礼包×10、手里剑木桩×99、手里剑替身木桩×20、柔拳灵符×99'),
    3: (((15_025_004, 5),), '写轮眼祝福丹（大）×5'),
    6: (((16_000_015, 50),), '幸运符×50'),
}


def set_prizes(fu_ben) -> None:
    for row, (items, description) in PRIZES.items():
        copy = fields(fu_ben)[str(row)]
        put(copy, 'prize', obj(**{str(index): obj(itemid=item_id, quantity=count) for index, (item_id, count) in enumerate(items)}))
        put(copy, 'prizeDesc', description)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already set')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    fu_ben = unpack(fields(root['Etc'])['FuBen'])
    set_prizes(fu_ben)
    put(root['Etc'], 'FuBen', story.pack(fu_ben))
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
