"""Replaces the 须佐能乎 avatar effects with three painted forms at their own resolution (instead of one small picture enlarged 2.5 times).

  face 10000091   一阶   a chakra skeleton (ribcage, skull face, big bony hands), the upper body only       painted as bones-<pose>
  face 10000092   二阶   the muscled torso with the long-nosed face (new face, copied from 10000091)        painted as body-<pose>
  face 10000090   完全体 the armoured warrior with wings, two katanas and the tengu face, full body        painted as complete-<pose>

The pictures are painted by generate_susanoo_art.py after the anime and turned here into pale, see-through, lavender chakra. The painted poses are
stand, walk_a, walk_b, attack_wind, attack_cut, hit and stab_thrust (sit, cross-legged, instead of stab_thrust for the full body); only breathing and falling
are the painted pictures swayed, shifted and faded. Every animation lists the poses of its frames in order, and the lists are as long as the animation
in GameData, so frame counts and delays stay. Run with --apply to write the live files (a backup must already exist).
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
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'susanoo-deeper-and-bigger-v3'
PAINTED = Path(__file__).resolve().parents[2] / 'output/imagegen/susanoo/originals'
FORMS = {'bones': 10_000_091, 'body': 10_000_092, 'complete': 10_000_090, 'slant': 10_000_093}   # slant: the complete figure seen slanting from above, an alternative the player picks
SOURCE_FACE = 10_000_091                       # the new face is a copy of this one
FIGURE_HEIGHT = {'bones': 320, 'body': 320, 'complete': 680, 'slant': 680}   # a standing figure is this tall in pixels (the old one was 865); the full body is twice its first size
ANCHOR_DEPTH = {'bones': 0.82, 'body': 0.82, 'complete': 0.6, 'slant': 0.6}   # the avatar's origin sits this far down the standing figure: the full bodies hold the player in the belly, not at the groin
FULL_BODY_FORMS = ('complete', 'slant')
PORTRAIT_SIZE = (185, 182)
PORTRAIT_ORIGIN = (92, 90)
PAD = 6

# the lavender between the blue and the purple of chakra: dark shades and light shades of one tint, and how see-through the brightest parts are
TINT_DARK, TINT_LIGHT = np.array([62, 48, 175]), np.array([200, 190, 255])
BRIGHTEST_OPACITY = 0.95
OPACITY_CURVE = 0.9       # below 1 the dim lines and shading stay solid enough to see against any ground
# a figure cut off by the edge of its painting fades out there instead: the share of the picture's width at the sides and of its height at the bottom
EDGE_FADE = {'bones': (0.03, 0.2), 'body': (0.0, 0.0), 'complete': (0.0, 0.45), 'slant': (0.0, 0.45)}   # the legs of a full body fade out below the player's feet

TORSO_CLIPS = {
    'stand': ('stand', 'stand', 'stand_b', 'stand_b', 'stand_b', 'stand'),
    'walk': ('walk_a', 'walk_a', 'stand', 'walk_b', 'walk_b', 'stand'),
    'attack': ('attack_wind', 'attack_wind', 'attack_cut', 'attack_cut', 'attack_cut', 'stand'),
    'stab1': ('stand', 'stab_thrust', 'stab_thrust', 'stab_thrust', 'stab_thrust', 'stand'),
    'stab2': ('attack_wind', 'attack_wind', 'stab_thrust', 'stab_thrust', 'stab_thrust', 'stand'),
    'stab3': ('attack_cut', 'attack_cut', 'attack_wind', 'attack_cut', 'attack_cut', 'stand'),
}
FULL_BODY_CLIPS = {
    'stand': TORSO_CLIPS['stand'], 'walk': TORSO_CLIPS['walk'], 'attack': TORSO_CLIPS['attack'],
    'stab1': TORSO_CLIPS['attack'],
    'stab2': ('attack_wind', 'attack_wind', 'attack_cut', 'attack_cut', 'attack_cut', 'stand'),
    'stab3': ('attack_wind', 'attack_cut', 'attack_cut', 'attack_wind', 'attack_cut', 'stand'),
}
SHARED_CLIPS = {
    'dead': ('hit', 'hit', 'fade_1', 'fade_2', 'fade_3', 'fade_3'),
    'hit': ('hit',), 'jump': ('stand',), 'alert': ('stand',),
    'ladder': ('stand',) * 4, 'rope': ('stand',) * 4,
}
# the frames the painter was not asked for are the picture of another pose swayed, shifted and faded: its base, rotation in degrees (positive turns left),
# shift in pixels, stretch from the anchor, opacity. A pose that was painted is always used as painted.
DERIVED = {
    'stand_b': dict(base='stand', stretch=1.03),
    'walk_a': dict(base='stand', angle=2.5, dx=6),
    'walk_b': dict(base='stand', angle=-2.5, dx=-6),
    'hit': dict(base='stand', angle=-5, dx=-10),
    'fade_1': dict(base='hit', angle=-3, dx=-6, opacity=0.7),
    'fade_2': dict(base='hit', angle=-6, dx=-10, opacity=0.4),
    'fade_3': dict(base='hit', angle=-8, dx=-12, opacity=0.15),
}


def clips_of(form: str) -> dict[str, tuple[str, ...]]:
    sit = ('sit',) if form in FULL_BODY_FORMS else ('stand',)
    return {**(FULL_BODY_CLIPS if form in FULL_BODY_FORMS else TORSO_CLIPS), **SHARED_CLIPS, 'sit0': sit, 'sit1': sit}


def edge_ramp(length: int, share: float, *, both_ends: bool) -> np.ndarray:
    ramp = np.ones(length, dtype=np.float32)
    steps = max(1, round(length * share)) if share else 0
    for index in range(steps):
        ramp[length - 1 - index] = min(ramp[length - 1 - index], index / steps)
        if both_ends:
            ramp[index] = min(ramp[index], index / steps)
    return ramp


def ghost(path: Path, form: str) -> Image.Image:
    """The painted picture on black as see-through lavender chakra: the brightness of a pixel is its opacity, and the colour is the tint's."""
    rgb = np.asarray(Image.open(path).convert('RGB'), dtype=np.float32) / 255
    brightness = rgb.max(axis=2)
    alpha = np.clip((brightness - 0.05) / 0.9, 0, 1) ** OPACITY_CURVE * BRIGHTEST_OPACITY
    side, bottom = EDGE_FADE[form]
    alpha = alpha * edge_ramp(alpha.shape[1], side, both_ends=True)[None, :] * edge_ramp(alpha.shape[0], bottom, both_ends=False)[:, None]
    amount = brightness[..., None]
    colour = (TINT_DARK * (1 - amount) + TINT_LIGHT * amount) / 255
    orange = ((rgb[..., 0] - rgb[..., 2]) > 0.25)[..., None]       # keep the glowing eyes of the second form as painted
    colour = np.where(orange, rgb / np.maximum(brightness, 1e-3)[..., None], colour)
    return Image.fromarray((np.dstack([np.clip(colour, 0, 1), alpha]) * 255).astype(np.uint8), 'RGBA')


