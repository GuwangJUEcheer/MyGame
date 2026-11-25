"""The bosses of the 神器战场 (map 501000000) have real numbers.

They stood at 800 (the two 大蛇丸) and 160 life with 1,600 attack: one blow killed them and one hit of theirs was nothing to a player.

  2200006, 2200012  大蛇丸 (the 草薙剑's and the 真•草薙剑's)   300,000,000 life, 400,000 attack, 120,000 defence
  2200007-2200011   the five 音忍 and 君麻吕                    60,000,000 life, 300,000 attack, 100,000 defence

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'artifact-war-bosses-strengthened-v1'
SWORD_BOSSES = (2_200_006, 2_200_012)
SWORD_BOSS_STATS = dict(maxHP=300_000_000, atk=400_000, **{'def': 120_000})
OTHER_BOSSES = tuple(range(2_200_007, 2_200_012))
OTHER_BOSS_STATS = dict(maxHP=60_000_000, atk=300_000, **{'def': 100_000})


def strengthen(mobs) -> None:
    for template_ids, stats in ((SWORD_BOSSES, SWORD_BOSS_STATS), (OTHER_BOSSES, OTHER_BOSS_STATS)):
        for template_id in template_ids:
            record = unpack(fields(mobs)[str(template_id)])
            for key, value in stats.items():
                put(fields(record)['info'], key, value)
            put(mobs, str(template_id), story.pack(record))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already strengthened')
    node = story.amf.Parser(raw).value()
    strengthen(fields(node)['Mob'])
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
