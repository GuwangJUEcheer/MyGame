"""佐助的试炼 as a three-phase boss that grows with every phase.

  一阶段 宇智波佐助     unchanged (the baseline for the others)
  二阶段 天之咒印佐助   HP x2, attack and defence x20 of phase one
  三阶段 博人传佐助     HP x2, attack and defence x10 of phase two, level 150, the purple
                        须佐能乎 behind him, and 地爆天星 / 月读 / 天照
  rewards               phase three pays five times phase two
  schedule              three times a day

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import struct
import subprocess
import tempfile

from PIL import Image

import build_fire_temple_gameplay as story
import fix_sasuke_trial_models as sasuke_models
from add_boss_second_phases import compose, solid_bounds
from build_purple_susanoo import class_names
from gen_gear_icons import JPEG3, decode_bitmap
from patch_tsuchikage_model import fields, obj, put, read_swf, unpack

LIVE = story.LIVE
SASUKE_FRAMES = sasuke_models.AUDIT / 'frames'
MARKER = 'sasuke-three-phase-boss-v1'

PHASE_ONE, PHASE_TWO, PHASE_THREE = 5200200, 5200201, 5200202
EVENT_ID = '15'
HP_FACTOR = 2
PHASE_TWO_STAT_FACTOR, PHASE_THREE_STAT_FACTOR = 20, 10
REWARD_FACTOR = 5
MAX_CARD_COUNT = 100    # the server caps a phase's album cards here
SCHEDULE = '12:30,18:30,21:30'
NEW_START_TIMES = ('12:30', '21:30')       # the 18:30 notices already exist
EXISTING_NOTICE_CLOCKS = ('18:25', '18:30')

ART_BUNDLE = 'Mob_5200202'   # phase three's own bundle of pictures: Sasuke with the 须佐能乎 behind him
ANIMATIONS = ('stand', 'move', 'attack1', 'attack2', 'hit1', 'die1', 'jump')
SUSANOO_FACE = 10000090
SUSANOO_TO_BODY_HEIGHT = 2.2
FADE_ANIMATION = 'die1'
HEAD_MARGIN = 14
SKILL_STANCE = 'attack2'
NEW_SKILLS = (
    dict(stance=SKILL_STANCE, skill=4010, skillRate=15, level=150, attackAfter=1200, name='地爆天星',
         hitRect=dict(lt=dict(x=-700, y=-600), rb=dict(x=700, y=400))),
    dict(stance=SKILL_STANCE, skill=3204, skillRate=10, level=150, attackAfter=900, name='月读',
         hitRect=dict(lt=dict(x=-560, y=-560), rb=dict(x=560, y=560))),
    dict(stance=SKILL_STANCE, skill=3205, skillRate=10, level=150, attackAfter=900, name='天照',
         hitRect=dict(lt=dict(x=-500, y=-350), rb=dict(x=500, y=350))),
)


def to_obj(value):
    return obj(**{key: to_obj(item) for key, item in value.items()}) if isinstance(value, dict) else value


def susanoo_swf() -> bytes:
    return (LIVE / f'swf/Char/Char_{SUSANOO_FACE}.swf').read_bytes()


# --- stats, skills, rewards, schedule --------------------------------------------------

def phase_info(mobs, template_id: int):
    record = unpack(fields(mobs)[str(template_id)])
    return record, fields(record)['info']


def grow(info, previous, stat_factor: int) -> None:
    """HP doubles from the previous phase; attack and defence multiply by `stat_factor`."""
    previous_stats = fields(previous)
    put(info, 'maxHP', previous_stats['maxHP'] * HP_FACTOR)
    for key in ('atk', 'def'):
        put(info, key, round(previous_stats[key] * stat_factor))


def set_phase_stats(mobs) -> None:
    _, one = phase_info(mobs, PHASE_ONE)
    second, second_info = phase_info(mobs, PHASE_TWO)
    third, third_info = phase_info(mobs, PHASE_THREE)
    grow(second_info, one, PHASE_TWO_STAT_FACTOR)
    grow(third_info, second_info, PHASE_THREE_STAT_FACTOR)
    put(mobs, str(PHASE_TWO), story.pack(second))
    put(mobs, str(PHASE_THREE), story.pack(third))


def add_phase_three_skills(record) -> None:
    skills = fields(fields(record)['info'])['skill']
    next_index = max(int(key) for key in fields(skills)) + 1
    for offset, skill in enumerate(NEW_SKILLS):
        put(skills, str(next_index + offset), to_obj(skill))


def scaled_reward(reward):
    """Phase two's reward, five times over: every prize row five times, every count x5."""
    result = story.clone(reward)
    rows = list(fields(fields(result)['drops']).values())
    put(result, 'drops', obj(**{str(index): row for index, row in enumerate(rows * REWARD_FACTOR)}))
    put(result, 'cardCount', min(MAX_CARD_COUNT, fields(result)['cardCount'] * REWARD_FACTOR))
    put(result, 'spiritCount', fields(result)['spiritCount'] * REWARD_FACTOR)
    put(result, 'fragmentEach', REWARD_FACTOR)
    return result