def moved(picture: Image.Image, anchor: tuple[float, float], *, angle=0.0, dx=0, dy=0, stretch=1.0, opacity=1.0) -> Image.Image:
    """The picture turned and stretched about the anchor, shifted, and faded: a cheap in-between of the standing pose."""
    width, height = picture.size
    result = picture
    if stretch != 1.0:
        scaled = picture.resize((width, round(height * stretch)), Image.Resampling.LANCZOS)
        shift = round(anchor[1] * (1 - stretch)) - round(anchor[1] * (stretch - 1)) * 0
        result = Image.new('RGBA', (width, height))
        result.alpha_composite(scaled, (0, round(anchor[1] - anchor[1] * stretch)))
    if angle:
        result = result.rotate(angle, resample=Image.Resampling.BICUBIC, center=anchor)
    if dx or dy:
        result = result.transform(result.size, Image.Transform.AFFINE, (1, 0, -dx, 0, 1, -dy), resample=Image.Resampling.BICUBIC)
    if opacity != 1.0:
        result.putalpha(result.getchannel('A').point(lambda value: round(value * opacity)))
    return result


def bounds(picture: Image.Image) -> tuple[int, int, int, int]:
    return picture.getchannel('A').point(lambda value: 255 if value > 24 else 0).getbbox()


def painted_poses(form: str) -> dict[str, tuple[Image.Image, tuple[int, int]]]:
    """Every pose of the form as a cropped see-through picture with its origin, all scaled and anchored by the standing picture."""
    full = {path.stem.split('-', 1)[1]: ghost(path, form) for path in sorted(PAINTED.glob(f'{form}-*.png'))}
    left, top, right, bottom = bounds(full['stand'])
    scale = FIGURE_HEIGHT[form] / (bottom - top)
    full = {pose: picture.resize((round(picture.width * scale), round(picture.height * scale)), Image.Resampling.LANCZOS) for pose, picture in full.items()}
    left, top, right, bottom = bounds(full['stand'])
    anchor = ((left + right) / 2, top + (bottom - top) * ANCHOR_DEPTH[form])
    for pose, options in DERIVED.items():
        if pose not in full:
            full[pose] = moved(full[options['base']], anchor, **{key: value for key, value in options.items() if key != 'base'})
    poses = {}
    for pose, picture in full.items():
        box = bounds(picture)
        crop = (max(0, box[0] - PAD), max(0, box[1] - PAD), min(picture.width, box[2] + PAD), min(picture.height, box[3] + PAD))
        poses[pose] = (picture.crop(crop), (round(anchor[0] - crop[0]), round(anchor[1] - crop[1])))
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
    for animation, clip in clips_of(form).items():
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
    for form, face in FORMS.items():
        existing = fields(faces).get(str(face))
        record = unpack(existing) if existing is not None else story.clone(unpack(fields(faces)[str(SOURCE_FACE)]))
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
    parser.add_argument('--preview', type=Path, help='write a contact sheet of every frame picture to this png and stop')
    arguments = parser.parse_args()
    if arguments.preview:
        sheet = Image.new('RGB', (2400, 1500), (45, 45, 60))
        for row, form in enumerate(FORMS):
            x = 10
            for pose, (picture, (ox, oy)) in painted_poses(form).items():
                sheet.paste(picture, (x, 480 + row * 500 - oy), picture)
                x += picture.width + 10
        sheet.save(arguments.preview)
        return
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], {name: len(body) for name, body in swfs.items()})
    if not arguments.apply:
        print('validated; use --apply to write')
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
