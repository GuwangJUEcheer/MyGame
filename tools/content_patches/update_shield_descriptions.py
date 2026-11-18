"""Add the five-element and level rules to the descriptions of the five shield ninjutsu.

The skills themselves are unchanged; only their tooltip text (String.Skill) gets the new lines.
Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_shield_ninjutsu as shields
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields

LIVE = story.LIVE
MARKER = 'shield-ninjutsu-rules-text-v1'


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already updated')
    node = story.amf.Parser(raw).value()
    story.add_names(fields(node), 'Skill', {shields.skill_key(s.skill_id): shields.skill_strings(s) for s in shields.SHIELDS})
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
