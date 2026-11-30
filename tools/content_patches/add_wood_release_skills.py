"""木遁 for the 宇智波斑 bosses: 木遁·木龙 and 木遁·木人之术, and the 木人 itself.

  9476 木遁·木龙      a wooden dragon coils round the target, drains 10% of its chakra and holds it still for 3 seconds
                     (effect type suck_mp, which the server settles: drain, then stun)
  9477 木遁·木人之术   he calls up a 木人 (the giant wooden golem of 千手柱间): no damage of its own; the server raises the golem
                     (at most two at a time) beside him; its own picture is a 64-pixel placeholder, nothing is shown on the target
  【木遁】木人 2100172  30 million life, 700,000 attack, 300,000 defence, level 180; drawn by an image model
                     (tools/client_src/art/wood_golem), its moves made from that one picture

Given to 宇智波斑 (2100135), 终极六道斑 (2100122), 世界BOSS 宇智波斑 (5400099) and 秽土转生の宇智波斑 (5400098).

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_four_new_skills as base
import add_sage_kabuto as sage
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'wood-release-skills-and-golem-v1'
base.KEPT_FRAMES = tuple(range(8))        # the dragon's picture has eight frames
WOOD_DRAGON = base.NewSkill(
    9476, '木遁·木龙', 'wood_dragon', 640, (0.5, 0.7), dict(type='suck_mp', valueBase=10, timeBase='3000'),
    '木遁凝成一条巨大的木龙缠住对手，吸走对手10%的查克拉，并把对手束缚3秒，期间无法行动。')
WOOD_GOLEM_SKILL = base.NewSkill(
    9477, '木遁·木人之术', 'wood_dragon', 64, (0.5, 0.7), dict(type=base.STUN, valueBase=0, timeBase='1000'),
    '结印召唤一尊巨大的木人，木人会帮施术者一起攻击对手（同时最多两尊）。')
GOLEM = sage.Figure(2_100_172, '【木遁】木人', 'wood-golem', sage.SAGE_KABUTO.template_id,
                    dict(maxHP=30_000_000, atk=700_000, **{'def': 300_000}), ())
GOLEM_BODY_HEIGHT = 300
SHEETS = base.ART / 'wood_golem'
OWNERS = (2_100_135, 2_100_122, 5_400_099, 5_400_098)
RATES = ((9476, 14), (9477, 8))


def add_skills(root) -> dict:
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    swfs = {}
    for skill in (WOOD_DRAGON, WOOD_GOLEM_SKILL):
        key = f'{skill.skill_id:07d}'
        if key in fields(table):
            raise ValueError('Skill id already used')
        record, path, body = base.skill_record(table, skill)
        put(table, key, record)
        swfs[path] = body
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', {f'{skill.skill_id:07d}': dict(name=skill.name, desc=f'效果说明：{skill.text}', buffDesc=skill.text,
                                                                  gain='宇智波斑使用') for skill in (WOOD_DRAGON, WOOD_GOLEM_SKILL)})
    return swfs


def add_golem(root) -> dict:
    if str(GOLEM.template_id) in fields(root['Mob']):
        raise ValueError('Template id already used')
    swfs = sage.figure_record(root, GOLEM, SHEETS, boss=0, body_height=GOLEM_BODY_HEIGHT)
    story.add_names(root, 'Mob', {GOLEM.template_id: dict(name=GOLEM.name)})
    return swfs


def give_to_madara(root) -> None:
    mobs = root['Mob']
    for template_id in OWNERS:
        record = unpack(fields(mobs)[str(template_id)])
        table = fields(fields(record)['info'])['skill']
        level = fields(fields(table)[max(fields(table), key=int)])['level']
        for skill_id, rate in RATES:
            put(table, str(max(int(key) for key in fields(table)) + 1),
                obj(stance='attack2', skill=skill_id, skillRate=rate, level=level, attackAfter=800))
        put(mobs, str(template_id), story.pack(record))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs = add_skills(root)
    swfs.update(add_golem(root))
    give_to_madara(root)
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
