"""多重影分身之术 (skill 9031) as an ordinary ninjutsu with the rules of the new version.

  cost         a third of the maximum chakra, no chakra essence (it was 35% and 900 essence)
  clones       four, each with a quarter of the caster's attributes (it was three with a tenth each), living ten minutes
               (it was 30 seconds), gone at once when one takes a lethal hit
  cooldown     ten minutes
  learning     its book (6000131) alone: the 影分身之术 is no longer a prerequisite
  behaviour    the clones go to the upper left, lower left, upper right and lower right quarters of the map and fight
               the monsters there by themselves; what they kill drops straight into the caster's bag and the experience
               is the caster's (see FakeFlashSession._zone_clone_target and _collect_clone_loot)

The book is also put in a claimable gift (id 6100040) so it can be learned right away.
Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'multi-shadow-clone-rework-v1'
SKILL_KEY = '0009031'
COOLDOWN_SECONDS = 600
BOOK_ID = 6_000_131
GIFT_ID = 6_100_040
GIFT_FILE = LIVE.parents[1] / 'save/activity_gifts.json'
DESCRIPTION = ('召唤4个由系统控制的影分身，平分自身的全部属性（每个分身只有自身属性的四分之一，其余都和你一样）。'
               '分身会自己前往地图的左上、左下、右上、右下四个区域打怪，背包与你共享：击杀的掉落直接进你的背包，经验也归你。'
               '分身受到致命伤害或10分钟后消失。消耗最大查克拉的三分之一，冷却10分钟，最多同时4个分身。')


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)

    skills = unpack(fields(root['Skill'])['000'])
    record = fields(fields(skills)['skill'])[SKILL_KEY]
    info = fields(record)['info']
    put(fields(info)['cool_down'], 'cdBase', COOLDOWN_SECONDS)
    put(info, 'consumeZqLevel', 0)
    put(fields(info)['open'], 'reqSkill', 0)
    put(root['Skill'], '000', story.pack(skills))

    names = unpack(fields(root['String'])['Skill'])
    put(fields(names)[SKILL_KEY], 'desc', DESCRIPTION)
    put(root['String'], 'Skill', story.pack(names))

    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result


def add_gift() -> None:
    gifts = json.loads(GIFT_FILE.read_text(encoding='utf-8'))
    if any(gift['id'] == GIFT_ID for gift in gifts['gifts']):
        return
    gifts['gifts'].append({'id': GIFT_ID, 'name': '多重影分身之术秘籍', 'desc': '使用后习得多重影分身之术：4个分身平分属性，自动去地图四个角打怪，背包共享。',
                           'items': [[BOOK_ID, 1]]})
    GIFT_FILE.write_text(json.dumps(gifts, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')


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
    add_gift()
    print('applied')


if __name__ == '__main__':
    main()
