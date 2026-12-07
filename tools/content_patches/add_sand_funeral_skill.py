"""沙漠送葬 (skill 9475): sand closes round the target like a fist and holds it, stunned for 2 seconds. Given to the two 我爱罗 bosses
(【五影】风影·我爱罗 and 【四战】风影·我爱罗). The picture is painted by an image model (tools/client_src/art/sand_funeral).

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_four_new_skills as base
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'sand-funeral-skill-v1'
SKILL = base.NewSkill(9475, '沙漠送葬', 'sand_funeral', 640, (0.5, 0.7), dict(type=base.STUN, valueBase=0, timeBase='2000'),
                      '沙子化成巨大的拳头把对手裹住并收紧，被击中的人眩晕2秒。')
OWNERS = (2_100_073, 2_100_081)
RATE = 14


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    key = f'{SKILL.skill_id:07d}'
    if key in fields(table):
        raise ValueError('Skill id already used')
    record, path, body = base.skill_record(table, SKILL)
    put(table, key, record)
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', {key: dict(name=SKILL.name, desc=f'效果说明：{SKILL.text}', buffDesc=SKILL.text, gain='我爱罗使用')})
    mobs = root['Mob']
    for template_id in OWNERS:
        mob = unpack(fields(mobs)[str(template_id)])
        rows = fields(fields(fields(mob)['info'])['skill'])
        skill_table = fields(fields(mob)['info'])['skill']
        level = fields(rows[max(rows, key=int)])['level']
        put(skill_table, str(max(int(name) for name in rows) + 1),
            obj(stance='attack2', skill=SKILL.skill_id, skillRate=RATE, level=level, attackAfter=800))
        put(mobs, str(template_id), story.pack(mob))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, {path: body}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], {name: len(body) for name, body in swfs.items()})
    if not apply:
        print('validated; use --apply to write')
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
