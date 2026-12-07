"""The world 纲手 and 我爱罗 (and the 【木叶崩溃】我爱罗 made from him) drew the arena Kage's pictures, but kept the frame data of the older, 1.4 times taller art.

Frame data (origin, lt, rb, head) says where a picture sits on the ground and where the head is; the client puts the life bar at the head and the server's hit box follows it.
With the old numbers the new, smaller pictures hung about 55 pixels off the ground and the bar floated far above them. These records now take every action's frames from the arena
Kage whose art they share (the way redraw_boss_sets.py does for its followers); numbers, skills and drops are not touched.

Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'world-kage-frames-follow-arena-v1'
FOLLOWERS = {                    # arena Kage -> the records that draw his pictures
    '2100072': ('2100080',),     # 火影·纲手 -> 【四战】火影·纲手
    '2100073': ('2100081', '2100182'),    # 风影·我爱罗 -> 【四战】风影·我爱罗, 【木叶崩溃】我爱罗
}


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already unified')
    node = story.amf.Parser(raw).value()
    mobs = fields(node)['Mob']
    for arena, followers in FOLLOWERS.items():
        source = fields(unpack(fields(mobs)[arena]))
        for template in followers:
            record = unpack(fields(mobs)[template])
            for animation, frames in source.items():
                if animation != 'info':
                    put(record, animation, story.clone(frames))
            put(mobs, template, story.pack(record))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest = patch((LIVE / 'dat/GameData.dat').read_bytes(), json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'])
    if not apply:
        print('validated; use --apply to write')
        return
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
