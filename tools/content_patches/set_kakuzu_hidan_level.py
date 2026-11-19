"""角都 and 飞段 (and 角都's four elemental hearts, which match him) are level 85; the world-boss list is re-sorted.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack
from sort_world_bosses_by_level import renumber_by_strength

LIVE = story.LIVE
MARKER = 'kakuzu-hidan-level-85-v1'
LEVEL = 85
TEMPLATES = (2100025, 2100026, 2100053, 2100054, 2100055, 2100056)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already set')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    for template_id in TEMPLATES:
        record = unpack(fields(root['Mob'])[str(template_id)])
        put(fields(record)['info'], 'level', LEVEL)
        put(root['Mob'], str(template_id), story.pack(record))
    renumber_by_strength(root)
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
