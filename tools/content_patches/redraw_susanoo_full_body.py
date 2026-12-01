"""Replaces the two 须佐能乎 avatar effects with painted full-body figures at their own resolution (instead of a small picture enlarged 2.5 times).

  face 10000091   须佐一/二阶段  (a armoured warrior with a sword)       poses painted as stage-<pose>
  face 10000090   完全体须佐能乎 (winged warrior with sword and gourd)   poses painted as complete-<pose>

The pictures are painted by generate_susanoo_art.py. Every animation of a face lists the poses of its frames in order (a pose is held by repeating it); the lists
are as long as the animation in GameData, so frame counts and delays stay. The figure's feet are the avatar's origin. Run with --apply to write the live files
(a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

import numpy as np
from PIL import Image

import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
from add_elemental_jutsu import key_out_black
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'susanoo-full-body-v1'
PAINTED = Path(__file__).resolve().parents[2] / 'output/imagegen/susanoo/originals'
FIGURE_HEIGHT = 340         # a standing figure is this tall in pixels (the old one was 865 and a blown-up small picture)
PORTRAIT_SIZE = (185, 182)
PORTRAIT_ORIGIN = (92, 90)
FOOT_ROWS = 0.06            # the lowest 6% of a standing figure's height is where its feet are
FACES = {'stage': 10_000_091, 'complete': 10_000_090}
LANDSCAPE_POSES = ('attack_cut', 'stab_thrust', 'dead')   # painted on a wider, shorter canvas: the figure comes out smaller
LYING_POSES = ('dead',)

CLIPS = {
    'stand': ('stand', 'stand', 'stand_b', 'stand_b', 'stand_b', 'stand'),
    'walk': ('walk_a', 'walk_a', 'stand', 'walk_b', 'walk_b', 'stand'),
    'attack': ('attack_wind', 'attack_wind', 'attack_cut', 'attack_cut', 'attack_cut', 'stand'),
    'stab1': ('stab_wind', 'stab_wind', 'stab_thrust', 'stab_thrust', 'stab_thrust', 'stand'),
    'stab2': ('stab_wind', 'stab_wind', 'stab_thrust', 'stab_thrust', 'stab_thrust', 'stand'),
    'stab3': ('stab_wind', 'stab_wind', 'stab_thrust', 'stab_thrust', 'stab_thrust', 'stand'),
    'dead': ('hit', 'hit', 'dead', 'dead', 'dead', 'dead'),
    'hit': ('hit',), 'jump': ('stand',), 'alert': ('stand',), 'sit0': ('stand',), 'sit1': ('stand',),
    'ladder': ('stand',) * 4, 'rope': ('stand',) * 4,
}


def trimmed(picture: Image.Image) -> Image.Image:
    return picture.crop(picture.getchannel('A').point(lambda value: 255 if value > 24 else 0).getbbox())


def foot_x(figure: Image.Image, pose: str) -> int:
    """Where the figure stands: the middle of its lowest pixels; a lying figure is centred."""
    if pose in LYING_POSES:
        return figure.width // 2
    solid = np.asarray(figure.getchannel('A')) > 100
    rows = max(1, round(figure.height * FOOT_ROWS))
    columns = np.nonzero(solid[-rows:].any(axis=0))[0]
    return int(columns.mean()) if len(columns) else figure.width // 2


def painted_poses(form: str) -> dict[str, tuple[Image.Image, tuple[int, int]]]:
    """Every pose of the form keyed out of its black background at the standing pose's scale, with its origin (the feet)."""
    figures = {path.stem.split('-', 1)[1]: trimmed(key_out_black(Image.open(path))) for path in sorted(PAINTED.glob(f'{form}-*.png'))}
    scale = FIGURE_HEIGHT / figures['stand'].height
    poses = {}
    for pose, figure in figures.items():
        pose_scale = scale * (4 / 3) ** 0.5 if pose in LANDSCAPE_POSES else scale
        size = (round(figure.width * pose_scale), round(figure.height * pose_scale))
        picture = figure.resize(size, Image.Resampling.LANCZOS)
        poses[pose] = (picture, (foot_x(picture, pose), picture.height - 4))
    return poses


def portrait(stand: Image.Image) -> Image.Image:
    figure = stand.copy()
    figure.thumbnail(PORTRAIT_SIZE, Image.Resampling.LANCZOS)
    canvas = Image.new('RGBA', PORTRAIT_SIZE)
    canvas.alpha_composite(figure, ((PORTRAIT_SIZE[0] - figure.width) // 2, PORTRAIT_SIZE[1] - figure.height))
    return canvas


def paint_face(record, form: str, bundle: str) -> bytes:
    poses = painted_poses(form)
    pictures = {}
    for animation, clip in CLIPS.items():
        frames = fields(fields(record)[animation])
        if len(frames) != len(clip):
            raise ValueError(f'{animation} has {len(frames)} frames but its clip {len(clip)} poses')
        for key, pose in zip(sorted(frames, key=int), clip):
            picture, (origin_x, origin_y) = poses[pose]
            class_name = f'{bundle}_{pose}'
            body = fields(frames[key])['body']
            put(body, 'value', obj(swfName=bundle, className=class_name))
            put(body, 'origin', obj(x=origin_x, y=origin_y))
            pictures[class_name] = picture
    portrait_name = f'{bundle}_info_portrait'
    pictures[portrait_name] = portrait(poses['stand'][0])
    put(fields(record)['info'], 'portrait', obj(value=obj(swfName=bundle, className=portrait_name), origin=obj(x=PORTRAIT_ORIGIN[0], y=PORTRAIT_ORIGIN[1])))
    return bundles.compile_swf(bundle, pictures)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already redrawn')
    node = story.amf.Parser(raw).value()
    faces = fields(node)['M_Char']
    swfs = {}
    for form, face in FACES.items():
        record = unpack(fields(faces)[str(face)])
        swfs[f'swf/Char/Char_{face}.swf'] = paint_face(record, form, f'Char_{face}')
        put(faces, str(face), story.pack(record))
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
