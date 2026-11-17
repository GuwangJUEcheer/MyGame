"""九尾之乱: a weekly 木叶 event after the pattern of 尾兽来袭, against the 九尾 and his four clones.

  【九尾】九喇嘛   boss, level 140, art from the 九尾 pet picture at 1.8 times its size
  【九尾分身】     four clones, level 120, the same art at its own size
  event           Friday 20:00 in 木叶 (map 100000000), two hours long, everybody can join

Both bodies take the skills of the 八尾 (尾兽玉 and friends). The art is rebuilt from the pictures
of the 九尾 pet (Pet_00000404): the pet's animations fill the monster's animations.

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
from build_purple_susanoo import class_names
from gen_gear_icons import JPEG3, decode_bitmap
from patch_tsuchikage_model import fields, obj, put, read_swf, unpack

LIVE = story.LIVE
MARKER = 'nine-tails-chaos-event-v1'

PET_ART = 'Pet_00000404'
TEMPLATE_BODY = 6000001                    # the 八尾 body: skills and animation layout
NINE_TAILS, CLONE = 2100060, 2100061
NAMES = {NINE_TAILS: '【九尾】九喇嘛', CLONE: '【九尾分身】'}
NINE_TAILS_STATS = dict(level=140, maxHP=300_000_000, atk=400_000, boss=1, firstAttack=1, exp=20000, **{'def': 60_000})
CLONE_STATS = dict(level=120, maxHP=30_000_000, atk=200_000, boss=0, firstAttack=1, exp=3000, **{'def': 25_000})
SCALES = {NINE_TAILS: 1.8, CLONE: 1.0}
CLONES_PER_ROUND = 4

NEW_EVENT_ID = '16'
EVENT_TEMPLATE_ID = '12'                   # 尾兽来袭
HUODONG_ID = 11
FRIDAY = '6'                               # GameData counts Sunday as 1
CLOCK = '20:00'
MAP_ID = 100000000                         # 木叶

PORTRAIT_SIZE = 62
HEAD_MARGIN = 14
FADE_ANIMATION = 'die1'
SOURCE_OF = {                              # monster animation -> pet animation
    'stand': 'stand0', 'move': 'move', 'jump': 'jump', 'hit1': 'stand0', 'die1': 'stand0',
    'attack1': 'attack', 'attack2': 'attack', 'attack3': 'attack', 'attack4': 'attack',
}

NOTICES = dict(
    text='恭喜#name#在九尾之乱活动中成功击杀九尾九喇嘛，平息了九尾之乱，爆出海量奖励',
    begin='【九尾之乱】活动开始啦，九尾九喇嘛带着四只分身已经暴走，请各位忍者们迅速前往，守卫木叶村!',
    fore='【九尾之乱】活动将于#time#开始，请各位忍者尽快前往木叶村地图集结，击败九尾和他的分身将获得海量奖励！',
    countdown='距九尾之乱还有',
)


def to_obj(value):
    return obj(**{key: to_obj(item) for key, item in value.items()}) if isinstance(value, dict) else value


# --- pictures of the 九尾 pet ----------------------------------------------------------

def pet_pictures() -> dict[str, Image.Image]:
    _, tags = read_swf((LIVE / f'swf/Pet/{PET_ART}.swf').read_bytes())
    names = class_names(tags)
    return {names[struct.unpack_from('<H', payload)[0]]: decode_bitmap(code, payload)[1]
            for code, payload in tags if code == JPEG3}


def pet_frames(pet, animation: str):
    """The pet's frames of one animation: class name and origin of each."""
    frames = fields(fields(pet)[animation])
    return [(fields(fields(frames[key])['value'])['className'], fields(fields(frames[key])['origin']))
            for key in sorted(frames, key=int)]


