"""20 new elemental jutsu (9483-9502) for bosses: four each of 火遁, 水遁, 风遁, 雷遁 and 木遁.

Each is one picture painted by Seedream (generate_elemental_jutsu_art.py) on a flat magenta background. Here the black is keyed out and 12
frames are animated from it (it grows, holds with a slight pulse, fades). The skill's effect on the player is a debuff, as for the other boss skills.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import dataclass

import numpy as np
from PIL import Image, ImageFilter

import add_five_kage_skills as kage_skills
import add_nine_tails_chaos as bundles
import add_shield_ninjutsu as shields
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack
from prepare_elemental_jutsu_art import ART, EFFECTS, ELEMENT_OF_STEM

LIVE = story.LIVE
MARKER = 'elemental-jutsu-v1'
HUGE, LARGE, MEDIUM = 900, 760, 620      # the picture's longest side in pixels: the dragons and the great waves fill half the screen
# how big each jutsu is drawn (the rest are MEDIUM)
SIZE_OF = {
    'great-annihilation': HUGE, 'fire-dragon': HUGE, 'water-collision': HUGE, 'thunder-dragon': HUGE,
    'earth-dragon': HUGE, 'earth-wall': LARGE, 'earth-split': LARGE, 'rock-rain': LARGE, 'earth-prison': LARGE,
    'shark-bomb': LARGE, 'thunder-strike': LARGE, 'flowering-world': LARGE, 'four-pillar-prison': LARGE, 'whirlwind': LARGE,
    'great-breakthrough': LARGE, 'lightning-hound': LARGE, 'snake-thunder': LARGE, 'water-trumpet': LARGE, 'wood-spear': LARGE,
}
FEET_MARGIN = 8
# pictures the model painted right up to a straight edge: their edges thin out instead of ending in a cut line
FEATHERED = {'great-annihilation': 0.22, 'water-collision': 0.2, 'earth-wall': 0.18, 'earth-split': 0.18}
# ten frames: it gathers, bursts out past full size with a white flash, holds swelling a little, then thins out
SCALES = (0.3, 0.6, 0.95, 1.12, 1.06, 1.0, 1.03, 1.0, 0.94, 0.8)
ALPHAS = (0.75, 1, 1, 1, 1, 1, 1, 0.9, 0.55, 0.2)
FLASH = (0, 0, 0.45, 0.3, 0.1, 0, 0, 0, 0, 0)        # share of white mixed in
GLOW = (0.5, 0.7, 0.9, 1.0, 0.8, 0.6, 0.6, 0.5, 0.3, 0.1)
FRAME_DELAY_MS = 95
kage_skills.FRAME_DELAY_MS = FRAME_DELAY_MS
SKILL_RATE = 14
GAIN = '火影世界的各路强者使用'


@dataclass(frozen=True)
class Jutsu:
    stem: str
    debuff: tuple          # (effect type, value or None, milliseconds)
    text: str
    feet: bool = False     # the effect stands on the ground instead of being centred on the target's body


JUTSU = (
    Jutsu('great-annihilation', ('poison', 6, 10000), '漆黑赤红的火焰如巨浪般席卷而来，被卷入的人持续灼烧，10秒内每秒损失6%的生命。'),
    Jutsu('fire-dragon', ('poison', 4, 8000), '喷出一条巨大的火龙扑向对手，被击中的人被烈焰缠身，8秒内每秒损失4%的生命。'),
    Jutsu('phoenix-sage-fire', ('lose_eq_atk', 20, 8000), '连续吐出数枚火球，被击中的人攻击降低20%，持续8秒。'),
    Jutsu('fire-claw', ('lose_eq_def', 25, 10000), '火焰化成巨爪撕裂对手，被击中的人防御降低25%，持续10秒。'),
    Jutsu('water-collision', ('slow', 40, 5000), '汹涌的巨浪扑向对手，被冲中的人移动速度降低40%，持续5秒。'),
    Jutsu('shark-bomb', ('stun', None, 2000), '水化成巨大的鲨鱼撞向对手，被击中的人眩晕2秒。'),
    Jutsu('water-trumpet', ('lose_mp', 30, 10000), '喷出一道高压水柱，被击中的人查克拉紊乱，10秒内无法使用忍术。'),
    Jutsu('water-burst', ('reduce_avd', None, 8000), '水流向四周爆开，被击中的人闪避降低，持续8秒。', feet=True),
    Jutsu('wind-scythe', ('reduce_atk_speed', 30, 10000), '数道风刃交错斩出，被击中的人攻击速度降低30%，持续10秒。'),
    Jutsu('great-breakthrough', ('stun', None, 1500), '一道强风猛地吹出，被击中的人被掀得站不稳，眩晕1.5秒。'),
    Jutsu('whirlwind', ('stun', None, 2000), '卷起一道旋风把对手困在其中，被卷中的人眩晕2秒。', feet=True),
    Jutsu('wind-vortex-blade', ('lose_eq_def', 30, 10000), '旋转的风刃切开对手的防御，被击中的人防御降低30%，持续10秒。'),
    Jutsu('lightning-hound', ('stun', None, 2500), '雷电化成野兽扑咬对手，被击中的人被电麻，眩晕2.5秒。'),
    Jutsu('snake-thunder', ('reduce_atk_speed', 40, 8000), '数条雷蛇缠上对手，被击中的人攻击速度降低40%，持续8秒。'),
    Jutsu('thunder-dragon', ('stun', None, 3000), '雷龙从天而降，被击中的人眩晕3秒。'),
    Jutsu('thunder-strike', ('lose_mp', 40, 10000), '一道落雷劈在对手头顶，被击中的人查克拉被打乱，10秒内无法使用忍术。', feet=True),
    Jutsu('four-pillar-prison', ('stun', None, 3000), '四根巨大的木柱从地下升起围成牢笼，被困住的人眩晕3秒。', feet=True),
    Jutsu('flowering-world', ('slow', 60, 6000), '无数树根开出繁花破土而出，被缠住的人移动速度降低60%，持续6秒。', feet=True),
    Jutsu('wood-spear', ('poison', 4, 10000), '数根木枪成扇形刺出，被刺中的人中毒，10秒内每秒损失4%的生命。'),
    Jutsu('wood-chain', ('slow', 70, 5000), '粗壮的藤蔓像锁链般缠住对手，被缠住的人移动速度降低70%，持续5秒。'),
)

# boss template -> the jutsu (by stem) he gets; ids: 2100113 宇智波鼬, 2100119/20 佐助, 2100110 自来也, 2100131 白, 2100129 琳, 2100052 鬼鲛,
# 2100111 千代, 2100109 小南, 2100112 蝎, 2100133 狐忍鸣人, 2100134 六道鸣人, 2100130 卡卡西, 2100128 水门, 2100022 雷影,
# 2100098 秽土转生·初代火影, 2100107 大和, 2100117 药师兜
ELEMENTS = ('火遁', '水遁', '风遁', '雷遁', '木遁')      # four jutsu each, in the order of JUTSU
# element -> (beats, beaten by) as the server settles it (fake_flash_server: ELEMENT_BEATS, ELEMENT_BEATEN_ALSO_BY)
COUNTERS = {
    '火遁': ('风遁、木遁', '水遁'), '水遁': ('火遁', '土遁'), '风遁': ('雷遁', '火遁'), '雷遁': ('土遁', '风遁'), '木遁': ('土遁', '火遁'),
    '土遁': ('水遁', '雷遁、木遁'),
}
ELEMENT_NAME = {'fire': '火遁', 'water': '水遁', 'wind': '风遁', 'thunder': '雷遁', 'wood': '木遁', 'earth': '土遁'}
BIG_DAMAGE = ('great-annihilation', 'fire-dragon', 'shark-bomb', 'lightning-hound', 'thunder-dragon', 'thunder-strike', 'earth-dragon', 'rock-rain')


def kind_of(jutsu: Jutsu) -> str:
    """伤害类 (the big ones), 控制类 (stun, slow), 持续伤害类 (poison) or 削弱类 (takes attack, defence, chakra, speed or evasion away)."""
    if jutsu.stem in BIG_DAMAGE:
        return '伤害类'
    return {'stun': '控制类', 'slow': '控制类', 'poison': '持续伤害类'}.get(jutsu.debuff[0], '削弱类')


def described(index: int, jutsu: Jutsu) -> str:
    """The skill text: its element and kind, what it does, and how the elements counter it."""
    element = ELEMENT_NAME[ELEMENT_OF_STEM[jutsu.stem]]
    beats, beaten_by = COUNTERS[element]
    return f'【{element}·{kind_of(jutsu)}】{jutsu.text}克制{beats}（伤害+30%），被{beaten_by}克制（伤害-30%）。'


OWNERS = {
    2_100_113: ('great-annihilation',), 2_100_119: ('fire-dragon',), 2_100_120: ('fire-claw',), 2_100_110: ('phoenix-sage-fire',),
    2_100_131: ('shark-bomb', 'water-trumpet'), 2_100_129: ('water-collision',), 2_100_052: ('shark-bomb', 'water-burst'),
    2_100_111: ('wind-scythe',), 2_100_109: ('wind-vortex-blade',), 2_100_112: ('wind-scythe', 'whirlwind'),
    2_100_133: ('great-breakthrough',), 2_100_134: ('whirlwind', 'wind-vortex-blade'),
    2_100_130: ('lightning-hound', 'thunder-strike'), 2_100_128: ('snake-thunder',), 2_100_022: ('thunder-dragon',),
    2_100_098: ('four-pillar-prison', 'flowering-world'), 2_100_107: ('wood-chain',), 2_100_117: ('wood-spear',),
}


def key_out_black(picture: Image.Image) -> Image.Image:
    """A glowing effect on pure black: the brightest channel of a pixel is its opacity and the colour is that pixel's light, as an additive glow."""
    rgb = np.asarray(picture.convert('RGB'), dtype=np.float32)
    brightness = rgb.max(axis=2)
    alpha = np.clip((brightness - 10) / 150, 0, 1) ** 0.8
    colour = np.clip(rgb / np.maximum(brightness, 1)[..., None] * 255, 0, 255)
    return Image.fromarray(np.dstack([colour, alpha * 255]).astype(np.uint8), 'RGBA')

