"""【四战】鸣人影分身 (2100170) learns 影分身之术 (9482): in the fight he raises four copies of himself.

  9482 影分身之术       no damage of its own; the server raises the four copies (fake_flash_server: _raise_shadow_clones), none while
                      some of them still stand. Its own picture is a 64-pixel placeholder.
  2100173 【四战】鸣人影分身  the copy: a record of 2100170 made before he got the skill (so a copy cannot call more copies), with the same
                      name, numbers and picture, but not a Boss (no Boss rewards).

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
MARKER = 'shadow-clone-summon-v1'
base.KEPT_FRAMES = tuple(range(8))        # the picture it borrows (木龙) has eight frames
SKILL = base.NewSkill(
    9482, '影分身之术', 'wood_dragon', 64, (0.5, 0.7), dict(type=base.STUN, valueBase=0, timeBase='1000'),
    '结印分出四个与自己一模一样的影分身，一同攻击对手（分身倒下之前不会再次分身）。')
NARUTO, COPY = 2_100_170, 2_100_173
RATE = 8


def add_skill(root) -> dict:
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    key = f'{SKILL.skill_id:07d}'
    if key in fields(table):
        raise ValueError('Skill id already used')
    record, path, body = base.skill_record(table, SKILL)
    put(table, key, record)
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', {key: dict(name=SKILL.name, desc=f'效果说明：{SKILL.text}', buffDesc=SKILL.text, gain='鸣人影分身使用')})
    return {path: body}


def add_copy(root) -> None:
    mobs = root['Mob']
    if str(COPY) in fields(mobs):
        raise ValueError('Template id already used')
    record = story.clone(unpack(fields(mobs)[str(NARUTO)]))
    put(fields(record)['info'], 'boss', 0)
    put(mobs, str(COPY), story.pack(record))
    name = base_name(root)
    story.add_names(root, 'Mob', {COPY: dict(name=name)})


def base_name(root) -> str:
    """The original's own name, so the copies read the same."""
    strings = unpack(fields(root['String'])['Mob'])
    return fields(fields(strings)[str(NARUTO)])['name']


def give_to_naruto(root) -> None:
    mobs = root['Mob']
    record = unpack(fields(mobs)[str(NARUTO)])
    table = fields(fields(record)['info'])['skill']
    level = fields(fields(table)[max(fields(table), key=int)])['level']
    put(table, str(max(int(key) for key in fields(table)) + 1),
        obj(stance='attack2', skill=SKILL.skill_id, skillRate=RATE, level=level, attackAfter=800))
    put(mobs, str(NARUTO), story.pack(record))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs = add_skill(root)
    add_copy(root)
    give_to_naruto(root)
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
