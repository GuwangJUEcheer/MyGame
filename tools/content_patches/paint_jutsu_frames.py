"""The new elemental jutsu (9503-9528) animate from seven painted pictures each (generate_jutsu_frames.py) instead of one picture swelled and faded in code.

Each picture is keyed from its black (brightness becomes opacity), and its edges fade out so the square of the picture never shows. All seven pictures of a
jutsu share one scale and one placement, taken from its full-size picture, so the effect stays put while it grows, peaks and tears apart. The frames keep
the jutsu's anchor (the target's body, or its feet for the ground effects) and size; each frame has its own length so the peak holds longer.

The skills, damage, texts and owners are not touched: only each skill's picture record and its picture files.

python paint_jutsu_frames.py [--only stem ...] [--preview folder] [--apply]
  --preview   writes a contact sheet and an animated GIF per jutsu (on a dark ground) into the folder, nothing else
  --apply     writes the live files (a backup of GameData.dat must already exist)
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

import numpy as np
from PIL import Image

import add_earth_jutsu as earth
import add_elemental_jutsu as plan
import add_nine_tails_chaos as bundles
import add_shield_ninjutsu as shields
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from add_five_kage_skills import effect_frames
from generate_jutsu_frames import FRAMES, ORDER, PEAK_STAGE, frame_path
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'elemental-jutsu-painted-frames-v1'
ALL_JUTSU = (*plan.JUTSU, *earth.EARTH)
CANVAS_OVER_SIZE = 1.5        # the canvas is this much bigger than the jutsu's size, room for the spread-out last frames
EDGE_FADE_FROM = 0.80         # opacity fades out between this share of the picture's half width and its edge
GLOW = 0.5                    # the soft halo of its own light behind every frame
# how long each frame stays (ms), in the order of generate_jutsu_frames.ORDER: it appears quickly, holds at the peak, then lingers while it fades
FRAME_DELAYS = (60, 70, 70, 130, 130, 90, 120)


def keyed(path: Path, feather: float = 0) -> Image.Image:
    """The picture on black as a glow: opacity from brightness, soft toward the edges (and, for a picture the model painted up to a straight edge, toward that one)."""
    picture = plan.key_out_black(Image.open(path))
    if feather:
        box = solid_box(picture)
        picture.paste(plan.feathered(picture.crop(box), feather), box)
    alpha = np.asarray(picture.getchannel('A'), dtype=np.float32)
    height, width = alpha.shape
    y, x = np.mgrid[0:height, 0:width]
    distance = np.maximum(np.abs(x - width / 2) / (width / 2), np.abs(y - height / 2) / (height / 2))
    alpha *= np.clip((1 - distance) / (1 - EDGE_FADE_FROM), 0, 1)
    picture.putalpha(Image.fromarray(alpha.astype(np.uint8), 'L'))
    return picture


def solid_box(picture: Image.Image) -> tuple[int, int, int, int]:
    return picture.getchannel('A').point(lambda value: 255 if value > 24 else 0).getbbox()


def cut_to_picture(frame: Image.Image, origin: tuple[int, int]) -> tuple[Image.Image, tuple[int, int]]:
    """The frame cropped to what is visible in it, and the anchor's place in the cropped picture (each frame keeps its own box, the file stays small)."""
    left, top, right, bottom = frame.getchannel('A').point(lambda value: 255 if value > 2 else 0).getbbox()
    return frame.crop((left, top, right, bottom)), (origin[0] - left, origin[1] - top)


