"""The other Kage-level ninjas, treated like 角都: a fully trained 结印 on top of their numbers, and 20 more cards.

  雷影 2100022, 水影 2100023, 土影 2100024  keep their own numbers; the fully trained 结印 (HP, chakra,
                                            attack, defence) is added on top
  飞段 2100026                              raised to Kage strength exactly as 角都 was (level 120, the
                                            水影's numbers plus the 结印)
  listing                                    the five Kage-level ninjas' drop text mentions the 20 cards
                                            the server drops for them (fake_flash_server: KAGE_LEVEL_BOSS_IDS)

Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
import rework_kakuzu as kakuzu
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'kage-ninjas-jieyin-and-card-drops-v1'
KAGES_KEEPING_THEIR_NUMBERS = (2100022, 2100023, 2100024)
HIDAN = 2100026
ALL_KAGE_LEVEL = (*KAGES_KEEPING_THEIR_NUMBERS, kakuzu.KAKUZU, HIDAN)
DROP_TEXT_ADDITION = '，以及20张收集卡片'


def add_jieyin(root, record) -> None:
    info = fields(record)['info']
    for attribute, value in kakuzu.jieyin_maximum(root).items():
        field = kakuzu.JIEYIN_FIELD[attribute]
        put(info, field, fields(info).get(field, 0) + value)


def update_listing(root) -> None:
    etc = root['Etc']
    listing = unpack(fields(etc)['BossWang'])
    for entry in fields(fields(listing)['boss']).values():
        if fields(entry)['mobid'] in ALL_KAGE_LEVEL:
            put(entry, 'dropDesc', fields(entry)['dropDesc'] + DROP_TEXT_ADDITION)
    put(etc, 'BossWang', story.pack(listing))


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already reworked')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    mobs = root['Mob']
    hidan = unpack(fields(mobs)[str(HIDAN)])     # first: his numbers come from the 水影 as it is now
    kakuzu.set_kage_strength(root, hidan)
    put(mobs, str(HIDAN), story.pack(hidan))
    for template in KAGES_KEEPING_THEIR_NUMBERS:
        record = unpack(fields(mobs)[str(template)])
        add_jieyin(root, record)
        put(mobs, str(template), story.pack(record))
    update_listing(root)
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
