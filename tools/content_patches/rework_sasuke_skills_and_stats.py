"""佐助的试炼 with its own skills and stats for every phase.

  一阶段 小佐助     attack and defence 15000; the 火遁 and 雷遁 class skills (烈炎斩, 凤仙花之术, 火龙炎弹,
                    雷切, 雷球术, 千鸟流)
  二阶段 咒印佐助   attack and defence 50000; 天之咒印 and 地之咒印, plus the 火遁 / 雷遁 class skills
  三阶段 博人传佐助 attack and defence ten times phase two; 神罗天征 added to 地爆天星 / 月读 / 天照, and a much
                    greater appetite to attack: the big skills weigh far more than the plain hit, are
                    cast faster, and he strikes first

HP, levels, art, schedule and rewards stay as they are.
Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'sasuke-phase-skills-and-stats-v1'
PHASE_ONE, PHASE_TWO, PHASE_THREE = 5200200, 5200201, 5200202
LEVELS = {PHASE_ONE: 100, PHASE_TWO: 110, PHASE_THREE: 150}

PHASE_ONE_STAT, PHASE_TWO_STAT, PHASE_THREE_FACTOR = 15_000, 50_000, 10

FIRE = (1001001, 1001002, 1001003)             # 火遁·烈炎斩, 凤仙花之术, 火龙炎弹
LIGHTNING = (3001001, 3001002, 3001003)         # 雷遁·雷切, 雷球术, 千鸟流
HEAVEN_MARK, EARTH_MARK = 3002, 3003            # 天之咒印, 地之咒印
SHINRA_TENSEI, CHIBAKU_TENSEI = 4009, 4010      # 神罗天征, 地爆天星
CLASS_SKILL_RATE, MARK_RATE = 15, 25
STANCES = ('attack1', 'attack2')

# phase three's skill weights and cast delays (skill id: (rate, attackAfter ms)); the plain hit (8000) weighs little
PHASE_THREE_BIG_SKILLS = {
    CHIBAKU_TENSEI: (30, 900), 3204: (20, 700), 3205: (20, 700), 4005: (25, 700), 3001001: (20, 600),
}
PLAIN_HIT, PLAIN_HIT_RATE = 8000, 10
SHINRA_TENSEI_ROW = dict(stance='attack2', skill=SHINRA_TENSEI, skillRate=30, level=150, attackAfter=900, name='神罗天征',
                         hitRect=dict(lt=dict(x=-500, y=-300), rb=dict(x=500, y=300)))


def to_obj(value):
    return obj(**{key: to_obj(item) for key, item in value.items()}) if isinstance(value, dict) else value


def skill_rows(info):
    return fields(fields(info)['skill'])


def row_for(skill_id: int, level: int, rate: int, position: int, attack_after: int = 600) -> dict:
    return dict(stance=STANCES[position % 2], skill=skill_id, skillRate=rate, level=level, attackAfter=attack_after)


def add_skill_rows(info, rows: list[dict]) -> None:
    skills = fields(info)['skill']
    present = {fields(row).get('skill') for row in fields(skills).values()}
    next_index = max(int(key) for key in fields(skills)) + 1
    for row in (row for row in rows if row['skill'] not in present):
        put(skills, str(next_index), to_obj(row))
        next_index += 1


def class_skill_rows(level: int, skill_ids: tuple[int, ...]) -> list[dict]:
    return [row_for(skill, level, CLASS_SKILL_RATE, position) for position, skill in enumerate(skill_ids)]


def set_attack_and_defence(info, value: int) -> None:
    put(info, 'atk', value)
    put(info, 'def', value)


def rework_phase_one(info) -> None:
    set_attack_and_defence(info, PHASE_ONE_STAT)
    add_skill_rows(info, class_skill_rows(LEVELS[PHASE_ONE], FIRE + LIGHTNING))


def rework_phase_two(info) -> None:
    set_attack_and_defence(info, PHASE_TWO_STAT)
    level = LEVELS[PHASE_TWO]
    marks = [row_for(skill, level, MARK_RATE, position, attack_after=900)
             for position, skill in enumerate((HEAVEN_MARK, EARTH_MARK))]
    add_skill_rows(info, marks + class_skill_rows(level, FIRE + LIGHTNING))


def rework_phase_three(info) -> None:
    set_attack_and_defence(info, PHASE_TWO_STAT * PHASE_THREE_FACTOR)
    put(info, 'firstAttack', 1)
    add_skill_rows(info, [SHINRA_TENSEI_ROW])
    for row in skill_rows(info).values():
        skill_id = fields(row)['skill']
        if skill_id == PLAIN_HIT:
            put(row, 'skillRate', PLAIN_HIT_RATE)
        elif skill_id in PHASE_THREE_BIG_SKILLS:
            rate, attack_after = PHASE_THREE_BIG_SKILLS[skill_id]
            put(row, 'skillRate', rate)
            put(row, 'attackAfter', attack_after)


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already reworked')
    node = story.amf.Parser(raw).value()
    mobs = fields(node)['Mob']
    for phase, rework in ((PHASE_ONE, rework_phase_one), (PHASE_TWO, rework_phase_two), (PHASE_THREE, rework_phase_three)):
        record = unpack(fields(mobs)[str(phase)])
        rework(fields(record)['info'])
        put(mobs, str(phase), story.pack(record))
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
