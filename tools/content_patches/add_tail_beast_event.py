"""尾兽来袭 (the Sunday 14:00 event in Konoha) with all nine tailed beasts, one of them at random each time.

The event used to bring only 一尾沙之守鹤. Now each round one of the nine arrives, chosen by the server from the round's
key (every channel and player sees the same beast):

  一尾 2100082   二尾 2100147   三尾 2100140   四尾 2100141   五尾 2100142
  六尾 2100143   七尾 2100144   八尾 2100106   九尾 2100145

They are the field bosses that already exist (levels 150-205, with their own jutsu and rewards). Each gets the 尾兽玉 skill
9435 for its attack list too (the 九尾 has it already), whose animation the server plays when the beast gathers the bomb
that hits the whole map (see FakeFlashSession._tick_tail_beast_bombs). The event's rows and the activity text change to say so.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_signature_skills as signature
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'tail-beast-event-v1'
EVENT_ROW = '12'
ACTIVITY_ROW = '19'
BEASTS = (2_100_082, 2_100_147, 2_100_140, 2_100_141, 2_100_142, 2_100_143, 2_100_144, 2_100_106, 2_100_145)
BOMB_SKILL = 9_435
BOMB_RATE = 4                       # beside the beast's own jutsu, the bomb is an occasional single-target throw too

BEGIN_NOTICE = '【尾兽来袭】活动开始啦，一尾到九尾中的一只尾兽已经暴走，它会凝聚尾兽玉轰击整个木叶，请各位忍者们迅速前往，守卫木叶村!'
KILL_NOTICE = '恭喜#name#在尾兽来袭活动中成功击杀#boss#，保卫了木叶村，爆出海量奖励'
OLD_ACTIVITY_SENTENCE = '每周日一尾沙之守鹤将暴走来袭'
NEW_ACTIVITY_SENTENCE = '每周日一尾到九尾中随机一只尾兽将暴走来袭，并会凝聚尾兽玉轰击全图'


def patch_event(root) -> None:
    table = unpack(fields(root['Huodong'])['monster'])
    row = fields(table)[EVENT_ROW]
    put(row, 'mobs', obj(**{str(index): template for index, template in enumerate(BEASTS)}))
    put(row, 'spawnAll', 0)
    put(row, 'text', KILL_NOTICE)
    put(row, 'beginNotice', BEGIN_NOTICE)
    put(fields(row)['notice'], 'beginNotice', BEGIN_NOTICE)
    put(root['Huodong'], 'monster', story.pack(table))


def patch_activity_text(root) -> None:
    table = unpack(fields(root['Etc'])['HuoDongAndFuBen'])
    row = fields(table)[ACTIVITY_ROW]
    description = fields(row)['desc']
    if OLD_ACTIVITY_SENTENCE not in description:
        raise ValueError('The activity text is not what this patch expects')
    put(row, 'desc', description.replace(OLD_ACTIVITY_SENTENCE, NEW_ACTIVITY_SENTENCE))
    put(root['Etc'], 'HuoDongAndFuBen', story.pack(table))


def give_bomb_skill(root) -> None:
    for template in BEASTS:
        table = fields(fields(unpack(fields(root['Mob'])[str(template)]))['info'])['skill']
        if not any(fields(entry).get('skill') == BOMB_SKILL for entry in fields(table).values()):
            signature.attach(root, template, BOMB_SKILL, BOMB_RATE)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    patch_event(root)
    patch_activity_text(root)
    give_bomb_skill(root)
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
