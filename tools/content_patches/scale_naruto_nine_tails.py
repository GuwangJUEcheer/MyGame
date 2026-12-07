"""【四战】鸣人影分身·九尾 stands as big as the 一尾·守鹤 (650 x 547 against the 九尾九喇嘛's 498 x 446: every picture 1.25 times larger).

The record keeps the 九尾九喇嘛's animations; each frame is redrawn at the new size into its own bundle, swf/Mob/Mob_2100171.swf.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct

import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
from build_purple_susanoo import class_names
from gen_gear_icons import decode_bitmap
from patch_tsuchikage_model import fields, obj, put, read_swf, unpack

LIVE = story.LIVE
MARKER = 'naruto-nine-tails-as-big-as-the-one-tail-v1'
TEMPLATE = 2_100_171
SCALE = 1.25
ANIMATIONS = ('stand', 'move', 'jump', 'hit1', 'die1', 'attack1', 'attack2', 'attack3', 'attack4')


def pictures_of(swf_name: str, cache: dict) -> dict:
    if swf_name not in cache:
        _, tags = read_swf((LIVE / f'swf/Mob/{swf_name}.swf').read_bytes())
        names = class_names(tags)
        cache[swf_name] = {names[struct.unpack_from('<H', payload)[0]]: decode_bitmap(code, payload)[1]
                           for code, payload in tags if code in (35, 36)}
    return cache[swf_name]


def rescale(record, bundle: str) -> dict:
    """Every frame of every animation redrawn at SCALE; returns the new pictures by class name."""
    cache, made = {}, {}
    for animation in ANIMATIONS:
        if animation not in fields(record):
            continue
        frames = fields(fields(record)[animation])
        rebuilt = {}
        for key in sorted(frames, key=int):
            frame = frames[key]
            value = fields(fields(frame)['value'])
            origin = fields(fields(frame)['origin'])
            picture, (origin_x, origin_y) = bundles.scaled_cropped(pictures_of(value['swfName'], cache)[value['className']], origin, SCALE, 1)
            new_name = f'{bundle}_f{len(made)}'
            copy = story.clone(frame)
            put(copy, 'value', obj(swfName=bundle, className=new_name))
            put(copy, 'origin', obj(x=origin_x, y=origin_y))
            put(copy, 'lt', obj(x=-origin_x, y=-origin_y))
            put(copy, 'rb', obj(x=picture.width - origin_x, y=picture.height - origin_y))
            put(copy, 'head', obj(x=0, y=bundles.HEAD_MARGIN - origin_y))
            rebuilt[key] = copy
            made[new_name] = picture
        put(record, animation, obj(**rebuilt))
    return made


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already scaled')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    record = unpack(fields(root['Mob'])[str(TEMPLATE)])
    bundle = f'Mob_{TEMPLATE}'
    made = rescale(record, bundle)
    put(root['Mob'], str(TEMPLATE), story.pack(record))
    swf = bundles.compile_swf(bundle, made)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, {f'swf/Mob/{bundle}.swf': swf}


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
