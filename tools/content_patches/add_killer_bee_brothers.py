"""雷影's brother 奇拉比 and the 八尾 he turns into.

  【召唤】奇拉比  summoned by 雷影 at half HP; the world Boss 奇拉比's art and the 雷影's 雷遁 skills
  【八尾】牛鬼    where 奇拉比 falls; the art of the third original tail beast (6000001), since the
                  client has no 八尾 picture of its own

Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'killer-bee-summon-and-eight-tails-v1'

LIGHTNING_SHADOW, KILLER_BEE = 2100022, 2200049
KILLER_BEE_SUMMON, EIGHT_TAILS, TAILED_BEAST_ART = 2100050, 2100051, 6000001
LIGHTNING_SKILL_IDS = (3111, 3121, 3131, 3141)    # the 雷影's own 雷遁 ninjutsu

BEE_STATS = dict(level=110, maxHP=40_000_000, atk=150_000, **{'def': 20_000})
EIGHT_TAILS_STATS = dict(level=120, maxHP=100_000_000, atk=250_000, boss=1, firstAttack=1, **{'def': 30_000})
NAMES = {KILLER_BEE_SUMMON: '【召唤】奇拉比', EIGHT_TAILS: '【八尾】牛鬼'}


def set_stats(record, stats: dict) -> None:
    info = fields(record)['info']
    for key, value in stats.items():
        put(info, key, value)


def lightning_skills(mobs):
    """The 雷影's skill rows for the 雷遁 ninjutsu, copied as they are."""
    skills = fields(fields(fields(unpack(fields(mobs)[str(LIGHTNING_SHADOW)]))['info'])['skill'])
    rows = [row for row in skills.values() if fields(row).get('skill') in LIGHTNING_SKILL_IDS]
    if len(rows) != len(LIGHTNING_SKILL_IDS):
        raise ValueError('the 雷影 does not have all four 雷遁 skills')
    return rows


def killer_bee_summon(mobs):
    record = story.clone(unpack(fields(mobs)[str(KILLER_BEE)]))
    set_stats(record, BEE_STATS)
    skills = fields(fields(record)['info'])['skill']
    next_index = max(int(key) for key in fields(skills)) + 1
    existing = {fields(row).get('skill') for row in fields(skills).values()}
    for offset, row in enumerate(row for row in lightning_skills(mobs) if fields(row)['skill'] not in existing):
        put(skills, str(next_index + offset), story.clone(row))
    return record


def eight_tails(mobs):
    record = story.clone(unpack(fields(mobs)[str(TAILED_BEAST_ART)]))
    set_stats(record, EIGHT_TAILS_STATS)
    return record


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    mobs = root['Mob']
    if any(str(template) in fields(mobs) for template in NAMES):
        raise ValueError('Template ids are already occupied')
    put(mobs, str(KILLER_BEE_SUMMON), story.pack(killer_bee_summon(mobs)))
    put(mobs, str(EIGHT_TAILS), story.pack(eight_tails(mobs)))
    story.add_names(root, 'Mob', {template: dict(name=name) for template, name in NAMES.items()})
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
