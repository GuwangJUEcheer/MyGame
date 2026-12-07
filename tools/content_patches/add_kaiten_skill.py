"""回天 (skill 9478): 日向宁次 spins a ball of chakra round himself; for 6 seconds 15% of every hit on him lands on the attacker.
Only 【BOSS】日向宁次 (2100124) has it. The picture is painted by an image model (tools/client_src/art/kaiten); the server gives the
reflection its effect (fake_flash_server: KAGE_SHIELD_SKILLS and _reflect_kaiten).

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image

import add_five_kage_skills as kage_skills
import add_nine_tails_chaos as bundles
import add_shield_ninjutsu as shields
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'kaiten-skill-v1'
FRAMES = Path(__file__).resolve().parents[1] / 'client_src/art/kaiten'
SIZE = 320
ICON_FRAME = 3
NEJI, KAITEN_RATE = 2_100_124, 10
SKILL = kage_skills.KageSkill(9478, 'kaiten', '回天', 'shield', 'body',
                              '以查克拉在身周高速旋转形成球状防御，6秒内把受到的伤害的15%反弹给攻击者。',
                              buff=('damage_reduce', 0, 6))


def pictures() -> list[Image.Image]:
    paths = sorted(FRAMES.glob('frame-*.png'))
    if not paths:
        raise ValueError('The frames of 回天 are missing')
    return [Image.open(path).convert('RGBA').resize((SIZE, SIZE), Image.Resampling.LANCZOS) for path in paths]


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    key = f'{SKILL.skill_id:07d}'
    if key in fields(table):
        raise ValueError('Skill id already used')
    frames = pictures()
    bundle = f'Skill_000_skill_{key}_effect'
    origin = (SIZE // 2, SIZE // 2 + shields.BODY_CENTRE_ABOVE_FEET)
    put(table, key, kage_skills.skill_record(SKILL, root, bundle, len(frames), origin))
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', dict([(key, dict(name=SKILL.name, desc=f'效果说明：{SKILL.text}', buffDesc=SKILL.text, gain='日向宁次使用'))]))
    mobs = root['Mob']
    neji = unpack(fields(mobs)[str(NEJI)])
    rows = fields(fields(fields(neji)['info'])['skill'])
    skill_table = fields(fields(neji)['info'])['skill']
    level = fields(rows[max(rows, key=int)])['level']
    put(skill_table, str(max(int(name) for name in rows) + 1),
        obj(stance='attack2', skill=SKILL.skill_id, skillRate=KAITEN_RATE, level=level, attackAfter=800))
    put(mobs, str(NEJI), story.pack(neji))
    swfs = {f'swf/Skill/{bundle}.swf': bundles.compile_swf(bundle, {f'{bundle}_{i}': frame for i, frame in enumerate(frames)}),
            f'swf/Skill/Skill_000_skill_{key}.swf': art.single_swf(shields.icon_image(frames[ICON_FRAME]), f'Skill_000_skill_{key}_icon')}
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
    print('sha256', manifest['runtimeGameDataSha256'], {name: len(body) for name, body in swfs.items()})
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
