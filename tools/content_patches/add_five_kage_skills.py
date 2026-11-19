"""The five Kage's own skills, with their animations, and the Kage casting them.

  9401 砂瀑送葬   风影 我爱罗   a wave of sand: stuns for 3 seconds
  9402 砂之盾     风影 我爱罗   a sand shield on himself: 70% less damage for 10 seconds
  9403 砂手里剑   风影 我爱罗   a sand shuriken
  9404 尘盾       土影 大野木   a dust shield on himself: 90% less damage for 8 seconds
  9405 尘遁·原界剥离 土影 大野木 a cube of dust: kills at once anyone whose defence plus evasion is below his attack
  9406 怪力拳     火影 纲手     a punch of monstrous strength
  9407 雷遁铠     雷影 艾       lightning armour on himself: 50% more attack for 20 seconds
  9408 溶遁雾     水影 照美冥   an acid mist: poisons

The server gives the shields and the instant kill their effect (fake_flash_server: KAGE_SHIELD_SKILLS and
DUST_RELEASE_SKILL_ID); the animations are painted by the image model. The Kage's skill tables get the rows.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import dataclass

from PIL import Image

import add_five_kage_battlefield as battlefield
import add_nine_tails_chaos as bundles
import add_shield_ninjutsu as shields
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'five-kage-skills-v1'
SHEETS = battlefield.SHEETS
FRAME_DELAY_MS = 80
FEET_ANCHOR_MARGIN = 6


@dataclass(frozen=True)
class KageSkill:
    skill_id: int
    stem: str
    name: str
    kind: str                # attack | stun | poison | shield
    anchor: str              # body (the effect is centred on the target's body) | feet (it stands on the ground)
    text: str
    buff: tuple = ()         # a shield's (effect type, percent, seconds); the Kage's own three are known by id
    debuff: tuple = ()       # an attack's status on the target: (effect type, value or None, milliseconds or None)


SKILLS = (
    KageSkill(9401, 'sand-burial', '砂瀑送葬', 'stun', 'feet', '一道沙浪从地面升起，将对手卷入并掩埋，使其眩晕3秒。'),
    KageSkill(9402, 'sand-shield', '砂之盾', 'shield', 'body', '在自己身周聚起一层沙之盾，10秒内受到的伤害减少70%。'),
    KageSkill(9403, 'sand-shuriken', '砂手里剑', 'attack', 'body', '以压缩的砂制成巨大的手里剑，旋转着飞向对手。'),
    KageSkill(9404, 'dust-shield', '尘盾', 'shield', 'body', '以尘遁在自己身周布下尘之盾，8秒内受到的伤害减少90%。'),
    KageSkill(9405, 'dust-cube', '尘遁·原界剥离', 'attack', 'body', '三个立方体合为一个，将被卷入的一切化为尘埃。防御与闪避之和低于施术者攻击的人会被直接秒杀。'),
    KageSkill(9406, 'titan-fist', '怪力拳', 'attack', 'body', '倾注怪力的一拳，冲击波将对手震飞。'),
    KageSkill(9407, 'lightning-armor', '雷遁铠', 'shield', 'body', '将雷遁的查克拉披在身上，20秒内攻击力提高50%。'),
    KageSkill(9408, 'acid-mist', '溶遁雾', 'poison', 'feet', '喷出能溶解一切的酸雾，使对手持续中毒。'),
)

# the Kage's template -> the rows he gets: (skill, stance, rate)
ROWS = {
    2_100_070: ((9408, 'attack2', 22),),
    2_100_071: ((9407, 'attack2', 10),),
    2_100_072: ((8201, 'attack2', 10), (9406, 'attack2', 28)),     # 8201 doubles his attack for 30 seconds: his 怪力
    2_100_073: ((9401, 'attack2', 20), (9402, 'attack2', 10), (9403, 'attack1', 22)),
    2_100_074: ((9401, 'attack2', 15),),
    2_100_075: ((9404, 'attack2', 10), (9405, 'attack2', 14), (3120, 'attack2', 15)),   # 3120: 土遁·黄泉沼
}
ATTACK_COOLDOWN, BUFF_COOLDOWN = 1.379, 30


# --- the animation and icon of every skill ---------------------------------------------------------

def frames_for(skill: KageSkill, folder=SHEETS):
    """The sixteen frames cut to one box, and the point of the frame that stands on the target."""
    frames = shields.sheet_frames(skill.stem, folder)
    box = shields.union_box(frames)
    pictures = [frame.crop(box) for frame in frames]
    centre_y = (box[1] + box[3]) // 2
    anchor_y = (box[3] - FEET_ANCHOR_MARGIN if skill.anchor == 'feet' else centre_y + shields.BODY_CENTRE_ABOVE_FEET) - box[1]
    return pictures, (shields.CELL // 2 - box[0], anchor_y), frames


def effect_frames(bundle: str, count: int, origin: tuple[int, int]):
    return obj(**{str(index): obj(value=obj(swfName=bundle, className=f'{bundle}_{index}'), origin=obj(x=origin[0], y=origin[1]),
                                  delay=FRAME_DELAY_MS) for index in range(count)})


# --- the skill records -------------------------------------------------------------------------------

SKILL_CATEGORIES = ('000', '100', '200', '300', '400', '900')


def find_effect(root, effect_type: str):
    """The effect block of an existing skill of this type, so debuff numbers follow the game's own."""
    for category in SKILL_CATEGORIES:
        for record in fields(fields(unpack(fields(root['Skill'])[category]))['skill']).values():
            info = fields(record).get('info')
            attack = fields(info).get('type_attack') if info is not None else None
            effect = fields(attack).get('effect') if attack is not None else None
            if effect is not None and fields(effect).get('type') == effect_type:
                return effect
    raise ValueError(f'No skill with the effect {effect_type}')


