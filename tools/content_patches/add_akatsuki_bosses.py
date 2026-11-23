"""Five more 晓 members as bosses, and 晓组织出没: a daily random boss event with one of them.

  2100148 角都   2100149 飞段   2100150 大蛇丸   2100151 小南·式纸   2100152 宇智波鼬·晓     (levels 186-192)
  角都 and 飞段 are clones of the fire temple's bosses (2100025, 2100026) and keep their painted art; the other three are
  built from the transform cards' player models, like the other human bosses of the story arcs

晓组织出没 (Huodong.monster row 18, group 13) runs every two hours from 10:15 to 22:15 for half an hour. Each round the
server picks one of the sixteen members below at random and one of eleven world maps at random (the same for every player
of the round) and announces both to everyone (see FakeFlashSession._announce_random_boss_round):

  the five above and the earlier 晓 bosses: 迪达拉 鬼鲛·鲛肌 小南 赤砂之蝎 宇智波鼬 and 佩恩 天道 / 畜生道 / 修罗道 / 地狱道,
  黑绝 and 橙面具带土

Missing yet (no player model and no painted art): 佩恩 人间道 / 饿鬼道 and 外道·长门.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_five_kage_battlefield as battlefield
import add_four_war_zone as zone
import add_turtle_island as turtle
from add_elites_and_field_bosses import FieldBoss
from add_turtle_island import Arc
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'akatsuki-bosses-and-random-event-v1'
FIRE, WATER, WIND, THUNDER = zone.FIRE, zone.WATER, zone.WIND, zone.THUNDER
RESPAWN_SECONDS = 900

# (id, name, model face (0: keep the painted art of the source), height, level, HP in millions, attack in thousands,
#  defence in thousands, class jutsu, own skills (skill, rate))
NEW_BOSSES = (
    (2100148, '【BOSS】角都', 0, 135, 188, 700, 1400, 320, THUNDER, ((9434, 16), (9431, 12))),
    (2100149, '【BOSS】飞段', 0, 135, 187, 650, 1300, 300, WIND, ((9426, 16), (9421, 12))),
    (2100150, '【BOSS】大蛇丸', 10_000_011, 135, 186, 650, 1300, 300, (*WIND, *WATER), ((9440, 16), (9424, 10))),
    (2100151, '【BOSS】小南·式纸', 10_000_043, 135, 189, 720, 1450, 310, WIND, ((9424, 16), (9432, 10))),
    (2100152, '【BOSS】宇智波鼬·晓', 10_000_008, 135, 192, 900, 1800, 400, FIRE, ((9444, 18), (9427, 12))),
)
PAINTED_SOURCE = {2_100_148: 2_100_025, 2_100_149: 2_100_026}      # the fire temple's 角都 and 飞段
ARCS = tuple(
    Arc(FieldBoss(i, name, '', height, level, dict(maxHP=hp * 1_000_000, atk=atk * 1000, bsk=2_500, exp=hp * 1_800, **{'def': df * 1000}),
                  jutsu, RESPAWN_SECONDS, (), 0.5),
        face, rows)
    for i, name, face, height, level, hp, atk, df, jutsu, rows in NEW_BOSSES
)
NEW_IDS = tuple(row[0] for row in NEW_BOSSES)

EARLIER_MEMBERS = (2_100_139, 2_100_104, 2_100_109, 2_100_112, 2_100_113, 2_100_108, 2_100_114, 2_100_115, 2_100_116,
                   2_100_096, 2_100_090)
MEMBERS = (*NEW_IDS, *EARLIER_MEMBERS)

EVENT_ROW, GROUP_ID = '18', 13
TIME_POINTS = '10:15,12:15,14:15,16:15,18:15,20:15,22:15'
DURATION_SECONDS = 1_800
MAPS = (102_020_000, 103_020_000, 104_030_000, 105_010_000, 106_010_000, 107_010_000, 108_010_000, 109_010_000,
        100_000_000, 114_040_000, 113_010_000)
BEGIN_NOTICE = '【晓组织出没】晓组织的成员出现在忍界的某处，击败他可以获得丰厚的奖励！'
KILL_NOTICE = '恭喜#name#击败了#boss#，晓组织的这次行动失败了，爆出了海量奖励'
FORE_NOTICE = '【晓组织出没】晓组织的成员将于#time#出没在忍界，请各位忍者做好准备！'


def painted_clone(root, arc: Arc, source: int) -> None:
    """A boss that keeps the painted animations of an existing one (its records name the art by the swf, so none is copied)."""
    boss = arc.boss
    kage = battlefield.Kage(boss.template_id, boss.name, boss.level, boss.stats, source, boss.jutsu, 0)
    record = story.clone(unpack(fields(root['Mob'])[str(source)]))
    battlefield.set_stats(record, kage)
    info = fields(record)['info']
    put(info, 'firstAttack', 0)
    put(info, 'skill', obj(**{'0': obj(stance='attack1', skill=8000, skillRate=turtle.PLAIN_ATTACK_WEIGHT, level=1, attackAfter=600)}))
    battlefield.add_jutsu(record, kage)
    table = fields(info)['skill']
    index = max(int(key) for key in fields(table)) + 1
    for skill_id, rate in arc.rows:
        put(table, str(index), obj(stance='attack2', skill=skill_id, skillRate=rate, level=boss.level, attackAfter=800))
        index += 1
    put(root['Mob'], str(boss.template_id), story.pack(record))


def add_bosses(root) -> dict:
    swfs = turtle.add_bosses(root, tuple(arc for arc in ARCS if arc.face), None)
    painted = [arc for arc in ARCS if not arc.face]
    for arc in painted:
        painted_clone(root, arc, PAINTED_SOURCE[arc.boss.template_id])
    story.add_names(root, 'Mob', {arc.boss.template_id: dict(name=arc.boss.name) for arc in painted})
    return swfs


def event_row():
    return obj(
        timePoint=TIME_POINTS, lastTime=DURATION_SECONDS, text=KILL_NOTICE, beginNotice=BEGIN_NOTICE, forenotice=FORE_NOTICE,
        mobs=obj(**{str(index): template for index, template in enumerate(MEMBERS)}),
        maps=obj(**{str(index): map_id for index, map_id in enumerate(MAPS)}),
        firstAttack=0, huodongId=GROUP_ID, dropTrade=1, spawnCount=1, spawnAll=0,
        notice=obj(beginNotice=BEGIN_NOTICE, bossTime='距晓组织出没还有', foreNotice=FORE_NOTICE),
    )


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    if any(str(template) in fields(root['Mob']) for template in NEW_IDS):
        raise ValueError('Template ids are already used')
    swfs = add_bosses(root)
    monster = unpack(fields(root['Huodong'])['monster'])
    if EVENT_ROW in fields(monster):
        raise ValueError('The event row is already used')
    put(monster, EVENT_ROW, event_row())
    put(root['Huodong'], 'monster', story.pack(monster))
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
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs')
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
