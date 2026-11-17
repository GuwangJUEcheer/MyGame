"""Second phases for the world Bosses 宇智波鼬 and 佩恩六道.

  宇智波鼬     -> 【二阶段】须佐能乎: level 120, stats raised by what the opened 十拳剑
                  gives, the orange 十拳剑(开光) Susanoo behind him, and 月读 / 天照.
  佩恩六道     -> 【二阶段】 the six paths and 外道·长门 together: level 150, HP and attack
                  ten times phase one's.

Phase one is untouched. Run with --apply to write the live files (a backup must
already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct
import zlib

from PIL import Image

import build_fire_temple_gameplay as story
from add_susanoo_and_eternal_spirits import read_node
from build_purple_susanoo import class_names, encode_jpeg3
from gen_gear_icons import JPEG3, decode_bitmap, write_tags
from patch_tsuchikage_model import character_art, fields, obj, put, read_swf, unpack

LIVE = story.LIVE
MARKER = 'itachi-and-pain-second-phases-v1'

ITACHI, ITACHI_PHASE_TWO, ITACHI_ART_TEMPLATE = 2100008, 2100027, 2000022
PAIN = 2100009
PAIN_PHASE_TWO = (  # (new template, template it is copied from, name)
    (2100028, 2200024, '【二阶段】天道'),
    (2100029, 2200020, '【二阶段】修罗道'),
    (2100030, 2200019, '【二阶段】人间道'),
    (2100031, 2200021, '【二阶段】畜生道'),
    (2100032, 2200023, '【二阶段】地狱道'),
    (2100033, 2200022, '【二阶段】饿鬼道'),
    (2100034, 2200025, '【二阶段】外道·长门'),
)
ITACHI_PHASE_TWO_NAME = '【二阶段】宇智波鼬·须佐能乎'
ITACHI_LEVEL, PAIN_LEVEL = 120, 150
PAIN_STAT_MULTIPLIER = 10
OPENED_TOTSUKA_BLADE = '20200001'
TSUKUYOMI, AMATERASU = 3204, 3205
PHASE_TWO_SKILLS = (
    dict(stance='attack3', skill=TSUKUYOMI, skillRate=10, level=100, attackAfter=900, name='月读',
         hitRect=dict(lt=dict(x=-560, y=-560), rb=dict(x=560, y=560))),
    dict(stance='attack2', skill=AMATERASU, skillRate=10, level=100, attackAfter=900, name='天照',
         hitRect=dict(lt=dict(x=-500, y=-350), rb=dict(x=500, y=350))),
)

# Susanoo behind Itachi: the orange effect of the opened 十拳剑 (his colour in the anime),
# scaled to loom over his small sprite.
SUSANOO_FACE = 10000038
SUSANOO_HEIGHT = 250
SUSANOO_DROP = 6
FADE_ANIMATION = 'die1'
ANIMATIONS = ('stand', 'move', 'attack1', 'attack2', 'attack3', 'hit1', 'die1', 'jump')
HEAD_MARGIN = 14
SOLID_ALPHA = 64


def parse_attributes(text: str) -> dict[str, int]:
    return {key: int(value) for key, value in (pair.split(':') for pair in text.split(';') if pair)}


def opened_blade_bonus(root) -> dict[str, int]:
    """What the opened 十拳剑 grants: its base attributes plus its added attack."""
    blade = read_node(fields(root['LingQi'])[OPENED_TOTSUKA_BLADE])
    info = fields(fields(blade)['info'])
    bonus = parse_attributes(info['baseAttr'])
    for key, value in parse_attributes(info['addAttr']).items():
        bonus[key] = bonus.get(key, 0) + value
    return bonus


# --- Itachi with Susanoo -----------------------------------------------------

def susanoo_frames(root) -> list[tuple[Image.Image, tuple[float, float]]]:
    """The six scaled standing frames of the Susanoo with the origin of each."""
    face = read_node(fields(root['M_Char'])[str(SUSANOO_FACE)])
    stand = fields(fields(face)['stand'])
    art = character_art((LIVE / f'swf/Char/Char_{SUSANOO_FACE}.swf').read_bytes())
    frames = []
    scale = SUSANOO_HEIGHT / art[f'Char_{SUSANOO_FACE}_stand_0_body'].height
    for index in sorted(stand, key=int):
        body = fields(fields(stand[index])['body'])
        origin = fields(body['origin'])
        image = art[f'Char_{SUSANOO_FACE}_stand_{index}_body']
        scaled = image.resize((round(image.width * scale), round(image.height * scale)),
                              Image.Resampling.LANCZOS)
        frames.append((scaled, (origin['x'] * scale, origin['y'] * scale)))
    return frames


def fade(image: Image.Image, strength: float) -> Image.Image:
    faded = image.copy()
    faded.putalpha(faded.getchannel('A').point(lambda value: int(value * strength)))
    return faded


def compose(itachi: Image.Image, itachi_origin: tuple[int, int], susanoo, strength: float):
    """Itachi in front of the Susanoo; returns the picture and where the origin now sits."""
    aura, (aura_x, aura_y) = susanoo
    aura = fade(aura, strength) if strength < 1 else aura
    aura_left, aura_top = -aura_x, SUSANOO_DROP - aura_y
    itachi_left, itachi_top = -itachi_origin[0], -itachi_origin[1]
    left = round(min(aura_left, itachi_left))
    top = round(min(aura_top, itachi_top))
    right = round(max(aura_left + aura.width, itachi_left + itachi.width))
    bottom = round(max(aura_top + aura.height, itachi_top + itachi.height))
    canvas = Image.new('RGBA', (right - left, bottom - top), (0, 0, 0, 0))
    canvas.alpha_composite(aura, (round(aura_left) - left, round(aura_top) - top))
    canvas.alpha_composite(itachi.convert('RGBA'), (itachi_left - left, itachi_top - top))
    return canvas, (-left, -top)


def solid_bounds(image: Image.Image) -> tuple[int, int, int, int]:
    return image.getchannel('A').point(lambda value: 255 if value >= SOLID_ALPHA else 0).getbbox()


def recompose_frame(frame, itachi_images, aura_frames, animation: str, index: int, count: int):
    """New picture and frame record for one animation frame of Itachi."""
    value = fields(fields(frame)['value'])
    origin = fields(fields(frame)['origin'])
    strength = 1 - index / count if animation == FADE_ANIMATION else 1
    picture, (origin_x, origin_y) = compose(itachi_images[value['className']], (origin['x'], origin['y']),
                                            aura_frames[index % len(aura_frames)], strength)
    record = story.clone(frame)
    put(record, 'value', obj(swfName=f'Mob_{ITACHI_PHASE_TWO}',
                             className=value['className'].replace(f'Mob_{ITACHI_ART_TEMPLATE}', f'Mob_{ITACHI_PHASE_TWO}')))
    put(record, 'origin', obj(x=origin_x, y=origin_y))
    if 'lt' in fields(record):
        left, top, right, bottom = solid_bounds(picture)
        put(record, 'lt', obj(x=left - origin_x, y=top - origin_y))
        put(record, 'rb', obj(x=right - origin_x, y=bottom - origin_y))
        put(record, 'head', obj(x=fields(fields(record)['head'])['x'], y=top - origin_y + HEAD_MARGIN))
    return picture, record


def build_itachi_art(root, art_template):
    """The new Mob record's animations and the picture for every bitmap class."""
    itachi_images = character_art((LIVE / f'swf/Mob/Mob_{ITACHI_ART_TEMPLATE}.swf').read_bytes())
    aura_frames = susanoo_frames(root)
    pictures = {}
    for animation in ANIMATIONS:
        if animation not in fields(art_template):
            continue
        frames = fields(fields(art_template)[animation])
        rebuilt = {}
        for key in sorted(frames, key=int):
            picture, record = recompose_frame(frames[key], itachi_images, aura_frames, animation, int(key), len(frames))
            pictures[fields(fields(frames[key])['value'])['className']] = picture
            rebuilt[key] = record
        put(art_template, animation, obj(**rebuilt))
    return pictures


