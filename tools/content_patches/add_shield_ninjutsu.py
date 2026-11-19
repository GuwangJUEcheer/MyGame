"""Five shield ninjutsu, each with its own mechanic and its own look.

  9301 火遁·炎环盾  火遁流  reflects 35% of the damage taken, a ring of flame
  9302 水遁·水镜盾  水遁流  takes 40% less damage, a water sphere
  9303 雷遁·雷光盾  雷遁流  3 seconds of invincibility, a lattice cage of lightning
  9304 风遁·风旋盾  风遁流  evasion +40%, a wind vortex
  9305 土遁·岩壁盾  everyone  defence +100%, orbiting rock slabs

Each is an ordinary self-cast buff skill (the server already applies these buff types), learned from
its own skill book (6000301-6000305, level 50). The animations are painted by the image model
(output/imagegen/shield-ninjutsu); the skill icons are made from them.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import dataclass

from PIL import Image, ImageDraw

import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'shield-ninjutsu-five-v1'
SHEETS = LIVE.parents[1] / 'output/imagegen/shield-ninjutsu/originals'
TEMPLATE_SKILL, TEMPLATE_BOOK = '0003201', '06000054'      # 莲华 and its book: a self-cast timed buff with a book

CELL, ROWS, COLUMNS = 256, 4, 4
FRAME_DELAY_MS = 80
BODY_CENTRE_ABOVE_FEET = 45        # the caster's centre sits this far above the effect's anchor (the 莲华 effect does the same)
ALPHA_FLOOR = 16                   # the model leaves 1..8 alpha fog; it is cleared
ICON_SIZE, BOOK_PRICE, BOOK_LEVEL = 34, 200_000, 50
JOB_FIRE, JOB_WATER, JOB_THUNDER, JOB_WIND, ANY_JOB = 100, 200, 300, 400, 0


@dataclass(frozen=True)
class Shield:
    skill_id: int
    book_id: int
    stem: str
    name: str
    job: int
    effect_type: str        # a buff type the server applies to the caster
    value: int
    duration_ms: int
    cooldown_s: int
    what: str               # the one-line effect shown in the tooltip
    flavour: str
    buff_text: str          # shown beside the buff icon; valueTotal is filled in by the client


SHIELDS = (
    Shield(9301, 6000301, 'fire-ring', '火遁·炎环盾', JOB_FIRE, 'damage_reflect', 35, 20_000, 60,
           '将受到伤害的35%反弹给攻击者', '以火遁的查克拉在身周燃起一圈炎环，碰到它的敌人会被反灼伤。', '受到伤害的valueTotal%反弹给对手'),
    Shield(9302, 6000302, 'water-mirror', '水遁·水镜盾', JOB_WATER, 'damage_reduce', 40, 20_000, 60,
           '受到的伤害减少40%', '以水遁凝出一面水镜球，卸去敌人的大部分力道。', '受到的伤害减少valueTotal%'),
    Shield(9303, 6000303, 'thunder-cage', '雷遁·雷光盾', JOB_THUNDER, 'invincible', 0, 3_000, 90,
           '3秒内不受任何伤害', '雷遁查克拉织成一座六边形的电光牢笼，短暂地挡下一切攻击。', '雷光护体，不受任何伤害'),
    Shield(9304, 6000304, 'wind-vortex', '风遁·风旋盾', JOB_WIND, 'add_avd', 40, 20_000, 60,
           '闪避提高40%', '风遁卷起一圈旋风护住全身，让敌人的攻击总是落空。', '闪避提高valueTotal%'),
    Shield(9305, 6000305, 'rock-wall', '土遁·岩壁盾', ANY_JOB, 'add_def', 100, 20_000, 60,
           '防御力提高100%', '升起数块岩壁围住自身，坚不可摧。', '防御力提高valueTotal%'),
)


def skill_key(skill_id: int) -> str:
    return f'{skill_id:07d}'


def book_key(book_id: int) -> str:
    return f'{book_id:08d}'


# --- the animation, the icons -----------------------------------------------------------

def sheet_frames(stem: str, folder=SHEETS) -> list[Image.Image]:
    """The sixteen frames of a sheet, the alpha fog cleared."""
    sheet = Image.open(folder / f'{stem}.png').convert('RGBA')
    if sheet.size != (COLUMNS * CELL, ROWS * CELL):
        raise ValueError(f'Unexpected sheet size: {stem} {sheet.size}')
    frames = []
    for index in range(COLUMNS * ROWS):
        left, top = (index % COLUMNS) * CELL, (index // COLUMNS) * CELL
        cell = sheet.crop((left, top, left + CELL, top + CELL))
        cell.putalpha(cell.getchannel('A').point(lambda value: 0 if value < ALPHA_FLOOR else value))
        frames.append(cell)
    return frames


def union_box(frames: list[Image.Image]) -> tuple[int, int, int, int]:
    boxes = [box for box in (frame.getchannel('A').getbbox() for frame in frames) if box]
    return (min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes))


def effect_pictures(shield: Shield, frames: list[Image.Image]):
    """Every frame cut to the same box (so they stay aligned), keyed by class name, with the anchor."""
    box = union_box(frames)
    bundle = f'Skill_000_skill_{skill_key(shield.skill_id)}_effect'
    pictures = {f'{bundle}_{index}': frame.crop(box) for index, frame in enumerate(frames)}
    centre_y = (box[1] + box[3]) // 2
    origin = (CELL // 2 - box[0], centre_y + BODY_CENTRE_ABOVE_FEET - box[1])
    return bundle, pictures, origin


def icon_image(frame: Image.Image) -> Image.Image:
    """The steady barrier on a dark rounded badge."""
    badge = Image.new('RGBA', (ICON_SIZE, ICON_SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(badge).rounded_rectangle((0, 0, ICON_SIZE - 1, ICON_SIZE - 1), radius=6, fill=(16, 20, 34, 255))
    shield = frame.crop(frame.getchannel('A').getbbox())
    shield.thumbnail((ICON_SIZE - 4, ICON_SIZE - 4), Image.Resampling.LANCZOS)
    badge.alpha_composite(shield, ((ICON_SIZE - shield.width) // 2, (ICON_SIZE - shield.height) // 2))
    return badge


# --- skill and book records -------------------------------------------------------------

def skill_record(template, shield: Shield, bundle: str, origin: tuple[int, int], frame_count: int):
    record = story.clone(template)
    info = fields(record)['info']
    put(fields(info)['desc'], 'name', shield.name)
    put(fields(info)['cool_down'], 'cdBase', shield.cooldown_s)
    put(fields(info)['open'], 'reqLevel', BOOK_LEVEL)
    put(fields(info)['open'], 'reqBook', str(shield.book_id))
    open_data = fields(info)['open']
    open_data.dynamic[:] = [(key, value) for key, value in open_data.dynamic if key != 'reqMai']
    effect = fields(fields(info)['type_attack'])['effect']
    for field, value in dict(type=shield.effect_type, valueBase=shield.value, valueLevel=0,
                             timeBase=shield.duration_ms, timeLevel=0).items():
        put(effect, field, value)
    icon_swf = f'Skill_000_skill_{skill_key(shield.skill_id)}'
    put(record, 'icon', obj(value=obj(swfName=icon_swf, className=f'{icon_swf}_icon'), origin=obj(x=17, y=17), z=0))
    put(record, 'effect', obj(**{str(index): obj(value=obj(swfName=bundle, className=f'{bundle}_{index}'),
                                                 origin=obj(x=origin[0], y=origin[1]), delay=FRAME_DELAY_MS)
                                 for index in range(frame_count)}))
    return record


def book_record(template, shield: Shield):
    record = story.clone(template)
    put(fields(record)['spec'], 'skillid', shield.skill_id)
    info = fields(record)['info']
    swf = f'JiNengShu_{book_key(shield.book_id)}_info'
    put(info, 'icon', obj(value=obj(swfName=swf, className=f'{swf}_icon'), origin=obj(x=17, y=17), size=obj(height=34, width=34)))
    for field, value in dict(price=BOOK_PRICE, reqLevel=BOOK_LEVEL, reqJob=shield.job).items():
        put(info, field, value)
    return record


ELEMENT_NAME = {9301: '火遁', 9302: '水遁', 9303: '雷遁', 9304: '风遁', 9305: '土遁'}
BROKEN_BY = {9301: 9302, 9302: 9305, 9303: 9304, 9304: 9301, 9305: 9303}    # the element that beats a shield's (五行)
BEATS = {broken_by: shield for shield, broken_by in BROKEN_BY.items()}        # ... and the one a shield beats
CONTROL_IMMUNE_ABOVE, REVERSE_COUNTER_ABOVE = 25, 50
RESIST_PERCENT, REVERSE_COUNTER_PERCENT = 30, 50


def rules_text(shield: Shield) -> str:
    """The five-element and level rules every shield shares, with this shield's own two partners."""
    broken_by, beats = ELEMENT_NAME[BROKEN_BY[shield.skill_id]], ELEMENT_NAME[BEATS[shield.skill_id]]
    return (f'五行相克：被{broken_by}攻击击破；克制{beats}攻击，受到{beats}攻击时额外减伤{RESIST_PERCENT}%。\r\n'
            f'技能等级大于{CONTROL_IMMUNE_ABOVE}：{shield.name}存在时，免疫眩晕、封印等控制效果。\r\n'
            f'技能等级大于{REVERSE_COUNTER_ABOVE}：不再被{broken_by}攻击击破，反而对其额外减伤{REVERSE_COUNTER_PERCENT}%。')


