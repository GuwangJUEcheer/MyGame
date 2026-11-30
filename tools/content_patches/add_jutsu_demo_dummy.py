"""【测试】忍术演示 (2100174): a test target that keeps casting all 20 elemental jutsu (9503-9522) one after another, so their effects can be watched.

It copies 【四战】鸣人影分身's look, has ten billion life (it is not killed in play), an attack of 1 (so its hits barely hurt), and stands in the
忍者学校试炼场 beside 日向宁次. The server makes it go for players and swing every second (fake_flash_server: DEMO_DUMMY_ID).
Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_four_war_zone as zone
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'jutsu-demo-dummy-v1'
DUMMY, SOURCE, NEJI = 2_100_174, 2_100_170, 2_100_124
ACADEMY = 100_010_000
FIRST_JUTSU, JUTSU_COUNT = 9_503, 20
LEVEL = 100
NAME = '【测试】忍术演示'
STANDS_LEFT_BY = 240          # pixels to the left of 日向宁次


def add_dummy(root) -> None:
    mobs = root['Mob']
    if str(DUMMY) in fields(mobs):
        raise ValueError('Template id already used')
    record = story.clone(unpack(fields(mobs)[str(SOURCE)]))
    info = fields(record)['info']
    for key, value in dict(maxHP=10_000_000_000, atk=1, level=LEVEL, exp=0, boss=1, firstAttack=1, **{'def': 1}).items():
        put(info, key, value)
    rows = [obj(stance='attack2', skill=FIRST_JUTSU + index, skillRate=10, level=LEVEL, attackAfter=800) for index in range(JUTSU_COUNT)]
    put(info, 'skill', obj(**{str(index): row for index, row in enumerate(rows)}))
    put(mobs, str(DUMMY), story.pack(record))
    story.add_names(root, 'Mob', {DUMMY: dict(name=NAME)})


def stand_beside_neji(root) -> None:
    game_maps = root['Map1']
    game_map = unpack(fields(game_maps)[str(ACADEMY)])
    life = fields(game_map)['life']
    neji = next(entry for entry in fields(life).values() if str(fields(entry).get('id')) == str(NEJI))
    entry = story.clone(neji)
    put(entry, 'id', str(DUMMY))
    put(entry, 'x', int(fields(neji)['x']) - STANDS_LEFT_BY)
    put(entry, 'mobTime', 60)
    put(life, str(max(int(key) for key in fields(life)) + 1), entry)
    put(game_maps, str(ACADEMY), story.pack(game_map))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    add_dummy(root)
    stand_beside_neji(root)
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
