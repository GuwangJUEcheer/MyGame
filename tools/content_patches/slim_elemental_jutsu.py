"""Cuts the memory the 26 elemental jutsu (9503-9528) take in the client: each frame keeps only the part that is drawn.

The frames were square canvases of 1.25 times the picture's size, so a big jutsu held ten bitmaps of up to 1125 x 1125 pixels (50 MB decoded)
although most of each was clear and the first frames show a small picture. Every frame is now cropped to what it draws and anchored by its own
origin, so it appears exactly where and how big it did before.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

from PIL import Image

import add_earth_jutsu as earth
import add_elemental_jutsu as plan
import add_nine_tails_chaos as bundles
import add_shield_ninjutsu as shields
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from add_five_kage_skills import KageSkill, skill_record
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'elemental-jutsu-slim-v1'
BYTES_PER_PIXEL = 4


def cropped_frames(frames: list[Image.Image], origin: tuple[int, int]):
    """Each frame cut to its drawn part, with the origin that keeps it where it was."""
    pieces, origins = [], []
    for frame in frames:
        left, top, right, bottom = frame.getchannel('A').getbbox() or (0, 0, 1, 1)
        pieces.append(frame.crop((left, top, right, bottom)))
        origins.append((origin[0] - left, origin[1] - top))
    return pieces, origins


def decoded_megabytes(frames: list[Image.Image]) -> float:
    return sum(frame.width * frame.height for frame in frames) * BYTES_PER_PIXEL / 1e6


def set_frame_origins(record, origins) -> None:
    hit = fields(fields(record)['hit'])['0']
    for index, (x, y) in enumerate(origins):
        put(fields(hit)[str(index)], 'origin', story_obj(x, y))


def story_obj(x: int, y: int):
    from patch_tsuchikage_model import obj
    return obj(x=x, y=y)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already slimmed')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root['Skill'])['000'])
    table = fields(skills)['skill']
    swfs, before, after = {}, 0.0, 0.0
    for index, jutsu in enumerate((*plan.JUTSU, *earth.EARTH)):
        skill_id, name, _ = plan.EFFECTS[jutsu.stem]
        key = f'{skill_id:07d}'
        if key not in fields(table):
            raise ValueError(f'{key} is not in the game yet')
        frames, origin = plan.frames_of(jutsu)
        pieces, origins = cropped_frames(frames, origin)
        before, after = before + decoded_megabytes(frames), after + decoded_megabytes(pieces)
        skill = KageSkill(skill_id, jutsu.stem, name, 'attack', 'feet' if jutsu.feet else 'body', plan.described(index, jutsu), debuff=jutsu.debuff)
        bundle = f'Skill_000_skill_{key}_hit_0'
        record = skill_record(skill, root, bundle, len(pieces), origin)
        set_frame_origins(record, origins)
        put(table, key, record)
        swfs[f'swf/Skill/{bundle}.swf'] = bundles.compile_swf(bundle, {f'{bundle}_{i}': piece for i, piece in enumerate(pieces)})
        swfs[f'swf/Skill/Skill_000_skill_{key}.swf'] = art.single_swf(shields.icon_image(frames[4]), f'Skill_000_skill_{key}_icon')
    put(root['Skill'], '000', story.pack(skills))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    print(f'decoded bitmaps if all 26 are loaded: {before:.0f} MB -> {after:.0f} MB')
    return data, result, swfs


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs', round(sum(map(len, swfs.values())) / 1e6), 'MB')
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