def skill_strings(shield: Shield) -> dict:
    duration = f'持续时间：{shield.duration_ms // 1000}秒。'
    return dict(name=shield.name, buffDesc=shield.buff_text, gain='忍术秘籍可在活动礼包中获得',
                desc=f'效果说明：{shield.flavour}\r\n忍术作用：{shield.what}。\r\n{duration}\r\n{rules_text(shield)}')


def book_strings(shield: Shield) -> dict:
    return dict(name=f'{shield.name}忍术书', desc=f'使用后可习得《{shield.name}》：{shield.what}')


# --- assembling -------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root['Skill'])['000'])
    skill_table = fields(skills)['skill']
    books = root['JiNengShu']
    if any(skill_key(s.skill_id) in fields(skill_table) or book_key(s.book_id) in fields(books) for s in SHIELDS):
        raise ValueError('Skill or book ids are already occupied')
    skill_template = fields(skill_table)[TEMPLATE_SKILL]
    book_template = unpack(fields(books)[TEMPLATE_BOOK])
    swfs = {}
    for shield in SHIELDS:
        frames = sheet_frames(shield.stem)
        bundle, pictures, origin = effect_pictures(shield, frames)
        put(skill_table, skill_key(shield.skill_id), skill_record(skill_template, shield, bundle, origin, len(pictures)))
        put(books, book_key(shield.book_id), story.pack(book_record(book_template, shield)))
        icon = icon_image(frames[6])
        skill_swf = f'Skill_000_skill_{skill_key(shield.skill_id)}'
        book_swf = f'JiNengShu_{book_key(shield.book_id)}_info'
        swfs[f'swf/Skill/{bundle}.swf'] = bundles.compile_swf(bundle, pictures)
        swfs[f'swf/Skill/{skill_swf}.swf'] = art.single_swf(icon, f'{skill_swf}_icon')
        swfs[f'swf/JiNengShu/{book_swf}.swf'] = art.single_swf(icon, f'{book_swf}_icon')
    put(root['Skill'], '000', story.pack(skills))
    story.add_names(root, 'Skill', {skill_key(s.skill_id): skill_strings(s) for s in SHIELDS})
    story.add_names(root, 'JiNengShu', {s.book_id: book_strings(s) for s in SHIELDS})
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