def rename_swf(data: bytes, old: str, new: str) -> bytes:
    body = zlib.decompress(data[8:]) if data[:3] == b'CWS' else data[8:]
    body = body.replace(old.encode(), new.encode())
    return b'CWS' + data[3:4] + struct.pack('<I', len(body) + 8) + zlib.compress(body, 9)


def build_itachi_swf(pictures: dict[str, Image.Image]) -> bytes:
    template = (LIVE / f'swf/Mob/Mob_{ITACHI_ART_TEMPLATE}.swf').read_bytes()
    header, tags = read_swf(template)
    names = class_names(tags)
    rebuilt = []
    for code, payload in tags:
        name = names.get(struct.unpack_from('<H', payload)[0]) if code == JPEG3 else None
        if name in pictures:
            rebuilt.append((code, encode_jpeg3(struct.unpack_from('<H', payload)[0], pictures[name])))
        else:
            rebuilt.append((code, payload))
    body = write_tags(header, rebuilt).replace(f'Mob_{ITACHI_ART_TEMPLATE}'.encode(), f'Mob_{ITACHI_PHASE_TWO}'.encode())
    return b'CWS' + template[3:4] + struct.pack('<I', len(body) + 8) + zlib.compress(body, 9)


# --- Mob records ---------------------------------------------------------------

