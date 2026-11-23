"""【四战】火影·纲手, 风影·我爱罗 and 雷影·艾 (the world bosses of 木叶村, 砂之国边境 and 雷之国): they no longer jump, so they stay on the
ground, and 纲手 learns 创造再生 (3001) and 掌仙术 (3000), which heal her (see FakeFlashSession._activate_copy_monster_buff).
Their faster attacks and 纲手's heavy critical hits are rules in the server (FAST_WORLD_KAGE_ATTACK_SECONDS, WORLD_KAGE_CRITICAL_MULTIPLIER).

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import copy
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'world-kage-ground-and-tsunade-heals-v1'
TSUNADE, GAARA, RAIKAGE = 2_100_080, 2_100_081, 2_100_083
NO_JUMP = (TSUNADE, GAARA, RAIKAGE)
HEALS = ((3001, 12), (3000, 10))          # skill, rate: 创造再生 and 掌仙术, cast as often as her 怪力拳
HEAL_ROW_FIELDS = dict(stance='attack2', level=150, attackAfter=800)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already set')
    node = story.amf.Parser(raw).value()
    mobs = fields(node)['Mob']
    for template_id in NO_JUMP:
        record = unpack(fields(mobs)[str(template_id)])
        info = fields(record)['info']
        put(info, 'canJump', 0)
        if template_id == TSUNADE:
            skills = fields(info)['skill']
            template_row = next(row for row in fields(skills).values() if fields(row).get('skill') == 9406)
            next_key = max(int(key) for key in fields(skills)) + 1
            for skill, rate in HEALS:
                row = copy.deepcopy(template_row)
                for key, value in dict(HEAL_ROW_FIELDS, skill=skill, skillRate=rate).items():
                    put(row, key, value)
                skills.dynamic.append((str(next_key), row))
                next_key += 1
        put(mobs, str(template_id), story.pack(record))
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