def debuff_effect(spec: tuple, root):
    """A copy of the game's own block for this status, with this skill's strength and duration."""
    effect_type, value, milliseconds = spec
    template = story.clone(find_effect(root, effect_type))
    if value is not None:
        put(template, 'valueBase', value)
    if milliseconds is not None:
        put(template, 'timeBase', str(milliseconds) if isinstance(fields(template).get('timeBase'), str) else milliseconds)
    return template


def attack_effect(skill: KageSkill, root):
    if skill.debuff:
        return debuff_effect(skill.debuff, root)
    if skill.kind == 'attack':
        return obj(type='attack')
    template = story.clone(find_effect(root, 'stun' if skill.kind == 'stun' else 'poison'))
    put(template, 'timeBase', '3000' if skill.kind == 'stun' else '8000')
    put(template, 'timeLevel', 0)
    return template


def buff_effect(skill: KageSkill):
    if skill.buff:
        effect_type, percent, seconds = skill.buff
    else:
        effect_type = 'add_atk' if skill.skill_id == 9_407 else 'damage_reduce'
        percent = {9_402: 70, 9_404: 90, 9_407: 50}[skill.skill_id]
        seconds = {9_402: 10, 9_404: 8, 9_407: 20}[skill.skill_id]
    return obj(type=effect_type, valueBase=percent, valueLevel=0, timeBase=str(seconds * 1000), timeLevel=0)


def skill_record(skill: KageSkill, root, bundle: str, count: int, origin: tuple[int, int]):
    icon_swf = f'Skill_000_skill_{skill.skill_id:07d}'
    icon = obj(value=obj(swfName=icon_swf, className=f'{icon_swf}_icon'), origin=obj(x=17, y=17), z=0)
    if skill.kind == 'shield':
        info = obj(type_attack=obj(trigger=obj(probBase=100, probLevel=0), effect=buff_effect(skill)),
                   desc=obj(skillType=0, range=0, target=3, name=skill.name), cool_down=obj(cdBase=BUFF_COOLDOWN),
                   consume=obj(), client=obj(useful=1))
        return obj(icon=icon, info=info, effect=effect_frames(bundle, count, origin))
    info = obj(type_attack=obj(trigger=obj(probBase=100, probLevel=0), effect=attack_effect(skill, root)),
               desc=obj(skillType=0, range=3, target=1, name=skill.name), cool_down=obj(cdBase=ATTACK_COOLDOWN))
    return obj(icon=icon, info=info, hit=obj(**{'0': effect_frames(bundle, count, origin)}))


def skill_strings(skill: KageSkill) -> dict:
    return dict(name=skill.name, desc=f'效果说明：{skill.text}', buffDesc=skill.text, gain='五影战场中的影级忍者使用')


# --- the Kage's skill tables ---------------------------------------------------------------------------

def add_rows(root) -> None:
    mobs = root['Mob']
    for template, rows in ROWS.items():
        record = unpack(fields(mobs)[str(template)])
        table = fields(fields(record)['info'])['skill']
        index = max(int(key) for key in fields(table)) + 1
        level = fields(fields(record)['info'])['level']
        for skill_id, stance, rate in rows:
            put(table, str(index), obj(stance=stance, skill=skill_id, skillRate=rate, level=level, attackAfter=800))
            index += 1
        put(mobs, str(template), story.pack(record))


# --- assembling -----------------------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root['Skill'])['000'])
    skill_table = fields(skills)['skill']
    if any(f'{s.skill_id:07d}' in fields(skill_table) for s in SKILLS):
        raise ValueError('Skill ids are already occupied')
    swfs = {}
    for skill in SKILLS:
        pictures, origin, frames = frames_for(skill)
        part = 'effect' if skill.kind == 'shield' else 'hit_0'
        bundle = f'Skill_000_skill_{skill.skill_id:07d}_{part}'
        put(skill_table, f'{skill.skill_id:07d}', skill_record(skill, root, bundle, len(pictures), origin))
        swfs[f'swf/Skill/{bundle}.swf'] = bundles.compile_swf(bundle, {f'{bundle}_{i}': picture for i, picture in enumerate(pictures)})
        icon_swf = f'Skill_000_skill_{skill.skill_id:07d}'
        swfs[f'swf/Skill/{icon_swf}.swf'] = art.single_swf(shields.icon_image(frames[6]), f'{icon_swf}_icon')
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', {f'{s.skill_id:07d}': skill_strings(s) for s in SKILLS})
    add_rows(root)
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
