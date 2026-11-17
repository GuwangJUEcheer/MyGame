"""Stage Sasuke's three-phase school trial and Naruto's bonus album card.

Uses existing transformation-card animations, without replacing any SWFs.
Build by default; install reviewed candidates with --apply.
"""
from __future__ import annotations

import argparse
from datetime import datetime
import hashlib
import json
from pathlib import Path
import shutil
import zlib

from PIL import Image, ImageDraw, ImageFont

import amf3rt as amf
from build_iwagakure_art import art_from_swf
from patch_tsuchikage_model import fields, obj, put, unpack

ROOT = Path(__file__).resolve().parents[2]
LIVE = ROOT / 'www/act_web_nya_208_isolated'
AUDIT = ROOT / 'output/sasuke-trial-audit'
BASELINE = AUDIT / 'baseline'
CANDIDATE = AUDIT / 'candidate'
EVENT_ID = '15'
GROUP_ID = 10
PHASES = (
    (5200200, 10000003, 100, 100000, 100000000, '【试炼】宇智波佐助'),
    (5200201, 10000044, 110, 200000, 200000000, '【试炼】天之咒印佐助'),
    (5200202, 10000114, 150, 300000, 300000000, '【试炼】博人传佐助'),
)
SPIRITS = tuple(range(15022001, 15022013))
FRAGMENTS = tuple(range(16000110, 16000116))
ACTIONS = {'stand': 'stand', 'move': 'walk', 'attack1': 'attack', 'attack2': 'stab2',
           'hit1': 'hit', 'die1': 'dead', 'jump': 'jump'}


def digest(data):
    return hashlib.sha256(data).hexdigest()


def clone(node):
    return amf.Parser(amf.write(node)).value()


