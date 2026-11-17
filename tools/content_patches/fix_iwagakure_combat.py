"""Prepare an idempotent Land of Earth combat patch from current GameData."""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import zlib

import amf3rt as amf
from patch_tsuchikage_model import fields, obj, put, unpack

ROOT = Path(__file__).resolve().parents[2]
LIVE = ROOT / 'www/act_web_nya_208_isolated'
MARKER = 'iwagakure-active-ninjutsu-and-platform-pursuit-v1'
# Existing, client-renderable skills: Yellow Swamp, armour break, lightning,
# fire and wind projectiles. Reuse attack1 so every cast has a valid animation.
SKILLS = {1000049: 3120, 1000050: 2003, 1000051: 4001002,
          1000052: 3001002, 1000053: 1001002, 1000054: 3001002}


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        return raw, manifest
    root = amf.Parser(raw).value()
    mobs = fields(root)['Mob']
    for mid, skill in SKILLS.items():
        mob = unpack(fields(mobs)[str(mid)])
        info = fields(mob)['info']
        old = fields(info)
        for key, multiplier in dict(maxHP=1.35, atk=1.25, **{'def': 1.15}, exp=1.15).items():
            put(info, key, round(old[key] * multiplier))
        for key, value in dict(speed=125, areaChase=650, canJump=1, firstAttack=1).items():
            put(info, key, value)
        put(info, 'skill', obj(**{
            '0': obj(stance='attack1', skill=8000, level=1, skillRate=60, attackAfter=750),
            '1': obj(stance='attack1', skill=skill, level=40, skillRate=40, attackAfter=900),
        }))
        # A real move frame provides a renderable airborne pose; no new SWF
        # dependency and no change to existing source artwork.
        move = fields(fields(mob)['move'])
        first = move[min(move, key=int)]
        jump = amf.Parser(amf.write(first)).value()
        put(jump, 'delay', 150)
        put(mob, 'jump', obj(**{'0': jump}))
        put(mobs, str(mid), zlib.compress(amf.write(mob)))
    data = amf.write(root)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result.setdefault('projectOverlays', []).append(MARKER)
    return data, result


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--out', type=Path, default=ROOT / 'output/iwagakure-combat/candidate')
    args = parser.parse_args()
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest = json.loads((LIVE / 'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
    data, manifest = patch(raw, manifest)
    (args.out / 'dat').mkdir(parents=True, exist_ok=True)
    (args.out / 'dat/GameData.dat').write_bytes(data)
    (args.out / 'nya211-gamedata-authority.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')
    print('Prepared six monsters:', manifest['runtimeGameDataSha256'])


if __name__ == '__main__':
    main()
