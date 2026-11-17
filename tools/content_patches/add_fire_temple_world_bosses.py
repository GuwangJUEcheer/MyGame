"""List 角都 and 飞段 in the world Boss panel, right after 迪达拉.

Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'fire-temple-kakuzu-hidan-world-boss-list-v1'

DEIDARA_MOB_ID = 2100006
FIRE_TEMPLE_MAP_ID = 114040000
# (mob id, x, y, description); positions match their life entries in the map.
NEW_BOSSES = (
    (2100025, 1450, 430, '晓组织的财务担当，体内寄宿五颗心脏与地怨虞，能切换风雷火水多种属性忍术。'),
    (2100026, 700, 92, '邪神教的不死信徒，以咒术仪式把对手受到的伤害转嫁给自己的敌人，镰刀势大力沉。'),
)


def boss_rows(boss_table) -> list:
    return [entry for _, entry in sorted(boss_table.dynamic, key=lambda pair: int(pair[0]))]


def make_entry(template, mob_id: int, x: int, y: int, description: str):
    entry = story.clone(template)
    for key, value in dict(mobid=mob_id, mapid=FIRE_TEMPLE_MAP_ID, x=x, y=y, mobDesc=description).items():
        put(entry, key, value)
    return entry


def insert_after_deidara(boss_table) -> None:
    rows = boss_rows(boss_table)
    deidara = next(i for i, row in enumerate(rows) if fields(row)['mobid'] == DEIDARA_MOB_ID)
    new_rows = [make_entry(rows[deidara], *boss) for boss in NEW_BOSSES]
    rows[deidara + 1:deidara + 1] = new_rows
    boss_table.dynamic[:] = [(str(i), row) for i, row in enumerate(rows)]


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    boss_wang = unpack(fields(root['Etc'])['BossWang'])
    insert_after_deidara(fields(boss_wang)['boss'])
    put(root['Etc'], 'BossWang', story.pack(boss_wang))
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
