"""Four new skills with pictures painted by an image model (tools/client_src/art/<name>, black turned into transparency), given to the bosses they suit.

  9471 仙法·螺旋手里剑  stun 2 s          the 【四战】鸣人影分身 (it takes the place of 风遁·真空玉)
  9472 火遁·豪火球之术  burn 5%/s, 10 s   佐助·咒印 and 佐助·流浪
  9473 昼虎            stun 3 s          迈特凯
  9474 雷遁·麒麟        attack speed -30%, 10 s   佐助·咒印 and 佐助·流浪

Each is a copy of the 螺旋丸 record (its picture swapped, its effect and texts changed); its pictures are 8 of the 12 frames, drawn
square at the size below and landing at the share of the picture given as the anchor.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import dataclass
from pathlib import Path

from PIL import Image

import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'four-new-boss-skills-v1'
ART = Path(__file__).resolve().parents[1] / 'client_src/art'
SOURCE_SKILL = '0009443'
KEPT_FRAMES = (0, 2, 3, 5, 6, 8, 9, 11)
FRAME_DELAY = 90
SKILL_RANGE = 6


@dataclass(frozen=True)
class NewSkill:
    skill_id: int
    name: str
    art: str
    size: int
    anchor: tuple[float, float]       # where the picture lands on the target, as a share of its width and height
    effect: dict
    text: str


STUN, POISON, SLOW_ATTACK = 'stun', 'poison', 'reduce_atk_speed'
SKILLS = (
    NewSkill(9471, '仙法·螺旋手里剑', 'rasenshuriken', 560, (0.5, 0.7), dict(type=STUN, valueBase=0, timeBase='2000'),
             '仙人模式的鸣人掷出螺旋手里剑，旋转的风刃撕裂对手，被击中的人眩晕2秒。'),
    NewSkill(9472, '火遁·豪火球之术', 'great_fireball', 560, (0.5, 0.7), dict(type=POISON, valueBase=5, timeBase='10000', valueMax=5000),
             '口中吐出巨大的火球，被击中的人被烧伤，10秒内每秒损失5%的生命。'),
    NewSkill(9473, '昼虎', 'hirudora', 700, (0.5, 0.65), dict(type=STUN, valueBase=0, timeBase='3000'),
             '把空气压缩成一头猛虎冲向对手，被击中的人被震晕3秒。'),
    NewSkill(9474, '雷遁·麒麟', 'kirin', 700, (0.5, 0.93), dict(type=SLOW_ATTACK, valueBase=30, timeBase='10000', valueMax=100),
             '召来雷电化成的麒麟从天而降，被击中的人被电麻，攻击速度降低30%，持续10秒。'),
)
GAIN_TEXT = '鸣人影分身、佐助、迈特凯使用'

# monster template -> ((skill, rate), ...) added to its skills; 2100170 swaps 风遁·真空玉 (4001002) for the new 螺旋手里剑
CLONE, MAITO_GAI, SASUKE_CURSE_MARK, SASUKE_WANDERER = 2_100_170, 2_100_103, 2_100_119, 2_100_120
VACUUM_ORB = 4_001_002
ADDED = {MAITO_GAI: ((9473, 14),), SASUKE_CURSE_MARK: ((9472, 14), (9474, 14)), SASUKE_WANDERER: ((9472, 14), (9474, 14))}
SWAPPED = {CLONE: (VACUUM_ORB, 9471)}


def pictures_of(skill: NewSkill) -> list[Image.Image]:
    paths = sorted((ART / skill.art).glob('frame-*.png'))
    if len(paths) < len(KEPT_FRAMES):
        raise ValueError(f'frames of {skill.art} are missing')
    return [Image.open(paths[index]).convert('RGBA').resize((skill.size, skill.size), Image.Resampling.LANCZOS) for index in KEPT_FRAMES]


def skill_record(table, skill: NewSkill) -> tuple:
    record = story.clone(fields(table)[SOURCE_SKILL])
    bundle = f'Skill_000_skill_{skill.skill_id:07d}_hit_0'
    pictures = {f'{bundle}_{index}': picture for index, picture in enumerate(pictures_of(skill))}
    origin = obj(x=round(skill.size * skill.anchor[0]), y=round(skill.size * skill.anchor[1]))
    frames = {str(index): obj(value=obj(swfName=bundle, className=name), origin=story.clone(origin), delay=FRAME_DELAY)
              for index, name in enumerate(pictures)}
    put(fields(record)['hit'], '0', obj(**frames))
    info = fields(record)['info']
    effect = fields(fields(info)['type_attack'])['effect']
    for key, value in {'valueLevel': 0, 'timeLevel': 0, **skill.effect}.items():
        put(effect, key, value)
    desc = fields(info)['desc']
    put(desc, 'name', skill.name)
    put(desc, 'range', SKILL_RANGE)
    return record, f'swf/Skill/{bundle}.swf', bundles.compile_swf(bundle, pictures)


def add_skills(root) -> dict:
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    swfs = {}
    for skill in SKILLS:
        key = f'{skill.skill_id:07d}'
        if key in fields(table):
            raise ValueError('Skill id already used')
        record, path, body = skill_record(table, skill)
        put(table, key, record)
        swfs[path] = body
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', {f'{skill.skill_id:07d}': dict(name=skill.name, desc=f'效果说明：{skill.text}', buffDesc=skill.text,
                                                                  gain=GAIN_TEXT) for skill in SKILLS})
    return swfs


def give_to_bosses(root) -> None:
    mobs = root['Mob']
    for template_id in {*ADDED, *SWAPPED}:
        record = unpack(fields(mobs)[str(template_id)])
        table = fields(fields(record)['info'])['skill']
        rows = [fields(table)[key] for key in sorted(fields(table), key=int)]
        if template_id in SWAPPED:
            old, new = SWAPPED[template_id]
            matching = [row for row in rows if fields(row)['skill'] == old]
            if len(matching) != 1:
                raise ValueError(f'{template_id}: expected one row of skill {old}')
            put(matching[0], 'skill', new)
        level = fields(rows[-1])['level']
        for skill_id, rate in ADDED.get(template_id, ()):
            put(table, str(max(int(key) for key in fields(table)) + 1),
                obj(stance='attack2', skill=skill_id, skillRate=rate, level=level, attackAfter=800))
        put(mobs, str(template_id), story.pack(record))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs = add_skills(root)
    give_to_bosses(root)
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
