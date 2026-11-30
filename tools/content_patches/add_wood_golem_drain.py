"""The 【木遁】木人 (2100172) drains its target: three skills of its own, 20% each.

  9479 木人·噬力     the target's attack falls 20% for 10 seconds   (effect type lose_eq_atk)
  9480 木人·噬甲     the target's defence falls 20% for 10 seconds  (effect type lose_eq_def)
  9481 木人·噬查克拉  20% of the target's chakra is taken            (effect type suck_mp, which the server also holds the target
                     still for one second with)

They borrow the 木遁·木龙 picture. Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_five_kage_skills as kage_skills
import add_four_new_skills as base
import add_wood_release_skills as wood
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'wood-golem-drain-v1'
DRAIN_PERCENT = 20
DEBUFF_MS = 10_000
SKILL_RATE = 14
GAIN_TEXT = '木人使用'
DRAINS = (
    # (skill, name, effect type, duration in ms, text)
    (9479, '木人·噬力', 'lose_eq_atk', DEBUFF_MS, f'木人吸走对手{DRAIN_PERCENT}%的攻击，持续10秒。'),
    (9480, '木人·噬甲', 'lose_eq_def', DEBUFF_MS, f'木人吸走对手{DRAIN_PERCENT}%的防御，持续10秒。'),
    (9481, '木人·噬查克拉', 'suck_mp', 1_000, f'木人吸走对手{DRAIN_PERCENT}%的查克拉。'),
)


def drain_skill(skill_id: int, name: str, text: str) -> base.NewSkill:
    stun = dict(type=base.STUN, valueBase=0, timeBase='1000')
    return base.NewSkill(skill_id, name, 'wood_dragon', 640, (0.5, 0.7), stun, text)


def add_skills(root) -> dict:
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    swfs = {}
    for skill_id, name, effect_type, milliseconds, text in DRAINS:
        key = f'{skill_id:07d}'
        if key in fields(table):
            raise ValueError('Skill id already used')
        record, path, body = base.skill_record(table, drain_skill(skill_id, name, text))
        attack = fields(fields(record)['info'])['type_attack']
        put(attack, 'effect', kage_skills.debuff_effect((effect_type, DRAIN_PERCENT, milliseconds), root))
        put(table, key, record)
        swfs[path] = body
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', {f'{skill_id:07d}': dict(name=name, desc=f'效果说明：{text}', buffDesc=text, gain=GAIN_TEXT)
                                    for skill_id, name, _, _, text in DRAINS})
    return swfs


def give_to_golem(root) -> None:
    mobs = root['Mob']
    golem = unpack(fields(mobs)[str(wood.GOLEM.template_id)])
    table = fields(fields(golem)['info'])['skill']
    level = fields(fields(table)[max(fields(table), key=int)])['level']
    for skill_id, *_ in DRAINS:
        put(table, str(max(int(key) for key in fields(table)) + 1),
            obj(stance='attack2', skill=skill_id, skillRate=SKILL_RATE, level=level, attackAfter=800))
    put(mobs, str(wood.GOLEM.template_id), story.pack(golem))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs = add_skills(root)
    give_to_golem(root)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swfs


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
