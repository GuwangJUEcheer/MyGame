"""尾兽玉 (skill 9435, which every tailed beast and the nine-tails form of 鸣人影分身 throw) gets a new picture: twelve frames of a violet
energy sphere with red lightning, painted by an image model (tools/client_src/art/tailed_beast_bomb, black turned into transparency).

The frames are drawn 700 pixels square and land where the old picture did (the same share of the picture above and beside the target).
The server's bomb rules (damage, range) are untouched: they key on the skill id.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image

import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'tailed-beast-bomb-image-model-art-v1'
SKILL_KEY = '0009435'
OLD_SIZE = (248, 246)
FRAMES = Path(__file__).resolve().parents[1] / 'client_src/art/tailed_beast_bomb'
SIZE = 700
FRAME_DELAY = 80


def frame_pictures() -> list[Image.Image]:
    paths = sorted(FRAMES.glob('frame-*.png'))
    if not paths:
        raise ValueError(f'no frames in {FRAMES}')
    return [Image.open(path).convert('RGBA').resize((SIZE, SIZE), Image.Resampling.LANCZOS) for path in paths]


def swap_frames(root) -> dict:
    skills = unpack(fields(root['Skill'])['000'])
    record = fields(fields(skills)['skill'])[SKILL_KEY]
    old_origin = fields(fields(fields(fields(record)['hit'])['0'])['0'])['origin']
    origin = (round(fields(old_origin)['x'] / OLD_SIZE[0] * SIZE), round(fields(old_origin)['y'] / OLD_SIZE[1] * SIZE))
    bundle = f'Skill_000_skill_{SKILL_KEY}_hit_0'
    pictures = {f'{bundle}_{index}': picture for index, picture in enumerate(frame_pictures())}
    frames = {str(index): obj(value=obj(swfName=bundle, className=name), origin=obj(x=origin[0], y=origin[1]), delay=FRAME_DELAY)
              for index, name in enumerate(pictures)}
    put(fields(record)['hit'], '0', obj(**frames))
    put(root['Skill'], '000', story.pack(skills))
    return {f'swf/Skill/{bundle}.swf': bundles.compile_swf(bundle, pictures)}


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already swapped')
    node = story.amf.Parser(raw).value()
    swfs = swap_frames(fields(node))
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
