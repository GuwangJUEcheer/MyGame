"""Six 土遁 jutsu (9523-9528) for bosses, in the look of the game's own effects (see add_elemental_jutsu.py: the same pictures-to-frames way).

  土流壁 (slow), 土龙弹 (defence down), 地割 (stun), 岩雨 (stun), 土牢堂无 (stun), 土陵返 (bleed)
Given to the Tsuchikage and 角都. The server knows their element (earth) and damage (fake_flash_server: ATTACK_ELEMENT_BY_SKILL_ID,
ELEMENTAL_JUTSU_DAMAGE_PERCENT).

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_elemental_jutsu as plan
import add_nine_tails_chaos as bundles
import add_shield_ninjutsu as shields
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from add_elemental_jutsu import Jutsu
from add_five_kage_skills import KageSkill, skill_record
from patch_tsuchikage_model import fields, obj, put, unpack
from prepare_elemental_jutsu_art import EFFECTS

LIVE = story.LIVE
MARKER = 'earth-jutsu-v1'
SKILL_RATE = 14
GAIN = '土遁的忍者使用'
EARTH = (
    Jutsu('earth-wall', ('slow', 50, 5000), '一道厚实的岩壁从地下升起撞向对手，被撞中的人移动速度降低50%，持续5秒。', feet=True),
    Jutsu('earth-dragon', ('lose_eq_def', 20, 8000), '泥土和岩石凝成龙头喷涌而出，被击中的人防御降低20%，持续8秒。'),
    Jutsu('earth-split', ('stun', None, 2000), '大地裂开一道发光的裂缝，被卷入的人眩晕2秒。', feet=True),
    Jutsu('rock-rain', ('stun', None, 1500), '无数巨岩从天而降，被砸中的人眩晕1.5秒。'),
    Jutsu('earth-prison', ('stun', None, 2500), '岩石合拢成一座牢笼，被困住的人眩晕2.5秒。', feet=True),
    Jutsu('earth-spikes', ('poison', 4, 8000), '岩刺成排从地下刺出，被刺中的人流血，8秒内每秒损失4%的生命。', feet=True),
)
# boss template -> the jutsu he gets: 2100024 the ladder 土影, 2100075 【五影】土影, 2100085 【四战】土影, 2100164 【秽土转生】二代土影, 2100148 角都
OWNERS = {
    2_100_024: ('rock-rain', 'earth-wall'), 2_100_075: ('earth-dragon', 'earth-split'), 2_100_085: ('earth-prison', 'earth-spikes'),
    2_100_164: ('earth-dragon',), 2_100_148: ('earth-wall',),
}


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    ids = {jutsu.stem: EFFECTS[jutsu.stem][0] for jutsu in EARTH}
    if any(f'{skill_id:07d}' in fields(table) for skill_id in ids.values()):
        raise ValueError('Skill ids are already occupied')
    swfs, strings = {}, {}
    for index, jutsu in enumerate(EARTH):
        skill_id, name, _ = EFFECTS[jutsu.stem]
        skill = KageSkill(skill_id, jutsu.stem, name, 'attack', 'feet' if jutsu.feet else 'body', plan.described(index, jutsu), debuff=jutsu.debuff)
        frames, origin = plan.frames_of(jutsu)
        key = f'{skill_id:07d}'
        bundle = f'Skill_000_skill_{key}_hit_0'
        put(table, key, skill_record(skill, root, bundle, len(frames), origin))
        swfs[f'swf/Skill/{bundle}.swf'] = bundles.compile_swf(bundle, {f'{bundle}_{i}': frame for i, frame in enumerate(frames)})
        swfs[f'swf/Skill/Skill_000_skill_{key}.swf'] = art.single_swf(shields.icon_image(frames[4]), f'Skill_000_skill_{key}_icon')
        strings[key] = dict(name=skill.name, desc=f'效果说明：{skill.text}', buffDesc=skill.text, gain=GAIN)
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', strings)
    mobs = root['Mob']
    for template_id, stems in OWNERS.items():
        record = unpack(fields(mobs)[str(template_id)])
        skill_table = fields(fields(record)['info'])['skill']
        level = fields(fields(skill_table)[max(fields(skill_table), key=int)])['level']
        for stem in stems:
            put(skill_table, str(max(int(k) for k in fields(skill_table)) + 1),
                obj(stance='attack2', skill=ids[stem], skillRate=SKILL_RATE, level=level, attackAfter=800))
        put(mobs, str(template_id), story.pack(record))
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
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs', round(sum(map(len, swfs.values())) / 1e6), 'MB')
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
