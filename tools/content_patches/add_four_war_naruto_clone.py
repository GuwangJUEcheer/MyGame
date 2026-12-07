"""【四战】鸣人影分身: a sage-mode Naruto clone that stays in the world, changing map every half hour, and hunts the players who carry crime.

  【四战】鸣人影分身       2100170  50 million life, 1,000,000 attack and defence; art of 终极鸣人. 风遁·螺旋丸, 螺旋丸, 风遁·真空玉 and the new
                          仙法·超大玉螺旋丸; at 75%, 50% and 25% life he calls two 九尾分身 (the server: BOSS_SUMMONS).
  【四战】鸣人影分身·九尾  2100171  what he turns into when he falls: his own numbers plus 九喇嘛's plus 500,000 each; art of 九尾九喇嘛.
                          Its death pays the rewards below.
  9470 仙法·超大玉螺旋丸   the 螺旋丸 picture made five times as large (ten times was a 38 MB picture), every fourth frame of it
  event 19                runs back to back every half hour (a new round, and so a new map from the 44 below, as the old one ends), so he is
                          always somewhere; the maps are the fields that the 大蛇丸分身 does not use.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct

from PIL import Image

import add_nine_tails_chaos as bundles
import add_sage_kabuto as sage
import build_fire_temple_gameplay as story
from build_purple_susanoo import class_names
from gen_gear_icons import decode_bitmap
from patch_tsuchikage_model import fields, obj, put, read_swf, unpack

LIVE = story.LIVE
MARKER = 'four-war-naruto-clone-v1'
CLONE, NINE_TAILS = 2_100_170, 2_100_171
CLONE_NAME, NINE_TAILS_NAME = '【四战】鸣人影分身', '【四战】鸣人影分身·九尾'
CLONE_ART, NINE_TAILS_ART = 2_100_137, 2_100_145       # 终极鸣人, 九尾九喇嘛
KURAMA = 2_100_060                                      # 九喇嘛: the numbers he adds
CLONE_STATS = dict(maxHP=50_000_000, atk=1_000_000, **{'def': 1_000_000})     # what he really has in the game (see BOSS_STAT_PERCENT)
POTENTIAL = 500_000
BOSS_STAT_PERCENT = 80      # fake_flash_server cuts every boss's authored life, attack and defence to this share, so the data holds 1 / 0.8 of them

RASENGAN, WIND_RASENGAN, VACUUM_ORB, TAILED_BEAST_BOMB, BIG_RASENGAN = 9_443, 4_001_001, 4_001_002, 9_435, 9_470
SOURCE_SKILL = '0009443'
SCALE = 5
KEPT_FRAMES = range(0, 16, 4)
FRAME_DELAY = 240
BIG_RANGE = 8
BIG_RASENGAN_TEXT = '仙人模式的鸣人把螺旋丸放大了好几倍，砸向对手，被击中的人眩晕2秒。'

CLONE_KIT = ((WIND_RASENGAN, 'attack2', 20), (RASENGAN, 'attack2', 16), (VACUUM_ORB, 'attack2', 12), (BIG_RASENGAN, 'attack2', 10))
NINE_TAILS_KIT = ((TAILED_BEAST_BOMB, 'attack2', 16), (WIND_RASENGAN, 'attack2', 14), (RASENGAN, 'attack2', 12))

EVENT_ID, EVENT_TEMPLATE_ID, HUODONG_ID = '19', '18', 14
ROUND_SECONDS = 1_800
CLOCKS = ','.join(f'{hour:02d}:{minute:02d}' for hour in range(24) for minute in (0, 30))
MAPS = (
    101020000, 101030000, 101040000, 102010000, 102030000, 103010000, 103030000, 104010000, 104020000, 104040000, 105020000, 105030000,
    105040000, 106020000, 106030000, 106040000, 107020000, 107030000, 107040000, 108020000, 108030000, 108040000, 109020000, 109030000,
    109040000, 110010000, 110020000, 110030000, 110040000, 111010000, 111020000, 111030000, 111040000, 112010000, 112020000, 112030000,
    112040000, 112050000, 113020000, 113030000, 113040000, 114010000, 114020000, 114030000,
)
NOTICES = dict(
    text='恭喜#name#击败了四战鸣人影分身和他变成的九尾，爆出了海量奖励',
    begin='【四战鸣人影分身】出现在忍界的某处，他会攻击有罪恶值的人，击败他和他变成的九尾可以获得海量奖励！',
    fore='【四战鸣人影分身】将于#time#换到下一张地图，请做好准备！',
    countdown='距四战鸣人影分身换图还有',
    change_talk='鸣人影分身：想不到你们能逼我到这一步……九尾，借我你的力量！',
    change_notice='【四战鸣人影分身】被击败了，他借来九尾的力量，变成了九尾，击败他可以获得海量奖励！',
)

# the one reward table of the 九尾 form's death: item -> count
YUANBAO_BAGS = 10
COUPON_ITEMS = (11000527, 11000148, 11000161, 11000149, 11000493, 11000464, 11000162, 11000150, 11000499, 11000163, 11000169, 11000484,
                11000405, 11000156, 11000151, 11000445, 11000319, 11000374, 11000373, 11000353)   # 15 .. 8888 点券: twenty kinds
FIXED_REWARDS = (
    (15_023_001, 1),      # 通灵潜力符
    (16_000_178, 1),      # 尾兽残魂(九尾)
    (15_026_008, 1),      # 阅历丹（爆）
    (16_000_036, 10),     # 手里剑替身木桩
    (16_000_032, 10),     # 手里剑木桩
)
YUANBAO_BAG = 15_050_001


def reward_rows() -> list[dict]:
    items = [*FIXED_REWARDS, *((coupon, 1) for coupon in COUPON_ITEMS), *((YUANBAO_BAG, 1) for _ in range(YUANBAO_BAGS))]
    return [dict(itemId=item_id, count=count, prob10000=10_000) for item_id, count in items]



# --- the 仙法·超大玉螺旋丸 picture -----------------------------------------------------------

def source_pictures() -> dict[str, Image.Image]:
    _, tags = read_swf((LIVE / f'swf/Skill/Skill_000_skill_{SOURCE_SKILL}_hit_0.swf').read_bytes())
    names = class_names(tags)
    return {names[struct.unpack_from('<H', payload)[0]]: decode_bitmap(code, payload)[1] for code, payload in tags if code in (35, 36)}


def add_big_rasengan(root) -> dict:
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    key = f'{BIG_RASENGAN:07d}'
    if key in fields(table):
        raise ValueError('Skill id already used')
    record = story.clone(fields(table)[SOURCE_SKILL])
    frames = fields(fields(fields(record)['hit'])['0'])
    pictures = source_pictures()
    old_class = f'Skill_000_skill_{SOURCE_SKILL}_hit_0'
    bundle = f'Skill_000_skill_{key}_hit_0'
    kept = [(index, fields(fields(frames[str(index)])['origin']), pictures[f'{old_class}_{index}']) for index in KEPT_FRAMES]
    # every frame is cut to the box that holds the ball in any of them, so the empty margins are not made ten times larger
    boxes = [picture.getchannel('A').point(lambda value: 255 if value > 8 else 0).getbbox() for _, _, picture in kept]
    left, top = min(box[0] for box in boxes if box), min(box[1] for box in boxes if box)
    right, bottom = max(box[2] for box in boxes if box), max(box[3] for box in boxes if box)
    new_frames, new_pictures = {}, {}
    for position, (index, origin, picture) in enumerate(kept):
        class_name = f'{bundle}_{position}'
        cut = picture.crop((left, top, right, bottom))
        new_pictures[class_name] = cut.resize((cut.width * SCALE, cut.height * SCALE), Image.Resampling.LANCZOS)
        new_frames[str(position)] = obj(value=obj(swfName=bundle, className=class_name),
                                        origin=obj(x=(origin['x'] - left) * SCALE, y=(origin['y'] - top) * SCALE), delay=FRAME_DELAY)
    put(fields(record)['hit'], '0', obj(**new_frames))
    desc = fields(fields(record)['info'])['desc']
    put(desc, 'name', '仙法·超大玉螺旋丸')
    put(desc, 'range', BIG_RANGE)
    put(table, key, record)
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', {key: dict(name='仙法·超大玉螺旋丸', desc=f'效果说明：{BIG_RASENGAN_TEXT}',
                                                buffDesc=BIG_RASENGAN_TEXT, gain='四战鸣人影分身使用')})
    return {f'swf/Skill/{bundle}.swf': bundles.compile_swf(bundle, new_pictures)}


# --- the two bodies ---------------------------------------------------------------------------

def authored(stats: dict) -> dict:
    """The numbers to write so that the game, which cuts a boss to BOSS_STAT_PERCENT, ends up with `stats`."""
    return {key: -(-value * 100 // BOSS_STAT_PERCENT) for key, value in stats.items()}


def mob_numbers(root, template_id: int) -> tuple[int, int, int]:
    """A monster's attack, defence and life as the game has them (a boss cut to BOSS_STAT_PERCENT)."""
    info = fields(unpack(fields(root['Mob'])[str(template_id)]))['info']
    return tuple(fields(info)[key] * BOSS_STAT_PERCENT // 100 for key in ('atk', 'def', 'maxHP'))


def nine_tails_stats(root) -> dict:
    """His numbers plus the 九尾's plus the potential: each of attack, defence and life added up."""
    kurama_attack, kurama_defence, kurama_life = mob_numbers(root, KURAMA)
    return dict(maxHP=CLONE_STATS['maxHP'] + kurama_life + POTENTIAL,
                atk=CLONE_STATS['atk'] + kurama_attack + POTENTIAL, **{'def': CLONE_STATS['def'] + kurama_defence + POTENTIAL})


def add_bodies(root) -> None:
    for template_id, name, art, stats, kit in (
        (CLONE, CLONE_NAME, CLONE_ART, CLONE_STATS, CLONE_KIT),
        (NINE_TAILS, NINE_TAILS_NAME, NINE_TAILS_ART, nine_tails_stats(root), NINE_TAILS_KIT),
    ):
        if str(template_id) in fields(root['Mob']):
            raise ValueError('Template id already used')
        put(root['Mob'], str(template_id), story.pack(sage.stat_record(root, sage.Figure(template_id, name, '', art, authored(stats), kit))))
    story.add_names(root, 'Mob', {CLONE: dict(name=CLONE_NAME), NINE_TAILS: dict(name=NINE_TAILS_NAME)})


# --- the event --------------------------------------------------------------------------------

def add_event(huodong) -> None:
    events = unpack(fields(huodong)['monster'])
    if EVENT_ID in fields(events):
        raise ValueError('The event id is already used')
    row = story.clone(fields(events)[EVENT_TEMPLATE_ID])
    notice = dict(beginNotice=NOTICES['begin'], bossTime=NOTICES['countdown'], foreNotice=NOTICES['fore'])
    changes = dict(initMobId=CLONE, changedMobId=NINE_TAILS, changeTalk=NOTICES['change_talk'], changeNotice=NOTICES['change_notice'])
    rewards = {str(NINE_TAILS): dict(drops={str(index): row for index, row in enumerate(reward_rows())})}
    for field, value in dict(
        text=NOTICES['text'], beginNotice=NOTICES['begin'], forenotice=NOTICES['fore'], timePoint=CLOCKS, lastTime=ROUND_SECONDS,
        huodongId=HUODONG_ID, firstAttack=0, spawnAll=0, spawnCount=1,
        mobs=bundles.to_obj({'0': CLONE}), maps=bundles.to_obj({str(index): map_id for index, map_id in enumerate(MAPS)}),
        notice=bundles.to_obj(notice), mobs_change=bundles.to_obj(changes), phaseRewards=bundles.to_obj(rewards),
    ).items():
        put(row, field, value)
    put(events, EVENT_ID, row)
    put(huodong, 'monster', story.pack(events))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs = add_big_rasengan(root)
    add_bodies(root)
    add_event(root['Huodong'])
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
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs', {name: len(body) for name, body in swfs.items()})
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
