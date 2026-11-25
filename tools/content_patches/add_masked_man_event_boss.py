"""The boss of 九尾之乱 is the masked man, not 九喇嘛 and his clones.

  【九尾之乱】面具男   2100165  level 180, wears the art of the orange-mask 带土; keeps five shields (砂之盾, 尘盾, 雷遁铠, 神威 and the new
                      水陣壁) and, as his life falls through 70% and 35%, calls a 大佛 (the server: BOSS_SUMMONS)
  【九尾之乱】大佛     2100166  level 180, a painted Thousand-Armed Buddha at half as big again as other bosses, not a boss itself
  9466 水陣壁          a shield: 80% less damage for 8 seconds (the server gives it its effect: KAGE_SHIELD_SKILLS)

The event itself (Friday 20:00 in 木叶, two hours) keeps its time and map; it now brings only the masked man, and its notices name him.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_five_kage_skills as kage_skills
import add_four_war_zone as zone
import add_nine_tails_chaos as chaos
import add_sage_kabuto as sage
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack
from prepare_masked_man_art import ART

LIVE = story.LIVE
MARKER = 'masked-man-nine-tails-event-v1'
SHEETS = ART / 'originals'
WATER_WALL = 9466
SHIELDS = (9402, 9404, 9407, 9411, WATER_WALL)       # 砂之盾, 尘盾, 雷遁铠, 神威, 水陣壁
SHIELD_RATE, TRUTH_SEEKING_ORBS_RATE = 10, 14
BUDDHA_BODY_HEIGHT = 330                              # other bosses stand about 210 high

MASKED_MAN = sage.Figure(
    2100165, '【九尾之乱】面具男', '', zone.OBITO_VERSIONS[0].template_id,
    dict(maxHP=900_000_000, atk=800_000, **{'def': 180_000}),
    (*sage.jutsu_rows(zone.FIRE), *((shield, 'attack2', SHIELD_RATE) for shield in SHIELDS),
     (zone.TRUTH_SEEKING_ORBS, 'attack2', TRUTH_SEEKING_ORBS_RATE)))
GREAT_BUDDHA = sage.Figure(
    2100166, '【九尾之乱】大佛', 'great-buddha', sage.SAGE_KABUTO.template_id,
    dict(maxHP=400_000_000, atk=650_000, **{'def': 200_000}),
    ((9406, 'attack2', 22), (9428, 'attack2', 16)))
FIGURES = (MASKED_MAN, GREAT_BUDDHA)
WATER_WALL_SKILL = kage_skills.KageSkill(
    WATER_WALL, 'water-wall', '水陣壁', 'shield', 'body', '以水遁筑起水之陣壁，8秒内受到的伤害减少80%。', buff=('damage_reduce', 80, 8))

NOTICES = dict(
    text='恭喜#name#在九尾之乱活动中成功击杀面具男，平息了九尾之乱，爆出海量奖励',
    beginNotice='【九尾之乱】活动开始啦，面具男放出了九尾，木叶村陷入混乱，请各位忍者迅速前往，守卫木叶村!',
    forenotice='【九尾之乱】活动将于#time#开始，请各位忍者尽快前往木叶村地图集结，击败面具男将获得海量奖励！',
)


def set_event_boss(huodong) -> None:
    events = unpack(fields(huodong)['monster'])
    row = fields(events)[chaos.NEW_EVENT_ID]
    for key, value in NOTICES.items():
        put(row, key, value)
    put(row, 'mobs', chaos.to_obj({'0': MASKED_MAN.template_id}))
    notice = fields(row)['notice']
    put(notice, 'beginNotice', NOTICES['beginNotice'])
    put(notice, 'foreNotice', NOTICES['forenotice'])
    put(huodong, 'monster', story.pack(events))


def patch(raw: bytes, manifest: dict, sheets=SHEETS):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    if any(str(figure.template_id) in fields(root['Mob']) for figure in FIGURES):
        raise ValueError('Template ids are already used')
    swfs = zone.add_skills(root, (WATER_WALL_SKILL,), sheets)
    put(root['Mob'], str(MASKED_MAN.template_id), story.pack(sage.stat_record(root, MASKED_MAN)))
    swfs.update(sage.figure_record(root, GREAT_BUDDHA, sheets, boss=0, body_height=BUDDHA_BODY_HEIGHT))
    story.add_names(root, 'Mob', {figure.template_id: dict(name=figure.name) for figure in FIGURES})
    set_event_boss(root['Huodong'])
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