def scaled_cropped(picture: Image.Image, origin, scale: float, strength: float):
    """The picture at `scale`, cropped to its solid part, faded by `strength`; with its new origin."""
    resized = picture.resize((round(picture.width * scale), round(picture.height * scale)), Image.Resampling.LANCZOS)
    if strength < 1:
        alpha = resized.getchannel('A').point(lambda value: round(value * strength))
        resized.putalpha(alpha)
    left, top, right, bottom = resized.getchannel('A').getbbox()
    return resized.crop((left, top, right, bottom)), (origin['x'] * scale - left, origin['y'] * scale - top)


def rebuild_animation(frames, animation: str, source, pictures, scale: float, bundle: str, first_number: int):
    """Fill the monster's frames of one animation from the pet's pictures; returns records and pictures."""
    count, rebuilt, made = len(frames), {}, {}
    for position, key in enumerate(sorted(frames, key=int)):
        class_name, pet_origin = source[position % len(source)]
        strength = 1 - position / count if animation == FADE_ANIMATION else 1
        picture, (origin_x, origin_y) = scaled_cropped(pictures[class_name], pet_origin, scale, strength)
        new_name = f'{bundle}_f{first_number + position}'
        record = story.clone(frames[key])
        put(record, 'value', obj(swfName=bundle, className=new_name))
        put(record, 'origin', obj(x=origin_x, y=origin_y))
        put(record, 'lt', obj(x=-origin_x, y=-origin_y))
        put(record, 'rb', obj(x=picture.width - origin_x, y=picture.height - origin_y))
        put(record, 'head', obj(x=0, y=HEAD_MARGIN - origin_y))
        rebuilt[key] = record
        made[new_name] = picture
    return obj(**rebuilt), made


def rebuild_art(record, pet, pictures, scale: float, bundle: str) -> dict[str, Image.Image]:
    made: dict[str, Image.Image] = {}
    for animation, pet_animation in SOURCE_OF.items():
        rebuilt, new = rebuild_animation(fields(fields(record)[animation]), animation, pet_frames(pet, pet_animation),
                                         pictures, scale, bundle, len(made))
        put(record, animation, rebuilt)
        made.update(new)
    return made


def portrait_picture(pictures) -> Image.Image:
    source = pictures[f'{PET_ART}_info_portrait'].convert('RGBA')
    return source.resize((PORTRAIT_SIZE, PORTRAIT_SIZE), Image.Resampling.LANCZOS)


# --- compiling the pictures into swfs --------------------------------------------------

def distinct_pictures(pictures: dict[str, Image.Image]) -> dict[str, Image.Image]:
    """The compiler merges bitmaps with identical content into one; give every repeat its own picture
    by shifting the opacity of its corner pixel by one level per repeat (invisible)."""
    seen: dict[bytes, int] = {}
    result = {}
    for class_name, picture in pictures.items():
        content = picture.convert('RGBA').tobytes()
        repeats = seen.get(content, 0)
        seen[content] = repeats + 1
        if repeats:
            picture = picture.convert('RGBA')
            red, green, blue, alpha = picture.getpixel((0, 0))
            shifted = alpha + repeats if alpha + repeats <= 255 else alpha - repeats
            picture.putpixel((0, 0), (red, green, blue, shifted))
        result[class_name] = picture
    return result


