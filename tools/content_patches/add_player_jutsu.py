"""Eight new offensive ninjutsu for the player, each putting a different status on the monster it hits.

  9451 火遁·业火灼烧 (火遁流)  poison: 2% of the target's life every second for 10 s
  9452 水遁·水牢缚 (水遁流)    stun 3 s
  9453 雷遁·雷鸣 (雷遁流)      the target's attack speed -50% for 10 s
  9454 风遁·真空刃 (风遁流)    the target's attack -30% for 10 s
  9455 土遁·地缚               the target's speed -70% for 6 s
  9456 木遁·寄生               the target's chakra is sealed for 12 s
  9457 阴遁·幻术               the target's evasion down for 10 s
  9458 影分身·爆              the target's defence -30% for 10 s

Each is learned from its own skill book (6000306-6000313, level 50), which the Tailed Beasts arc bosses drop; the books
are also put in a claimable gift (id 6100039) so they can be tried right away. The status chance is 60% at skill level 1
and grows 0.4% per level. The animations are painted by the image model (output/imagegen/tailed-arc).

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import dataclass

import add_five_kage_skills as kage_skills
import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack
import prepare_tailed_arc_art as briefs

LIVE = story.LIVE
MARKER = 'player-jutsu-eight-v1'
SHEETS = briefs.ART / 'originals'
TEMPLATE_SKILL, TEMPLATE_BOOK = '0003110', '06000026'     # a target-an-enemy status jutsu with a per-level chakra cost, and a skill book
BOOK_LEVEL, BOOK_PRICE = 50, 200_000
CHANCE_BASE, CHANCE_PER_LEVEL = 60, 0.4
RANGE = 2
GIFT_ID = 6_100_039
GIFT_FILE = LIVE.parents[1] / 'save/activity_gifts.json'
JOB_FIRE, JOB_WATER, JOB_THUNDER, JOB_WIND, ANY_JOB = 100, 200, 300, 400, 0


@dataclass(frozen=True)
class Jutsu:
    skill_id: int
    book_id: int
    stem: str
    name: str
    job: int
    debuff: tuple          # (status, strength or None, milliseconds)
    cooldown_s: int
    flavour: str
    what: str              # what the status does, in one line


JUTSU = (
    Jutsu(9451, 6000306, 'blazing-hell', '火遁·业火灼烧', JOB_FIRE, ('poison', 2, 10_000), 12,
          '漆黑的业火缠上对手，烧个不停。', '对手中了灼烧，10秒内每秒损失2%的生命'),
    Jutsu(9452, 6000307, 'water-prison-jutsu', '水遁·水牢缚', JOB_WATER, ('stun', None, 3_000), 20,
          '水化作牢笼，把对手关在里面。', '对手被困住，眩晕3秒'),
    Jutsu(9453, 6000308, 'thunder-roar', '雷遁·雷鸣', JOB_THUNDER, ('reduce_atk_speed', 50, 10_000), 15,
          '一声雷鸣震得对手手脚发麻。', '对手被电麻，攻击速度降低50%，持续10秒'),
    Jutsu(9454, 6000309, 'vacuum-blades', '风遁·真空刃', JOB_WIND, ('lose_eq_atk', 30, 10_000), 15,
          '无形的风刃划伤对手，让他提不起力气。', '对手的攻击降低30%，持续10秒'),
    Jutsu(9455, 6000310, 'earth-bind', '土遁·地缚', ANY_JOB, ('slow', 70, 6_000), 15,
          '岩石和土手牢牢抓住对手的脚。', '对手的移动速度降低70%，持续6秒'),
    Jutsu(9456, 6000311, 'wood-parasite', '木遁·寄生', ANY_JOB, ('lose_mp', 40, 12_000), 20,
          '树木寄生在对手身上，吸走他的查克拉。', '对手的查克拉被封住，12秒内无法使用忍术'),
    Jutsu(9457, 6000312, 'genjutsu-spiral', '阴遁·幻术', ANY_JOB, ('reduce_avd', None, 10_000), 15,
          '螺旋的幻象让对手看不清攻击的方向。', '对手的闪避降低，持续10秒'),
    Jutsu(9458, 6000313, 'shadow-clone-burst', '影分身·爆', ANY_JOB, ('lose_eq_def', 30, 10_000), 15,
          '影分身在对手身旁炸开。', '对手的防御降低30%，持续10秒'),
)


def skill_key(skill_id: int) -> str:
    return f'{skill_id:07d}'


def book_key(book_id: int) -> str:
    return f'{book_id:08d}'


def skill_record(jutsu: Jutsu, root, template_info, bundle: str, count: int, origin: tuple[int, int]):
    skill = kage_skills.KageSkill(jutsu.skill_id, jutsu.stem, jutsu.name, 'attack', 'body', jutsu.flavour, debuff=jutsu.debuff)
    record = kage_skills.skill_record(skill, root, bundle, count, origin)
    info = fields(record)['info']
    put(fields(info)['desc'], 'range', RANGE)
    put(info, 'cool_down', obj(cdBase=jutsu.cooldown_s))
    put(info, 'consume', story.clone(fields(template_info)['consume']))
    put(info, 'open', obj(reqLevel=BOOK_LEVEL, reqBook=str(jutsu.book_id)))
    trigger = fields(fields(info)['type_attack'])['trigger']
    put(trigger, 'probBase', CHANCE_BASE)
    put(trigger, 'probLevel', CHANCE_PER_LEVEL)
    return record


def book_record(template, jutsu: Jutsu, swf: str):
    record = story.clone(template)
    put(fields(record)['spec'], 'skillid', jutsu.skill_id)
    info = fields(record)['info']
    put(info, 'icon', obj(value=obj(swfName=swf, className=f'{swf}_icon'), origin=obj(x=17, y=17), size=obj(height=34, width=34)))
    for field, value in dict(price=BOOK_PRICE, reqLevel=BOOK_LEVEL, reqJob=jutsu.job).items():
        put(info, field, value)
    return record


def skill_strings(jutsu: Jutsu) -> dict:
    return dict(name=jutsu.name, buffDesc=jutsu.what, gain='击败尾兽篇的首领有机会获得秘籍',
                desc=f'效果说明：{jutsu.flavour}\r\n忍术作用：{jutsu.what}。\r\n'
                     f'命中几率：技能1级{CHANCE_BASE}%，每升一级增加{CHANCE_PER_LEVEL}%。')


def book_strings(jutsu: Jutsu) -> dict:
    return dict(name=f'{jutsu.name}忍术书', desc=f'使用后可习得《{jutsu.name}》：{jutsu.what}')


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root['Skill'])['000'])
    skill_table = fields(skills)['skill']
    books = root['JiNengShu']
    if any(skill_key(j.skill_id) in fields(skill_table) or book_key(j.book_id) in fields(books) for j in JUTSU):
        raise ValueError('Skill or book ids are already occupied')
    template_info = fields(fields(skill_table)[TEMPLATE_SKILL])['info']
    book_template = unpack(fields(books)[TEMPLATE_BOOK])
    swfs = {}
    for jutsu in JUTSU:
        skill = kage_skills.KageSkill(jutsu.skill_id, jutsu.stem, jutsu.name, 'attack', 'body', jutsu.flavour)
        pictures, origin, frames = kage_skills.frames_for(skill, SHEETS)
        bundle = f'Skill_000_skill_{skill_key(jutsu.skill_id)}_hit_0'
        put(skill_table, skill_key(jutsu.skill_id), skill_record(jutsu, root, template_info, bundle, len(pictures), origin))
        icon = kage_skills.shields.icon_image(frames[6])
        skill_swf, book_swf = f'Skill_000_skill_{skill_key(jutsu.skill_id)}', f'JiNengShu_{book_key(jutsu.book_id)}_info'
        put(books, book_key(jutsu.book_id), story.pack(book_record(book_template, jutsu, book_swf)))
        swfs[f'swf/Skill/{bundle}.swf'] = bundles.compile_swf(bundle, {f'{bundle}_{i}': p for i, p in enumerate(pictures)})
        swfs[f'swf/Skill/{skill_swf}.swf'] = art.single_swf(icon, f'{skill_swf}_icon')
        swfs[f'swf/JiNengShu/{book_swf}.swf'] = art.single_swf(icon, f'{book_swf}_icon')
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', {skill_key(j.skill_id): skill_strings(j) for j in JUTSU})
    story.add_names(root, 'JiNengShu', {j.book_id: book_strings(j) for j in JUTSU})
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swfs


def add_gift() -> None:
    """The eight books as one claimable gift in the 活动奖励 tab (skipped if it is already there)."""
    gifts = json.loads(GIFT_FILE.read_text(encoding='utf-8'))
    if any(gift['id'] == GIFT_ID for gift in gifts['gifts']):
        return
    gifts['gifts'].append({'id': GIFT_ID, 'name': '新忍术秘籍', 'desc': '八本新忍术的秘籍：业火灼烧、水牢缚、雷鸣、真空刃、地缚、寄生、幻术、影分身·爆。',
                           'items': [[j.book_id, 1] for j in JUTSU]})
    GIFT_FILE.write_text(json.dumps(gifts, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs')
    if not apply:
        print('validated; use --apply to write')
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    add_gift()
    print('applied')


if __name__ == '__main__':
    main()