def frames_of(jutsu: plan.Jutsu, longest: int | None = None) -> tuple[list[Image.Image], tuple[int, int]]:
    """The seven frames on one canvas, and the anchor. `longest` is the jutsu's size in pixels (default: the elemental jutsu's table)."""
    longest = longest or plan.SIZE_OF.get(jutsu.stem, plan.MEDIUM)
    side = round(longest * CANVAS_OVER_SIZE)
    pictures = [keyed(frame_path(jutsu.stem, stage), plan.FEATHERED.get(jutsu.stem, 0)) for stage in ORDER]
    left, top, right, bottom = solid_box(pictures[ORDER.index(PEAK_STAGE)])
    scale = longest / max(right - left, bottom - top)
    centre_x = (left + right) / 2 * scale
    # where the full-size picture's anchor point (its middle, or its bottom for ground effects) lands on the canvas
    anchor_y = (bottom if jutsu.feet else (top + bottom) / 2) * scale
    land_y = side - plan.FEET_MARGIN if jutsu.feet else side // 2
    frames = []
    for picture in pictures:
        size = round(picture.width * scale)
        shown = picture.resize((size, size), Image.Resampling.LANCZOS)
        shown = plan.lit(shown, GLOW, 0)
        canvas = Image.new('RGBA', (side, side), (0, 0, 0, 0))
        canvas.alpha_composite(shown, (round(side / 2 - centre_x), round(land_y - anchor_y)))
        frames.append(canvas)
    origin = (side // 2, side - plan.FEET_MARGIN - 6) if jutsu.feet else (side // 2, side // 2 + shields.BODY_CENTRE_ABOVE_FEET)
    return frames, origin


def write_previews(folder: Path, stems: list[str]) -> None:
    folder.mkdir(parents=True, exist_ok=True)
    ground = (24, 28, 44, 255)
    for jutsu in ALL_JUTSU:
        if jutsu.stem not in stems:
            continue
        frames, _ = frames_of(jutsu)
        shown = []
        for frame in frames:
            tile = Image.new('RGBA', frame.size, ground)
            tile.alpha_composite(frame)
            shown.append(tile.convert('RGB').resize((320, 320), Image.Resampling.LANCZOS))
        sheet = Image.new('RGB', (320 * len(shown), 320))
        for column, tile in enumerate(shown):
            sheet.paste(tile, (column * 320, 0))
        sheet.save(folder / f'{jutsu.stem}.png')
        shown[0].save(folder / f'{jutsu.stem}.gif', save_all=True, append_images=shown[1:], duration=list(FRAME_DELAYS), loop=0)
        print(jutsu.stem, len(frames), 'frames', frames[0].size)


def patch(raw: bytes, manifest: dict, stems: list[str]):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already painted')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    swfs = {}
    for jutsu in ALL_JUTSU:
        if jutsu.stem not in stems:
            continue
        skill_id = plan.EFFECTS[jutsu.stem][0]
        key = f'{skill_id:07d}'
        if key not in fields(table):
            raise ValueError(f'{key} is not in the game yet')
        frames, origin = frames_of(jutsu)
        bundle = f'Skill_000_skill_{key}_hit_0'
        cuts = [cut_to_picture(frame, origin) for frame in frames]
        hit = effect_frames(bundle, len(frames), origin)
        for record, (_, frame_origin), delay in zip(fields(hit).values(), cuts, FRAME_DELAYS):
            put(record, 'delay', delay)
            put(record, 'origin', obj(x=frame_origin[0], y=frame_origin[1]))
        put(fields(table)[key], 'hit', obj(**{'0': hit}))        # only the picture: the skill's numbers, texts and owners stay as they are
        swfs[f'swf/Skill/{bundle}.swf'] = bundles.compile_swf(bundle, bundles.distinct_pictures({f'{bundle}_{i}': cut for i, (cut, _) in enumerate(cuts)}))
        swfs[f'swf/Skill/Skill_000_skill_{key}.swf'] = art.single_swf(shields.icon_image(frames[ORDER.index(PEAK_STAGE)]), f'Skill_000_skill_{key}_icon')
    put(root['Skill'], '000', story.pack(skills))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swfs


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--only', nargs='*', default=None)
    parser.add_argument('--preview', type=Path)
    parser.add_argument('--apply', action='store_true')
    arguments = parser.parse_args()
    stems = arguments.only or [jutsu.stem for jutsu in ALL_JUTSU if frame_path(jutsu.stem, ORDER[0]).exists()]
    if arguments.preview:
        return write_previews(arguments.preview, stems)
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')), stems)
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs', round(sum(map(len, swfs.values())) / 1e6), 'MB')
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
