"""Order the world-boss list (Etc.BossWang) by boss level, then by HP.

The client lists the bosses by their index, and finds each picture through Etc.effects.wangBossPic[index],
so both tables are renumbered together and every boss keeps its own picture.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'world-bosses-sorted-by-level-v1'


def boss_strength(root, entry) -> tuple[int, int]:
    mob = unpack(fields(root['Mob'])[str(fields(entry)['mobid'])])
    info = fields(fields(mob)['info'])
    return info['level'], info['maxHP']


def renumber_by_strength(root) -> None:
    """Renumber the list and its pictures together, weakest boss first."""
    listing = unpack(fields(root['Etc'])['BossWang'])
    bosses = fields(listing)['boss']
    effects = unpack(fields(root['Etc'])['effects'])
    pictures = fields(effects)['wangBossPic']
    old_order = sorted(fields(bosses), key=int)
    ranked = sorted(old_order, key=lambda index: boss_strength(root, fields(bosses)[index]))
    rows = {index: fields(bosses)[index] for index in old_order}
    pics = {index: fields(pictures)[index] for index in old_order}
    for new_index, old_index in enumerate(ranked):
        put(bosses, str(new_index), rows[old_index])
        put(pictures, str(new_index), pics[old_index])
    put(root['Etc'], 'BossWang', story.pack(listing))
    put(root['Etc'], 'effects', story.pack(effects))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already sorted')
    node = story.amf.Parser(raw).value()
    renumber_by_strength(fields(node))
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
