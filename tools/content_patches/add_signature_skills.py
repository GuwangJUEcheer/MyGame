"""A signature skill with its own effect for every zone / arc monster, elite and field boss, and the 元宝光 burst.

  9421-9432  one skill for each of the twelve ordinary monsters (their elites use the same one)
  9433-9440  one skill for each of the eight earlier field bosses (守财鼠, 黑绝, 十尾幼体, 神树根须巨像, 初代火影, 二代火影, 长门, 大蛇丸)
  9441       元宝光: shown for two seconds when a 元宝袋 is picked up (the server sends it as a zero-strength buff)

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_five_kage_skills as kage_skills
import add_four_war_zone as zone
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack
import prepare_signature_skill_art as briefs

LIVE = story.LIVE
MARKER = 'signature-skills-v1'
SHEETS = briefs.ART / 'originals'
MONSTER_RATE, BOSS_RATE = 24, 22
GROUND = {'root-spikes', 'ground-slam', 'root-slam'}      # these stand on the ground under the target

# skill id -> (status on the target, value or None for the game's own, milliseconds) and what it does, in words
EFFECT = {
    9421: (('poison', 3, 8000), '对手流血，8秒内每秒损失3%的生命。'),
    9422: (('stun', None, 2000), '对手被根须缠住，眩晕2秒。'),
    9423: (('lose_eq_def', 25, 10000), '对手的防御降低25%，持续10秒。'),
    9424: (('reduce_avd', None, 8000), '对手的闪避降低，持续8秒。'),
    9425: (('lose_mp', 30, 10000), '封住对手的查克拉，10秒内无法使用忍术。'),
    9426: (('lose_eq_atk', 25, 10000), '对手的攻击降低25%，持续10秒。'),
    9427: (('poison', 5, 6000), '对手被灼烧，6秒内每秒损失5%的生命。'),
    9428: (('stun', None, 2500), '对手被震晕2.5秒。'),
    9429: (('reduce_atk_speed', 30, 10000), '对手被电麻，攻击速度降低30%，持续10秒。'),
    9430: (('slow', 60, 4000), '对手移动速度降低60%，持续4秒。'),
    9431: (('lose_jump', None, 8000), '对手被夹住，8秒内无法跳跃。'),
    9432: (('reduce_bsk', None, 8000), '对手的暴击降低，持续8秒。'),
    9433: (('slow', 70, 4000), '满地的金币让对手移动变慢70%，持续4秒。'),
    9434: (('poison', 6, 10000), '对手中毒，10秒内每秒损失6%的生命。'),
    9435: (('stun', None, 3000), '对手被爆炸震晕3秒。'),
    9436: (('stun', None, 2500), '对手被砸得眩晕2.5秒。'),
    9437: (('lose_jump', None, 10000), '对手被木龙缠住，10秒内无法跳跃。'),
    9438: (('stun', None, 3500), '对手被困在水牢里，眩晕3.5秒。'),
    9439: (('slow', 80, 5000), '对手被引力拖住，移动速度降低80%，持续5秒。'),
    9440: (('poison', 5, 10000), '对手中蛇毒，10秒内每秒损失5%的生命。'),
}

TEXT = {
    9421: '白绝挥出利爪，撕出三道弧形的爪痕。', 9422: '大量根须从地下刺出，扎向对手。', 9423: '喷出一团混着死气的火球。',
    9424: '瞬间消失又现身，一刀劈出螺旋状的斩击。', 9425: '凝出黑球，射出一道黑色的冲击。', 9426: '挥动巨大的剑，劈出一道银色弯月。',
    9427: '结印后紫色火焰旋转着炸开。', 9428: '双拳砸向地面，冲击波沿地面扩散。', 9429: '拳头裹着雷电，一拳轰出。',
    9430: '水化成的鲨鱼跃起扑向对手。', 9431: '一对巨钳合拢，狠狠夹向对手。', 9432: '连续旋转踢出数道腿影。',
    9433: '洒出一阵金币雨。', 9434: '数根漆黑的长刺从身前扇形刺出。', 9435: '凝出一颗巨大的尾兽玉，爆炸扩散。',
    9436: '一对根须巨拳从天而降，砸向地面。', 9437: '木遁，一条由树干构成的巨龙扑向对手。', 9438: '水化为球，将对手困在其中。',
    9439: '巨大的黑球将碎石吸起，砸向对手。', 9440: '一条巨大的白蛇张开獠牙扑出。', 9441: '拾取元宝袋时迸发出金色的光。',
}
SKILLS = tuple(
    kage_skills.KageSkill(
        skill_id, stem, name, 'shield' if skill_id == 9441 else 'attack', 'feet' if stem in GROUND else 'body',
        TEXT[skill_id] + (EFFECT[skill_id][1] if skill_id in EFFECT else ''),
        buff=('add_atk', 0, 2) if skill_id == 9441 else (), debuff=EFFECT[skill_id][0] if skill_id in EFFECT else (),
    )
    for stem, (skill_id, name, _) in briefs.EFFECTS.items()
)
SIGNATURE_OF_MONSTER = {
    1000062: 9421, 1000063: 9422, 1000064: 9423, 1000065: 9424, 1000066: 9425, 1000067: 9426,
    1000068: 9427, 1000069: 9428, 1000078: 9429, 1000079: 9430, 1000080: 9431, 1000081: 9432,
}
ELITE_OF = {**{base: 1000070 + index for index, base in enumerate(range(1000062, 1000070))},
            **{base: 1000082 + index for index, base in enumerate(range(1000078, 1000082))}}
SIGNATURE_OF_BOSS = {2100095: 9433, 2100096: 9434, 2100097: 9435, 2100102: 9436, 2100098: 9437, 2100099: 9438,
                     2100100: 9439, 2100101: 9440}


def attach(root, template_id: int, skill_id: int, rate: int) -> None:
    record = unpack(fields(root['Mob'])[str(template_id)])
    info = fields(record)['info']
    table = fields(info)['skill']
    index = max(int(key) for key in fields(table)) + 1
    put(table, str(index), obj(stance='attack2', skill=skill_id, skillRate=rate, level=fields(info)['level'], attackAfter=700))
    put(root['Mob'], str(template_id), story.pack(record))


def attach_all(root) -> None:
    for base, skill_id in SIGNATURE_OF_MONSTER.items():
        attach(root, base, skill_id, MONSTER_RATE)
        attach(root, ELITE_OF[base], skill_id, MONSTER_RATE)
    for boss, skill_id in SIGNATURE_OF_BOSS.items():
        attach(root, boss, skill_id, BOSS_RATE)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs = zone.add_skills(root, SKILLS, SHEETS)
    attach_all(root)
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
