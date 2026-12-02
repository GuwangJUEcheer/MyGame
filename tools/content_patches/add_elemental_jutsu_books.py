"""Players can learn the 26 elemental jutsu (9503-9528): a skill book for each, and the skill records get what a learnable skill needs.

Until now these jutsu were only the bosses' (add_elemental_jutsu.py, add_earth_jutsu.py). Each now has

  book    6000401-6000426, 《<jutsu>忍术书》, usable by every job (reqJob 0), the picture of the jutsu as its icon
  skill   open.reqLevel / open.reqBook, a chakra cost for each of the 100 levels, a cooldown, and the cast stance `stab1`

The damage stays what the server already sets for these ids (ELEMENTAL_JUTSU_DAMAGE_PERCENT, whatever the skill level), and so do the
debuffs and the five-element counters; only cost, cooldown, level and price depend on the kind of jutsu:

                      learn at   cooldown   chakra at level 1 (+2 per level)   book price
  伤害类 (the big)        80        8 s            40                          400,000
  控制类 (stun, slow)     65        6 s            30                          300,000
  持续伤害类 (poison)     60        5.5 s          28                          250,000
  削弱类 (weakening)      50        5 s            24                          200,000

The books are given in the 新服活动 gift page (save/activity_gifts.json) and dropped by world / elite Bosses (BOSS_ELEMENTAL_BOOK_CHANCE_PER_10K).
Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_earth_jutsu as earth
import add_elemental_jutsu as plan
import add_shield_ninjutsu as shields
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'elemental-jutsu-books-v1'
ALL_JUTSU = (*plan.JUTSU, *earth.EARTH)       # in the order of their books: 火 水 风 雷 木, then 土
BOOK_TEMPLATE = '06000054'                 # the 莲华 book: the shield books are made from it too
FIRST_BOOK = 6_000_401
SKILL_LEVELS = 100
CAST_STANCE = 'stab1'
GAIN = '忍术书可在新服活动礼包中获得，世界首领和精英首领也会掉落'
# kind -> (learn at level, cooldown seconds, chakra at level 1, chakra per level, book price)
TIERS = {
    '伤害类': (80, 8.0, 40, 2, 400_000),
    '控制类': (65, 6.0, 30, 2, 300_000),
    '持续伤害类': (60, 5.5, 28, 2, 250_000),
    '削弱类': (50, 5.0, 24, 2, 200_000),
}


def book_id_of(index: int) -> int:
    return FIRST_BOOK + index


def book_key(book_id: int) -> str:
    return f'{book_id:08d}'


def skill_key(skill_id: int) -> str:
    return f'{skill_id:07d}'


def make_learnable(record, book_id: int, tier: tuple) -> None:
    level, cooldown, mp_first, mp_step, _ = tier
    info = fields(record)['info']
    put(info, 'open', obj(reqLevel=level, reqBook=str(book_id)))
    put(info, 'consume', obj(**{str(number): mp_first + mp_step * (number - 1) for number in range(1, SKILL_LEVELS + 1)}))
    put(fields(info)['cool_down'], 'cdBase', cooldown)
    if 'action' not in fields(record):
        put(record, 'action', obj(**{'0': CAST_STANCE}))


def book_record(template, skill_id: int, book_id: int, tier: tuple):
    level, _, _, _, price = tier
    record = story.clone(template)
    put(fields(record)['spec'], 'skillid', skill_id)
    info = fields(record)['info']
    swf = f'JiNengShu_{book_key(book_id)}_info'
    put(info, 'icon', obj(value=obj(swfName=swf, className=f'{swf}_icon'), origin=obj(x=17, y=17), size=obj(height=34, width=34)))
    for field, value in dict(price=price, reqLevel=level, reqJob=0).items():
        put(info, field, value)
    return record


def book_strings(name: str, jutsu: plan.Jutsu, tier: tuple) -> dict:
    return dict(name=f'{name}忍术书', desc=f'使用后可习得《{name}》（需要{tier[0]}级）：{jutsu.text}')


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    books = root['JiNengShu']
    book_template = unpack(fields(books)[BOOK_TEMPLATE])
    swfs, book_names, skill_names = {}, {}, {}
    strings = unpack(fields(root['String'])['Skill'])
    for index, jutsu in enumerate(ALL_JUTSU):
        skill_id, name, _ = plan.EFFECTS[jutsu.stem]
        book_id, tier = book_id_of(index), TIERS[plan.kind_of(jutsu)]
        if book_key(book_id) in fields(books):
            raise ValueError('Book id already used')
        make_learnable(fields(table)[skill_key(skill_id)], book_id, tier)
        put(books, book_key(book_id), story.pack(book_record(book_template, skill_id, book_id, tier)))
        frames, _ = plan.frames_of(jutsu)
        swf = f'JiNengShu_{book_key(book_id)}_info'
        swfs[f'swf/JiNengShu/{swf}.swf'] = art.single_swf(shields.icon_image(frames[4]), f'{swf}_icon')
        book_names[book_id] = book_strings(name, jutsu, tier)
        existing = fields(strings)[skill_key(skill_id)]
        put(existing, 'gain', GAIN)
        put(strings, skill_key(skill_id), existing)
    put(root['String'], 'Skill', story.pack(strings))
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'JiNengShu', book_names)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swfs


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'book icons')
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