def compile_swf(bundle: str, pictures: dict[str, Image.Image]) -> bytes:
    """One swf of embedded bitmaps, the way the existing monster bundles are made."""
    pictures = distinct_pictures(pictures)
    sdk = sasuke_models.SDK
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        (work / 'frames').mkdir()
        declarations = []
        for index, (class_name, picture) in enumerate(pictures.items()):
            picture.save(work / 'frames' / f'p{index}.png')
            (work / f'{class_name}.as').write_text(
                'package { import flash.display.BitmapData; '
                f'[Embed(source="frames/p{index}.png")] public class {class_name} extends BitmapData {{ '
                f'public function {class_name}(w:int=0,h:int=0) {{ super(w,h); }} }} }}', encoding='utf-8')
            declarations.append(f'public static var p{index}:Class = {class_name};')
        main = work / f'{bundle}_main.as'
        main.write_text('package { import flash.display.Sprite; public class ' + f'{bundle}_main'
                        + ' extends Sprite {\npublic function ' + f'{bundle}_main' + '() {}\n'
                        + '\n'.join(declarations) + '\n}}', encoding='utf-8')
        output = work / f'{bundle}.swf'
        subprocess.run([str(sasuke_models.JAVA), '-Dflexlib=' + str(sdk / 'frameworks'), '-jar', str(sdk / 'lib/mxmlc.jar'),
                        '-load-config=', '-static-link-runtime-shared-libraries=true', '-target-player=11.1',
                        '-external-library-path=' + str(sdk / 'frameworks/libs/player/27.0/playerglobal.swc'),
                        f'-source-path+={work}', '-output=' + str(output), str(main)],
                       check=True, capture_output=True)
        return output.read_bytes()


# --- the data --------------------------------------------------------------------------

def body_record(root, template_id: int, stats: dict, pictures):
    """A monster of the 八尾's layout with the 九尾's stats and art; returns the record and its art swfs."""
    mobs = root['Mob']
    record = story.clone(unpack(fields(mobs)[str(TEMPLATE_BODY)]))
    info = fields(record)['info']
    for key, value in stats.items():
        put(info, key, value)
    bundle = f'Mob_{template_id}'
    portrait_name = f'{bundle}_info_portrait'
    put(info, 'portrait', obj(value=obj(swfName=portrait_name, className=portrait_name),
                              origin=obj(x=PORTRAIT_SIZE // 2, y=PORTRAIT_SIZE // 2)))
    pet = unpack(fields(root['Pet'])[f'{404:08d}'])
    art = rebuild_art(record, pet, pictures, SCALES[template_id], bundle)
    swfs = {bundle: art, portrait_name: {portrait_name: portrait_picture(pictures)}}
    return record, swfs


def add_event(huodong) -> None:
    events = unpack(fields(huodong)['monster'])
    if NEW_EVENT_ID in fields(events):
        raise ValueError('The event id is already used')
    row = story.clone(fields(events)[EVENT_TEMPLATE_ID])
    mobs = [NINE_TAILS] + [CLONE] * CLONES_PER_ROUND
    notice = dict(beginNotice=NOTICES['begin'], bossTime=NOTICES['countdown'], foreNotice=NOTICES['fore'])
    for key, value in dict(
        text=NOTICES['text'], beginNotice=NOTICES['begin'], forenotice=NOTICES['fore'],
        timePoint=CLOCK, randTimePoints=CLOCK, day=FRIDAY, huodongId=HUODONG_ID, lastTime=7200,
        mobs=to_obj({str(index): template for index, template in enumerate(mobs)}),
        maps=to_obj({'0': MAP_ID}), notice=to_obj(notice),
    ).items():
        put(row, key, value)
    put(events, NEW_EVENT_ID, row)
    put(huodong, 'monster', story.pack(events))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    mobs = root['Mob']
    if any(str(template) in fields(mobs) for template in NAMES):
        raise ValueError('Template ids are already occupied')
    pictures = pet_pictures()
    swfs: dict[str, dict] = {}
    for template_id, stats in ((NINE_TAILS, NINE_TAILS_STATS), (CLONE, CLONE_STATS)):
        record, made = body_record(root, template_id, stats, pictures)
        put(mobs, str(template_id), story.pack(record))
        swfs.update(made)
    story.add_names(root, 'Mob', {template: dict(name=name) for template, name in NAMES.items()})
    add_event(root['Huodong'])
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
    print('sha256', manifest['runtimeGameDataSha256'], 'swfs', {name: len(p) for name, p in swfs.items()})
    if not apply:
        print('validated; use --apply to write')
        return
    for name, pictures in swfs.items():
        (LIVE / f'swf/Mob/{name}.swf').write_bytes(compile_swf(name, pictures))
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
