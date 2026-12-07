"""准六道 (level 160) equipment gets a next tier, so the forge's 快速进阶 (the 升阶灵石 window) carries a piece on to 六道 (level 180).

Until now the last step was done in a dialog with 六道仙人. It is now the same window as every other step: each 准六道 piece
points at the piece with the id ten higher (the same slot and class one tier up). The texts that sent the player to the sage
now say where the stones are used, and the sage himself only sells the stones (FakeFlashSession._send_stone_shop_menu).

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'quasi-six-paths-next-tier-v1'
QUASI_LEVEL, FINAL_LEVEL, ID_STEP = 160, 180, 10
STONE, DIVINE_STONE, BEAD, SAGE = '16000122', '16000123', '16000019', '00000082'

PIECE_NOTE_OLD = '在木叶村的六道仙人处升阶而来。'
PIECE_NOTE_NEW = '用升阶灵石快速进阶而来（右键装备选「快速进阶」）。'
STONE_DESC = ('历代忍者秘传的灵石，可将6阶装备提升至7阶，使用后提升装备升阶进度13%。神装、超影、准六道装备也可以用它快速进阶：'
              '右键装备选「快速进阶」，满了升一阶（神→超影→准六道→六道；准六道升六道每个只加4%）。木叶村的六道仙人出售。')
DIVINE_STONE_DESC = '历代忍者秘传的神石，当装备在6阶75%进度时使用，可马上使6阶装备提升至7阶。木叶村的六道仙人出售。'
BEAD_DESC = '历代忍者秘传的灵珠，高星强化装备时使用。'
SAGE_SPEECH = ('我是六道仙人，在这世上看了很久的战斗。装备升阶不用找我：右键装备选「快速进阶」，用升阶灵石把进度填满就行，'
               '神装升超影、超影升准六道、准六道升六道都是这样。石头不够，我这里可以买。')


def link(zhuang_bei) -> int:
    records = {key: unpack(blob) for key, blob in fields(zhuang_bei).items()}
    level_of = {key: fields(fields(record)['info']).get('reqLevel') for key, record in records.items()}
    linked = 0
    for key, record in records.items():
        info = fields(record)['info']
        target_key = str(int(key) + ID_STEP).zfill(len(key))
        if level_of[key] == QUASI_LEVEL and fields(info).get('next') == 0 and level_of.get(target_key) == FINAL_LEVEL:
            put(info, 'next', int(target_key))
            put(zhuang_bei, key, story.pack(record))
            linked += 1
    return linked


def say_where_the_stones_go(root) -> None:
    strings = fields(root['String'])
    pieces = unpack(strings['ZhuangBei'])
    for entry in fields(pieces).values():
        if PIECE_NOTE_OLD in fields(entry).get('desc', ''):
            put(entry, 'desc', fields(entry)['desc'].replace(PIECE_NOTE_OLD, PIECE_NOTE_NEW))
    put(root['String'], 'ZhuangBei', story.pack(pieces))
    items = unpack(strings['FuZhuWuPin'])
    for key, text in ((STONE, STONE_DESC), (DIVINE_STONE, DIVINE_STONE_DESC), (BEAD, BEAD_DESC)):
        put(fields(items)[key], 'desc', text)
    put(root['String'], 'FuZhuWuPin', story.pack(items))
    npcs = unpack(strings['Npc'])
    put(fields(npcs)[SAGE], 'd0', SAGE_SPEECH)
    put(root['String'], 'Npc', story.pack(npcs))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already linked')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    linked = link(root['ZhuangBei'])
    if not linked:
        raise ValueError('nothing to link')
    say_where_the_stones_go(root)
    print('linked', linked, 'pieces')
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