def trimmed(picture: Image.Image, longest: int) -> Image.Image:
    box = picture.getchannel('A').point(lambda value: 255 if value > 24 else 0).getbbox()
    cropped = picture.crop(box)
    cropped.thumbnail((longest, longest), Image.Resampling.LANCZOS)
    return cropped


def feathered(piece: Image.Image, share: float) -> Image.Image:
    """The piece with its four edges fading smoothly to nothing over this share of its size."""
    alpha = np.asarray(piece.getchannel('A'), dtype=np.float32)
    height, width = alpha.shape
    ramp_x = np.clip(np.minimum(np.arange(width), np.arange(width)[::-1]) / (width * share), 0, 1)
    ramp_y = np.clip(np.minimum(np.arange(height), np.arange(height)[::-1]) / (height * share), 0, 1)
    fade = np.minimum(ramp_y[:, None], ramp_x[None, :]) ** 1.5
    result = piece.copy()
    result.putalpha(Image.fromarray((alpha * fade).astype(np.uint8), 'L'))
    return result


def lit(piece: Image.Image, glow: float, flash: float) -> Image.Image:
    """The piece with a soft halo of its own light behind it and, on the burst frames, some white mixed in."""
    halo = piece.filter(ImageFilter.GaussianBlur(max(4, piece.width // 28)))
    halo.putalpha(halo.getchannel('A').point(lambda value: round(min(255, value * 1.6) * glow * 0.55)))
    canvas = Image.new('RGBA', piece.size, (0, 0, 0, 0))
    canvas.alpha_composite(halo)
    canvas.alpha_composite(piece)
    if not flash:
        return canvas
    pixels = np.asarray(canvas, dtype=np.float32).copy()
    pixels[..., :3] += (255 - pixels[..., :3]) * flash
    return Image.fromarray(pixels.astype(np.uint8), 'RGBA')


def frames_of(jutsu: Jutsu) -> tuple[list[Image.Image], tuple[int, int]]:
    longest = SIZE_OF.get(jutsu.stem, MEDIUM)
    side = round(longest * 1.25)
    base = trimmed(key_out_black(Image.open(ART / 'singles' / f'{jutsu.stem}.png')), longest)
    if jutsu.stem in FEATHERED:
        base = feathered(base, FEATHERED[jutsu.stem])
    frames = []
    for scale, opacity, flash, glow in zip(SCALES, ALPHAS, FLASH, GLOW):
        size = (max(1, round(base.width * scale)), max(1, round(base.height * scale)))
        piece = base.resize(size, Image.Resampling.LANCZOS)
        piece.putalpha(piece.getchannel('A').point(lambda value: round(value * opacity)))
        piece = lit(piece, glow, flash)
        canvas = Image.new('RGBA', (side, side), (0, 0, 0, 0))
        bottom = side - FEET_MARGIN if jutsu.feet else side // 2 + size[1] // 2
        canvas.alpha_composite(piece, ((side - size[0]) // 2, bottom - size[1]))
        frames.append(canvas)
    origin = (side // 2, side - FEET_MARGIN - 6) if jutsu.feet else (side // 2, side // 2 + shields.BODY_CENTRE_ABOVE_FEET)
    return frames, origin


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    ids = {stem: skill_id for stem, (skill_id, _, _) in EFFECTS.items()}
    names = {stem: name for stem, (_, name, _) in EFFECTS.items()}
    if any(f'{skill_id:07d}' in fields(table) for skill_id in ids.values()):
        raise ValueError('Skill ids are already occupied')
    swfs, strings = {}, {}
    for index, jutsu in enumerate(JUTSU):
        skill = kage_skills.KageSkill(ids[jutsu.stem], jutsu.stem, names[jutsu.stem], 'attack', 'feet' if jutsu.feet else 'body',
                                      described(index, jutsu), debuff=jutsu.debuff)
        frames, origin = frames_of(jutsu)
        key = f'{skill.skill_id:07d}'
        bundle = f'Skill_000_skill_{key}_hit_0'
        put(table, key, kage_skills.skill_record(skill, root, bundle, len(frames), origin))
        swfs[f'swf/Skill/{bundle}.swf'] = bundles.compile_swf(bundle, {f'{bundle}_{i}': frame for i, frame in enumerate(frames)})
        swfs[f'swf/Skill/Skill_000_skill_{key}.swf'] = art.single_swf(shields.icon_image(frames[4]), f'Skill_000_skill_{key}_icon')
        strings[key] = dict(name=skill.name, desc=f'效果说明：{skill.text}', buffDesc=skill.text, gain=GAIN)
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', strings)
    give_to_bosses(root, ids)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swfs


def give_to_bosses(root, ids: dict) -> None:
    mobs = root['Mob']
    for template_id, stems in OWNERS.items():
        record = unpack(fields(mobs)[str(template_id)])
        table = fields(fields(record)['info'])['skill']
        level = fields(fields(table)[max(fields(table), key=int)])['level']
        for stem in stems:
            put(table, str(max(int(key) for key in fields(table)) + 1),
                obj(stance='attack2', skill=ids[stem], skillRate=SKILL_RATE, level=level, attackAfter=800))
        put(mobs, str(template_id), story.pack(record))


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