def add_notices(huodong) -> None:
    """For every new start time: the same two public notices the 18:30 round has."""
    notices = unpack(fields(huodong)['pubnotice'])
    daily = fields(notices)['daily']
    rows = {str(fields(row).get('timePoint')): row for row in fields(daily).values()
            if '佐助' in str(fields(row).get('text'))}
    next_id = max(int(key) for key in fields(daily)) + 1
    for start in NEW_START_TIMES:
        hour, minute = int(start[:2]), int(start[3:])
        warning = f'{hour:02d}:{minute - 5 if minute >= 5 else minute + 55:02d}'
        for template_clock, clock in zip(EXISTING_NOTICE_CLOCKS, (warning, start)):
            row = story.clone(rows[template_clock])
            put(row, 'timePoint', clock)
            put(row, 'text', fields(row)['text'].replace('18:30', start))
            put(daily, str(next_id), row)
            next_id += 1
    put(huodong, 'pubnotice', story.pack(notices))


def set_schedule_and_rewards(huodong) -> None:
    events = unpack(fields(huodong)['monster'])
    event = fields(events)[EVENT_ID]
    put(event, 'timePoint', SCHEDULE)
    rewards = fields(event)['phaseRewards']
    put(rewards, str(PHASE_THREE), scaled_reward(fields(rewards)[str(PHASE_TWO)]))
    put(huodong, 'monster', story.pack(events))
    add_notices(huodong)


# --- the 须佐能乎 behind phase three ----------------------------------------------------

def susanoo_stand_pictures() -> list[Image.Image]:
    """The purple 须佐能乎's standing pictures (only those are decoded: the swf is large)."""
    _, tags = read_swf(susanoo_swf())
    names = class_names(tags)
    wanted = {}
    for code, payload in tags:
        if code == JPEG3:
            name = names.get(struct.unpack_from('<H', payload)[0], '')
            if name.startswith(f'Char_{SUSANOO_FACE}_stand_') and name.endswith('_body'):
                wanted[name] = decode_bitmap(code, payload)[1]
    return [wanted[name] for name in sorted(wanted)]


def aura_frames(root, body_height: int):
    """The 须佐能乎 turned to face left like Sasuke, scaled to loom over him, with each origin."""
    stand = fields(fields(unpack(fields(root['M_Char'])[str(SUSANOO_FACE)]))['stand'])
    frames = []
    for index, picture in zip(sorted(stand, key=int), susanoo_stand_pictures()):
        origin = fields(fields(fields(stand[index])['body'])['origin'])
        bounds = picture.getchannel('A').getbbox()
        scale = body_height * SUSANOO_TO_BODY_HEIGHT / (bounds[3] - bounds[1])
        scaled = picture.resize((round(picture.width * scale), round(picture.height * scale)), Image.Resampling.LANCZOS)
        flipped = scaled.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        frames.append((flipped, (flipped.width - origin['x'] * scale, origin['y'] * scale)))
    return frames


def phase_frame_picture(class_name: str) -> Image.Image:
    """The left-facing picture of one frame of the existing Sasuke bundle."""
    return Image.open(SASUKE_FRAMES / f'{class_name.rsplit("_", 1)[1]}.png').convert('RGBA')


