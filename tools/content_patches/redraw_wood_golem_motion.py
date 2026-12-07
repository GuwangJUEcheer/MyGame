"""Gives the 【木遁】木人 (2100172) continuous animations from 20 painted poses instead of the 5 of the 16-cell sheet.

The poses are painted by generate_wood_golem_art.py (the first five) and generate_wood_golem_motion.py (fifteen more) in one style. Each animation lists
the poses of its frames in order, holding a pose by repeating it; the lists are as long as the animation's frames in GameData, so frame counts and delays stay.

  stand 6   rest, breathe in, hold, rest, breathe out, hold
  move 6    right foot down, passing, left foot down, passing  (the feet-down poses are held)
  attack1 6 crouch, raise the fists, slam, recover
  attack2 17  the smash followed by a wide arm sweep and a recovery
  hit1 2    flinch, hunch   (the second frame is added; both share the old 500 ms)
  die1 6    stagger, kneel, topple, lie

Only the monster's pictures change, not its numbers or skills. Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

import numpy as np
from PIL import Image

import add_nine_tails_chaos as bundles
import add_wood_release_skills as wood
import build_fire_temple_gameplay as story
from build_wood_golem_sheet import BODY_HEIGHT, cut_out, matched_colour
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'wood-golem-motion-v1'
PAINTED = Path(__file__).resolve().parents[2] / 'output/imagegen/wood-golem/originals'
FOOT_ROWS = 0.06            # the lowest 6% of the body's height is where the feet are
EXTRA_FRAME_DELAY = 250     # hit1 had one frame of 500 ms; two frames of 250 ms keep its length

POSE_FILES = {
    'stand': 'mokujin-2', 'stand_in': 'motion-stand_in', 'stand_out': 'motion-stand_out',
    'walk_right': 'pose-walk', 'walk_left': 'motion-walk_left', 'walk_pass_a': 'motion-walk_pass_a', 'walk_pass_b': 'motion-walk_pass_b',
    'attack_raise': 'pose-attack', 'attack_crouch': 'motion-attack_crouch', 'attack_slam': 'motion-attack_slam', 'attack_recover': 'motion-attack_recover',
    'sweep_back': 'motion-sweep_back', 'sweep_mid': 'motion-sweep_mid', 'sweep_end': 'motion-sweep_end',
    'hit': 'pose-hit', 'hit_back': 'motion-hit_back',
    'die_stagger': 'motion-die_stagger', 'die_kneel': 'motion-die_kneel', 'fallen': 'pose-fallen', 'die_lying': 'motion-die_lying',
}
CLIPS = {
    'stand': ('stand', 'stand_in', 'stand_in', 'stand', 'stand_out', 'stand_out'),
    'move': ('walk_right', 'walk_right', 'walk_pass_a', 'walk_left', 'walk_left', 'walk_pass_b'),
    'jump': ('stand',),
    'attack1': ('attack_crouch', 'attack_crouch', 'attack_raise', 'attack_raise', 'attack_slam', 'attack_recover'),
    'attack2': ('stand_in', 'attack_crouch', 'attack_crouch', 'attack_raise', 'attack_raise', 'attack_slam', 'attack_slam', 'attack_recover',
                'sweep_back', 'sweep_back', 'sweep_mid', 'sweep_mid', 'sweep_end', 'sweep_end', 'sweep_end', 'attack_recover', 'stand'),
    'hit1': ('hit', 'hit_back'),
    'die1': ('die_stagger', 'die_stagger', 'die_kneel', 'die_kneel', 'fallen', 'die_lying'),
}


def foot_x(figure: Image.Image) -> int:
    """Where the figure stands: the middle of its lowest pixels (a leaning or kneeling body is not centred on its bounding box)."""
    solid = np.asarray(figure.getchannel('A')) > 128
    rows = max(1, round(figure.height * FOOT_ROWS))
    columns = np.nonzero(solid[-rows:].any(axis=0))[0]
    return int(columns.mean()) if len(columns) else figure.width // 2


def painted_poses() -> tuple[dict[str, Image.Image], dict[str, tuple[int, int]]]:
    """Every pose cut out of its black background, in the standing pose's colours, at the standing pose's scale; with its foot point."""
    figures = {name: cut_out(PAINTED / f'{file}.png') for name, file in POSE_FILES.items()}
    stand = figures['stand']
    scale = BODY_HEIGHT / stand.height
    pictures, feet = {}, {}
    for name, figure in figures.items():
        figure = figure if name == 'stand' else matched_colour(figure, stand)
        picture = figure.resize((round(figure.width * scale), round(figure.height * scale)), Image.Resampling.LANCZOS)
        pictures[name], feet[name] = picture, (foot_x(picture), picture.height)
    return pictures, feet


def widen(frames, count: int) -> None:
    """Give an animation `count` frames by copying its last one."""
    keys = sorted(fields(frames), key=int)
    for number in range(len(keys), count):
        copy = story.clone(fields(frames)[keys[-1]])
        put(copy, 'delay', EXTRA_FRAME_DELAY)
        put(frames, str(number), copy)
    if len(keys) < count:
        for key in keys:
            put(fields(frames)[key], 'delay', EXTRA_FRAME_DELAY)


def paint_motion(record) -> dict:
    pictures, feet = painted_poses()
    scale = wood.GOLEM_BODY_HEIGHT / pictures['stand'].height
    bundle, made = f'Mob_{wood.GOLEM.template_id}', {}
    for animation, clip in CLIPS.items():
        frames = fields(record)[animation]
        widen(frames, len(clip))
        if len(fields(frames)) != len(clip):
            raise ValueError(f'{animation} has {len(fields(frames))} frames but its clip {len(clip)} poses')
        source = [(pose, {'x': feet[pose][0], 'y': feet[pose][1]}) for pose in clip]
        rebuilt, new = bundles.rebuild_animation(fields(frames), animation, source, pictures, scale, bundle, len(made))
        put(record, animation, rebuilt)
        made.update(new)
    portrait_name = f'{bundle}_info_portrait'
    stand = pictures['stand']
    portrait = stand.copy()
    portrait.thumbnail((60, 60), Image.Resampling.LANCZOS)
    canvas = Image.new('RGBA', (62, 62))
    canvas.alpha_composite(portrait, ((62 - portrait.width) // 2, 61 - portrait.height))
    put(fields(record)['info'], 'portrait', obj(value=obj(swfName=portrait_name, className=portrait_name), origin=obj(x=31, y=31)))
    return {f'swf/Mob/{bundle}.swf': bundles.compile_swf(bundle, made),
            f'swf/Mob/{portrait_name}.swf': bundles.compile_swf(portrait_name, {portrait_name: canvas})}


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already redrawn')
    node = story.amf.Parser(raw).value()
    mobs = fields(node)['Mob']
    record = unpack(fields(mobs)[str(wood.GOLEM.template_id)])
    swfs = paint_motion(record)
    put(mobs, str(wood.GOLEM.template_id), story.pack(record))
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
