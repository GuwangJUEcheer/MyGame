"""The ordinary monsters of the 四战 zone, the story arcs and the Tailed Beasts arc, and their elites, have a tenth of their life.

They stood at 20-48 million (the elites at 4 times that); the 20 monsters and 20 elites listed in fake_flash_server.FIELD_MONSTER_IDS
and ZONE_ELITE_IDS now stand at 2-4.8 million (the elites at 8-19.2 million). Attack, defence and everything else stay.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import build_fire_temple_gameplay as story  # noqa: E402
import fake_flash_server as server  # noqa: E402
from patch_tsuchikage_model import fields, put, unpack  # noqa: E402

LIVE = story.LIVE
MARKER = 'field-monster-hp-a-tenth-v1'
SHARE = 10
TEMPLATES = (*server.FIELD_MONSTER_IDS, *server.ZONE_ELITE_IDS)


def cut_life(mobs) -> None:
    for template_id in TEMPLATES:
        record = unpack(fields(mobs)[str(template_id)])
        info = fields(record)['info']
        put(info, 'maxHP', fields(info)['maxHP'] // SHARE)
        put(mobs, str(template_id), story.pack(record))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already cut')
    node = story.amf.Parser(raw).value()
    cut_life(fields(node)['Mob'])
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
