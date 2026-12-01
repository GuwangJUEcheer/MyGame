"""The pictures of the 仙法 rasengan effects, painted by Seedream (generate_rasengan_art.py), written into GameData:

  skill 9470  仙法·超大玉螺旋丸   its hit picture: the sphere forms, spins, then bursts into a shock ring that fades
  skill 9202  (new) the 仙法螺旋手里剑's own pictures, used by the client when the shuriken stage is 8 (patch_sage_shuriken_art_client.py):
              ball   the thick white pinwheel in flight, turning
              hit    the translucent blue-white half-sphere dome with needles rising around the target, then bursting

Every picture is keyed from its black background (brightness becomes opacity), faded toward its edges so the square of the
picture never shows, and scaled; the in-between frames are painted pictures too (small, middle, full, burst) with only turning and fading done here.

python paint_sage_rasengan_effects.py [--preview folder] [--apply]
  --preview   writes every frame of the three animations (on a dark ground) into the folder, nothing else
  --apply     writes the live files (a backup of GameData.dat must already exist)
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
MARKER = 'sage-rasengan-effects-v1'
PAINTED = Path(__file__).resolve().parents[2] / 'output/imagegen/rasengan/originals'
SHURIKEN_SKILL, BIG_RASENGAN_SKILL = '0009202', '0009470'
EDGE_FADE_FROM = 0.72        # opacity fades out between this share of the picture's half width and its edge
OPAQUE_AT = 0.86             # brightness at which a picture is fully opaque (below it, translucent)


def keyed(name: str) -> Image.Image:
    """A painted picture on pure black as a translucent picture: opacity from brightness, soft toward the edges."""
    picture = np.asarray(Image.open(PAINTED / f'{name}.png').convert('RGB'), dtype=np.float32) / 255
    brightness = picture.max(axis=2)
    alpha = np.clip(brightness / OPAQUE_AT, 0, 1)
    colour = np.clip(picture / np.maximum(alpha[..., None], 1e-3), 0, 1)
    height, width = alpha.shape
    y, x = np.mgrid[0:height, 0:width]
    distance = np.maximum(np.abs(x - width / 2) / (width / 2), np.abs(y - height / 2) / (height / 2))
    alpha *= np.clip((1 - distance) / (1 - EDGE_FADE_FROM), 0, 1)
    rgba = np.dstack([colour, alpha]) * 255
    return Image.fromarray(rgba.astype(np.uint8), 'RGBA')


def base_row(picture: Image.Image) -> int:
    """The lowest row that holds a solid part of the picture: where a dome stands."""
    solid = np.asarray(picture.getchannel('A')) > 160
    return int(np.nonzero(solid.any(axis=1))[0].max())


def frame(canvas: int, scale: float, picture: Image.Image, turn: float = 0, grow: float = 1, opacity: float = 1,
          anchor: tuple[float, float] = (0.5, 0.5), place: tuple[float, float] = (0.5, 0.5)) -> Image.Image:
    """The picture on a square canvas: scaled, turned and faded. `anchor` is the share of the picture that lands on `place` of the canvas."""
    size = round(picture.width * scale * grow)
    shown = picture.resize((size, size), Image.Resampling.LANCZOS).rotate(turn, Image.Resampling.BICUBIC, expand=False)
    if opacity < 1:
        shown.putalpha(shown.getchannel('A').point(lambda value: round(value * opacity)))
    result = Image.new('RGBA', (canvas, canvas))
    result.alpha_composite(shown, (round(canvas * place[0] - size * anchor[0]), round(canvas * place[1] - size * anchor[1])))
    return result


# --- the three animations: lists of (picture name, pictures) -------------------------------------------------

BIG_SIZE, BIG_ORIGIN, BIG_DELAY = 640, (320, 448), 80
BIG_SCALE = BIG_SIZE / 2048


def big_rasengan_frames() -> list[Image.Image]:
    small, middle, full, burst = (keyed(name) for name in ('big_ball_small', 'big_ball_mid', 'big_ball', 'big_ball_burst'))
    place = (BIG_ORIGIN[0] / BIG_SIZE, 0.5 * BIG_ORIGIN[1] / BIG_SIZE + 0.15)
    make = lambda picture, **options: frame(BIG_SIZE, BIG_SCALE, picture, place=place, **options)    # noqa: E731
    return ([make(small), make(middle)] + [make(full, turn=-10 * step) for step in range(4)]
            + [make(burst, grow=0.62), make(burst, grow=0.78, opacity=0.9), make(burst, grow=0.92, opacity=0.65),
               make(burst, grow=1.05, opacity=0.4), make(burst, grow=1.15, opacity=0.18)])


SHURIKEN_SIZE, SHURIKEN_SCALE, SHURIKEN_DELAY = 140, 0.060, 40
SHURIKEN_TURN = 30                  # the pinwheel looks the same after half a turn: six steps of 30 degrees make a full cycle
SHURIKEN_HEIGHT_ABOVE_FEET = 42


def shuriken_frames() -> list[Image.Image]:
    pinwheel = keyed('shuriken')
    return [frame(SHURIKEN_SIZE, SHURIKEN_SCALE, pinwheel, turn=-SHURIKEN_TURN * step) for step in range(180 // SHURIKEN_TURN)]


DOME_SIZE, DOME_SCALE, DOME_DELAY = 280, 280 / 2048, 90
DOME_BASE = 0.8                     # where the dome's flat bottom is on the canvas (share of its height)
HIT_RAISE = 30                      # the client draws a shuriken hit 30 pixels above the target's feet (SkillDataTool.getHitPosYOffset of skill 0)
RIM_HALF = 6                        # half the height of the dome's elliptical bottom edge: its middle line, not its lowest pixel, stands on the ground
DOME_ORIGIN_Y = round(DOME_SIZE * DOME_BASE) - HIT_RAISE - RIM_HALF


def dome_frames() -> list[Image.Image]:
    small, middle, full, burst = (keyed(name) for name in ('dome_small', 'dome_mid', 'dome', 'dome_burst'))
    base = base_row(full) / full.height

    def make(picture: Image.Image, **options) -> Image.Image:
        # stand the picture on the canvas by its own flat bottom, so the small and middle domes grow from the ground
        row = base_row(picture) / picture.height if picture is not burst else base
        return frame(DOME_SIZE, DOME_SCALE, picture, anchor=(0.5, row), place=(0.5, DOME_BASE), **options)

    breathing = [1.0, 1.015, 1.03, 1.015]
    return ([make(small), make(middle)] + [make(full, grow=grow) for grow in breathing * 2]
            + [make(burst, grow=1.0), make(burst, grow=1.06, opacity=0.8), make(burst, grow=1.12, opacity=0.5), make(burst, grow=1.18, opacity=0.2)])


# --- GameData ------------------------------------------------------------------------------------------------

def animation(bundle: str, pictures: list[Image.Image], origin: tuple[int, int], delay: int):
    """Frame records of one animation and the pictures to compile (one class per picture)."""
    named = {f'{bundle}_{index}': picture for index, picture in enumerate(pictures)}
    records = {str(index): obj(value=obj(swfName=bundle, className=name), origin=obj(x=origin[0], y=origin[1]), delay=delay)
               for index, name in enumerate(named)}
    return obj(**records), named


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already painted')
    node = story.amf.Parser(raw).value()
    skills = unpack(fields(fields(node)['Skill'])['000'])
    table = fields(skills)['skill']
    if SHURIKEN_SKILL in fields(table):
        raise ValueError('skill 9202 is already there')
    swfs = {}

    big_bundle = f'Skill_000_skill_{BIG_RASENGAN_SKILL}_hit_0'
    big, pictures = animation(big_bundle, big_rasengan_frames(), BIG_ORIGIN, BIG_DELAY)
    put(fields(fields(table)[BIG_RASENGAN_SKILL])['hit'], '0', big)
    swfs[f'swf/Skill/{big_bundle}.swf'] = bundles.compile_swf(big_bundle, pictures)

    ball_bundle = f'Skill_000_skill_{SHURIKEN_SKILL}_ball'
    ball, pictures = animation(ball_bundle, shuriken_frames(), (SHURIKEN_SIZE // 2, SHURIKEN_SIZE // 2 + SHURIKEN_HEIGHT_ABOVE_FEET), SHURIKEN_DELAY)
    swfs[f'swf/Skill/{ball_bundle}.swf'] = bundles.compile_swf(ball_bundle, pictures)

    hit_bundle = f'Skill_000_skill_{SHURIKEN_SKILL}_hit_0'
    hit, pictures = animation(hit_bundle, dome_frames(), (DOME_SIZE // 2, DOME_ORIGIN_Y), DOME_DELAY)
    swfs[f'swf/Skill/{hit_bundle}.swf'] = bundles.compile_swf(hit_bundle, pictures)

    table.dynamic.append((SHURIKEN_SKILL, obj(ball=ball, hit=obj(**{'0': hit}))))
    put(fields(node)['Skill'], '000', story.pack(skills))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swfs


def write_preview(folder: Path) -> None:
    """Every frame on a mid-grey ground, one folder per animation."""
    for name, frames in (('big', big_rasengan_frames()), ('shuriken', shuriken_frames()), ('dome', dome_frames())):
        target = folder / name
        target.mkdir(parents=True, exist_ok=True)
        for index, picture in enumerate(frames):
            ground = Image.new('RGBA', picture.size, (96, 108, 128, 255))
            ground.alpha_composite(picture)
            ground.convert('RGB').save(target / f'{index:02d}.png')
        print(name, len(frames), 'frames', frames[0].size)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--preview', type=Path)
    parser.add_argument('--apply', action='store_true')
    arguments = parser.parse_args()
    if arguments.preview:
        return write_preview(arguments.preview)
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
