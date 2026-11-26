"""The bosses of the 神器战场 (map 501000000) hurt like bosses: their fixed damage of 2 is taken away.

2200006-2200012 each carried fixDamage 2, and a monster with a fixed damage deals exactly that on every hit whatever its attack and
the player's defence: a player of attack 1, defence 1 and 625 life could stand among them for ever. With it gone their damage follows
the ordinary formula from their attack (300,000-400,000: see strengthen_artifact_war_bosses.py).

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'artifact-war-bosses-without-fixed-damage-v1'
BOSSES = range(2_200_006, 2_200_013)


def remove_fixed_damage(mobs) -> None:
    for template_id in BOSSES:
        record = unpack(fields(mobs)[str(template_id)])
        put(fields(record)['info'], 'fixDamage', 0)
        put(mobs, str(template_id), story.pack(record))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already removed')
    node = story.amf.Parser(raw).value()
    remove_fixed_damage(fields(node)['Mob'])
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