def build():
    baseline = (BASELINE / 'GameData.dat').read_bytes()
    if baseline != (LIVE / 'dat/GameData.dat').read_bytes():
        raise ValueError('Live GameData changed; review the new baseline first')
    container = amf.Parser(baseline).value()
    root = fields(container)
    mobs, strings, huodong = root['Mob'], root['String'], root['Huodong']
    mob_strings = unpack(fields(strings)['Mob'])
    previews = []
    for mob_id, face, level, attack, hp, name in PHASES:
        if str(mob_id) in fields(mobs):
            raise ValueError('Occupied monster ID: ' + str(mob_id))
        monster = clone(unpack(fields(mobs)['5200019']))
        character = fields(unpack(fields(root['M_Char'])[str(face)]))
        art = art_from_swf((LIVE / f'swf/Char/Char_{face}.swf').read_bytes())
        for target, source in ACTIONS.items():
            animation = obj()
            for key, frame in fields(character[source]).items():
                frame = fields(frame)
                body = fields(frame['body'])
                image = art[fields(body['value'])['className']]
                left, top, right, bottom = image.getchannel('A').getbbox()
                origin = fields(body['origin'])
                ox, oy = origin['x'], origin['y']
                put(animation, key, obj(value=body['value'], origin=body['origin'], delay=frame['delay'],
                    lt=obj(x=left-ox, y=top-oy), rb=obj(x=right-ox, y=bottom-oy),
                    head=obj(x=round((left+right)/2-ox), y=round(top+(bottom-top)/4-oy))))
            put(monster, target, animation)
        info = fields(monster)['info']
        for key, value in dict(maxHP=hp, atk=attack, level=level, exp=10000, firstAttack=1,
                               areaChase=999, fixDamage=0, speed=220, canJump=1).items():
            put(info, key, value)
        put(info, 'portrait', fields(character['info'])['portrait'])
        skills = obj(**{
            '0': obj(attackAfter=600, level=1, skillRate=35, skill=8000, stance='attack1'),
            '1': obj(attackAfter=600, level=1, skillRate=35, skill=8000, stance='attack2'),
            '2': obj(attackAfter=600, level=level, skillRate=30, skill=3001001, stance='attack2'),
        })
        if mob_id == PHASES[-1][0]:
            put(skills, '3', obj(attackAfter=900, level=level, skillRate=20, skill=4005, stance='attack2'))
        put(info, 'skill', skills)
        put(mobs, str(mob_id), zlib.compress(amf.write(monster)))
        put(mob_strings, str(mob_id), obj(name=name))
        previews.append((name, art[f'Char_{face}_stand_0_body'], level, attack, hp))
    put(strings, 'Mob', zlib.compress(amf.write(mob_strings)))
    events = unpack(fields(huodong)['monster'])
    if EVENT_ID in fields(events):
        raise ValueError('Occupied activity ID: ' + EVENT_ID)
    for key in ('8', '9', '10'):
        put(fields(events)[key], 'bonusCardCount', 1)
    event = clone(fields(events)['8'])
    phase_rewards = obj()
    for phase_index, (mob_id, *_) in enumerate(PHASES):
        base_drops = [
            obj(itemId=1210362, count=1, prob10000=10000),
            obj(itemId=11000160, count=10, prob10000=10000),
            obj(itemId=16000053, count=1, prob10000=10000),
            obj(itemId=15029001, count=5, prob10000=10000),
            *[obj(kind='money', count=10000, prob10000=10000) for _ in range(10)],
        ]
        reward = obj(drops=obj(**{str(i): row for i, row in enumerate(base_drops)}), cardCount=10)
        if phase_index > 0:
            put(reward, 'spiritItems', obj(**{str(i): item for i, item in enumerate(SPIRITS)}))
            put(reward, 'spiritCount', 99)
            put(reward, 'fragmentItems', obj(**{str(i): item for i, item in enumerate(FRAGMENTS)}))
            put(reward, 'fragmentCount', 4)
        put(phase_rewards, str(mob_id), reward)
    for key, value in dict(
        huodongId=GROUP_ID, channel=2, spawnCount=1, spawnAll=0, firstAttack=1,
        mobs=obj(**{'0': PHASES[0][0]}), maps=obj(**{'0': 100010000}),
        phases=obj(**{str(index): row[0] for index, row in enumerate(PHASES)}),
        bonusCardCount=0, phaseRewards=phase_rewards,
        beginNotice='【佐助的试炼】开始啦！2线忍者学校迎战佐助，100/110/150级三种形态，每阶段都有奖励！',
        text='恭喜#name#完成佐助的试炼，击败普通、天之咒印和博人传三种形态！',
        notice=obj(bossTime='距佐助的试炼还有'),
    ).items():
        put(event, key, value)
    put(events, EVENT_ID, event)
    put(huodong, 'monster', zlib.compress(amf.write(events)))
    notices = unpack(fields(huodong)['pubnotice'])
    daily = fields(notices)['daily']
    next_id = max(int(key) for key in fields(daily)) + 1
    for index, (clock, text) in enumerate((
        ('18:25', '【佐助的试炼】将于18:30开始，前往2线忍者学校，挑战佐助的三种形态！'),
        ('18:30', '【佐助的试炼】开始啦！前往2线忍者学校，依次挑战普通佐助、天之咒印佐助、博人传佐助！'),
    )):
        template = clone(fields(daily)['26'])
        put(template, 'timePoint', clock)
        put(template, 'text', text)
        put(daily, str(next_id + index), template)
    put(huodong, 'pubnotice', zlib.compress(amf.write(notices)))
    data = amf.write(container)
    (CANDIDATE / 'dat').mkdir(parents=True, exist_ok=True)
    (CANDIDATE / 'dat/GameData.dat').write_bytes(data)
    manifest = json.loads((BASELINE / 'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
    manifest['runtimeGameDataSha256'] = digest(data)
    overlay = 'sasuke-three-stage-school-trial-and-naruto-album-card'
    if overlay not in manifest['projectOverlays']:
        manifest['projectOverlays'].append(overlay)
    (CANDIDATE / 'nya211-gamedata-authority.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')
    canvas = Image.new('RGB', (810, 290), '#b8bec5')
    draw = ImageDraw.Draw(canvas)
    font = ImageFont.truetype('C:/Windows/Fonts/msyh.ttc', 18)
    for i, (name, image, level, attack, hp) in enumerate(previews):
        image = image.crop(image.getchannel('A').getbbox())
        image.thumbnail((250, 185), Image.Resampling.LANCZOS)
        canvas.paste(image, (i*270+(270-image.width)//2, 195-image.height), image)
        draw.text((i*270+12, 205), name, font=font, fill='#162235')
        draw.text((i*270+12, 238), f'Lv{level}  攻击{attack//10000}万  血量{hp//100000000}亿', font=font, fill='#162235')
    canvas.save(AUDIT / 'sasuke-trial-preview.jpg')
    print('Built trial candidate:', digest(data))


def install():
    for relative in ('dat/GameData.dat', 'nya211-gamedata-authority.json'):
        if (LIVE / relative).read_bytes() != (BASELINE / Path(relative).name).read_bytes():
            raise ValueError('Live data changed since baseline: ' + relative)
    backup = ROOT / 'backups' / datetime.now().strftime('sasuke-naruto-trials-%Y%m%d-%H%M%S')
    backup.mkdir(parents=True, exist_ok=False)
    records = []
    files = [(file, LIVE / file.relative_to(CANDIDATE)) for file in CANDIDATE.rglob('*') if file.is_file()]
    for source, target in files:
        relative = target.relative_to(ROOT)
        saved = backup / relative
        saved.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(target, saved)
        records.append(dict(path=relative.as_posix(), existed=True, before_sha256=digest(saved.read_bytes()), after_sha256=digest(source.read_bytes())))
    for relative in ('tools/fake_flash_server.py', 'tools/test_boss_lifecycle.py'):
        saved = backup / relative
        saved.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(BASELINE / Path(relative).name, saved)
        records.append(dict(path=relative, existed=True, before_sha256=digest(saved.read_bytes()), after_sha256=digest((ROOT/relative).read_bytes())))
    (backup / 'files.json').write_text(json.dumps(records, indent=2), encoding='utf-8')
    # Reuse the checked, path-bounded restoration format; no earlier backup is modified.
    rollback = (ROOT / 'backups/tail-beasts-and-team7-20261114-235202/restore.ps1').read_text(encoding='utf-8-sig')
    rollback = rollback.replace('Tail beasts and Team 7 restored.', 'Sasuke and Naruto trials restored.')
    (backup / 'restore.ps1').write_text(rollback, encoding='utf-8-sig')
    for source, target in files:
        staged = target.with_suffix(target.suffix + '.trial.tmp')
        shutil.copy2(source, staged)
        staged.replace(target)
    print('Installed; rollback:', backup / 'restore.ps1')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    args = parser.parse_args()
    install() if args.apply else build()