def rebuild_animation(frames, auras, animation: str, first_number: int):
    """Phase three's frames of one animation over the 须佐能乎: new records and pictures by class name."""
    count, rebuilt, pictures = len(frames), {}, {}
    for position, key in enumerate(sorted(frames, key=int)):
        frame = frames[key]
        old = fields(fields(frame)['value'])['className']
        origin = fields(fields(frame)['origin'])
        strength = 1 - position / count if animation == FADE_ANIMATION else 1
        picture, (origin_x, origin_y) = compose(phase_frame_picture(old), (origin['x'], origin['y']),
                                                auras[position % len(auras)], strength)
        class_name = f'{ART_BUNDLE}_f{first_number + position}'
        left, top, right, bottom = solid_bounds(picture)
        head = fields(fields(frame)['head'])
        record = story.clone(frame)
        put(record, 'value', obj(swfName=ART_BUNDLE, className=class_name))
        put(record, 'origin', obj(x=origin_x, y=origin_y))
        put(record, 'lt', obj(x=left - origin_x, y=top - origin_y))
        put(record, 'rb', obj(x=right - origin_x, y=bottom - origin_y))
        put(record, 'head', obj(x=head['x'], y=top - origin_y + HEAD_MARGIN))
        rebuilt[key] = record
        pictures[class_name] = picture
    return obj(**rebuilt), pictures


def add_susanoo_art(root, record):
    """Recompose every animation of phase three over the 须佐能乎; returns the pictures by new class name."""
    stand = fields(fields(record)['stand'])
    first = phase_frame_picture(fields(fields(stand['0'])['value'])['className'])
    bounds = first.getchannel('A').getbbox()
    auras = aura_frames(root, bounds[3] - bounds[1])
    pictures = {}
    for animation in ANIMATIONS:
        rebuilt, made = rebuild_animation(fields(fields(record)[animation]), auras, animation, len(pictures))
        put(record, animation, rebuilt)
        pictures.update(made)
    return pictures


def build_art_swf(pictures: dict[str, Image.Image]) -> bytes:
    """Compile the pictures into one swf of embedded bitmaps, the way the existing Sasuke bundle is made."""
    sdk = sasuke_models.SDK
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        (work / 'frames').mkdir()
        declarations = []
        for class_name, picture in pictures.items():
            number = class_name.rsplit('_f', 1)[1]
            picture.save(work / 'frames' / f'f{number}.png')
            (work / f'{class_name}.as').write_text(
                'package { import flash.display.BitmapData; '
                f'[Embed(source="frames/f{number}.png")] public class {class_name} extends BitmapData {{ '
                f'public function {class_name}(w:int=0,h:int=0) {{ super(w,h); }} }} }}', encoding='utf-8')
            declarations.append(f'public static var f{number}:Class = {class_name};')
        main = work / f'{ART_BUNDLE}.as'
        main.write_text('package { import flash.display.Sprite; public class ' + ART_BUNDLE
                        + ' extends Sprite {\npublic function ' + ART_BUNDLE + '() {}\n'
                        + '\n'.join(declarations) + '\n}}', encoding='utf-8')
        output = work / f'{ART_BUNDLE}.swf'
        subprocess.run([str(sasuke_models.JAVA), '-Dflexlib=' + str(sdk / 'frameworks'), '-jar', str(sdk / 'lib/mxmlc.jar'),
                        '-load-config=', '-static-link-runtime-shared-libraries=true', '-target-player=11.1',
                        '-external-library-path=' + str(sdk / 'frameworks/libs/player/27.0/playerglobal.swc'),
                        f'-source-path+={work}', '-output=' + str(output), str(main)],
                       check=True, capture_output=True)
        return output.read_bytes()


# --- assembling ------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    mobs = root['Mob']
    set_phase_stats(mobs)
    third = unpack(fields(mobs)[str(PHASE_THREE)])
    add_phase_three_skills(third)
    pictures = add_susanoo_art(root, third)
    put(mobs, str(PHASE_THREE), story.pack(third))
    set_schedule_and_rewards(root['Huodong'])
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, pictures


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
    (LIVE / f'swf/Mob/{ART_BUNDLE}.swf').write_bytes(build_art_swf(pictures))
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