def remove_key(node, key: str) -> None:
    node.dynamic[:] = [(name, value) for name, value in node.dynamic if name != key]


def to_obj(value):
    """Nested dicts become AMF objects."""
    return obj(**{key: to_obj(item) for key, item in value.items()}) if isinstance(value, dict) else value


def add_phase_two_skills(info) -> None:
    skills = fields(info)['skill']
    next_index = max(int(key) for key in fields(skills)) + 1
    for offset, skill in enumerate(PHASE_TWO_SKILLS):
        put(skills, str(next_index + offset), to_obj(skill))


def itachi_phase_two(root, mobs):
    art = story.clone(unpack(fields(mobs)[str(ITACHI_ART_TEMPLATE)]))
    info = story.clone(fields(unpack(fields(mobs)[str(ITACHI)]))['info'])
    bonus = opened_blade_bonus(root)
    for key, field in (('atk', 'atk'), ('maxhp', 'maxHP')):
        put(info, field, fields(info)[field] + bonus.get(key, 0))
    put(info, 'level', ITACHI_LEVEL)
    put(info, 'bianyi', obj())
    remove_key(info, 'link')
    portrait = story.clone(fields(fields(art)['info'])['portrait'])
    portrait_name = f'Mob_{ITACHI_PHASE_TWO}_info_portrait'
    put(fields(portrait)['value'], 'swfName', portrait_name)
    put(fields(portrait)['value'], 'className', portrait_name)
    put(info, 'portrait', portrait)
    add_phase_two_skills(info)
    pictures = build_itachi_art(root, art)
    put(art, 'info', info)
    return art, pictures


def pain_phase_two(mobs, new_id: int, source_id: int):
    record = story.clone(unpack(fields(mobs)[str(source_id)]))
    phase_one = fields(fields(unpack(fields(mobs)[str(PAIN)]))['info'])
    info = fields(record)['info']
    put(info, 'level', PAIN_LEVEL)
    put(info, 'maxHP', phase_one['maxHP'] * PAIN_STAT_MULTIPLIER)
    put(info, 'atk', phase_one['atk'] * PAIN_STAT_MULTIPLIER)
    put(info, 'bianyi', obj())
    return record


def patch_data(raw: bytes):
    node = story.amf.Parser(raw).value()
    root = fields(node)
    mobs = root['Mob']
    new_ids = [ITACHI_PHASE_TWO] + [new_id for new_id, *_ in PAIN_PHASE_TWO]
    if any(str(new_id) in fields(mobs) for new_id in new_ids):
        raise ValueError('Second-phase template ids are already occupied')
    record, pictures = itachi_phase_two(root, mobs)
    put(mobs, str(ITACHI_PHASE_TWO), story.pack(record))
    for new_id, source_id, _ in PAIN_PHASE_TWO:
        put(mobs, str(new_id), story.pack(pain_phase_two(mobs, new_id, source_id)))
    names = {ITACHI_PHASE_TWO: ITACHI_PHASE_TWO_NAME, **{new_id: name for new_id, _, name in PAIN_PHASE_TWO}}
    story.add_names(root, 'Mob', {new_id: dict(name=name) for new_id, name in names.items()})
    return story.amf.write(node), pictures


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    data, pictures = patch_data(raw)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, pictures


def install_art(pictures) -> None:
    folder = LIVE / 'swf/Mob'
    (folder / f'Mob_{ITACHI_PHASE_TWO}.swf').write_bytes(build_itachi_swf(pictures))
    portrait = (folder / f'Mob_{ITACHI_ART_TEMPLATE}_info_portrait.swf').read_bytes()
    (folder / f'Mob_{ITACHI_PHASE_TWO}_info_portrait.swf').write_bytes(
        rename_swf(portrait, f'Mob_{ITACHI_ART_TEMPLATE}', f'Mob_{ITACHI_PHASE_TWO}'))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, pictures = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], 'frames', len(pictures))
    if not apply:
        print('validated; use --apply to write')
        return
    install_art(pictures)
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
