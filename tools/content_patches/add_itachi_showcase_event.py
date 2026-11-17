"""宇智波鼬现身: a manual-only event that puts one 宇智波鼬 (the world Boss, 2100008) in 木叶.

Its day is 8, which no weekday matches, so it never starts by itself; the GM panel (or
POST /api/gm/action start-event with eventKey monster-event:12) starts it for a look at his Susanoo.

Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'itachi-showcase-event-v1'
NEW_EVENT_ID, TEMPLATE_EVENT_ID = '17', '12'
HUODONG_ID = 12
ITACHI, KONOHA = 2100008, 100000000
NEVER_DAY = '8'
TEXT = dict(
    text='恭喜#name#在宇智波鼬现身活动中击败了宇智波鼬',
    begin='【宇智波鼬】现身木叶，请各位忍者前往挑战！',
    fore='【宇智波鼬】即将现身木叶！',
    countdown='距宇智波鼬现身还有',
)


def add_event(huodong) -> None:
    events = unpack(fields(huodong)['monster'])
    if NEW_EVENT_ID in fields(events):
        raise ValueError('The event id is already used')
    row = story.clone(fields(events)[TEMPLATE_EVENT_ID])
    notice = obj(beginNotice=TEXT['begin'], bossTime=TEXT['countdown'], foreNotice=TEXT['fore'])
    for key, value in dict(
        text=TEXT['text'], beginNotice=TEXT['begin'], forenotice=TEXT['fore'], day=NEVER_DAY,
        huodongId=HUODONG_ID, lastTime=7200, mobs=obj(**{'0': ITACHI}), maps=obj(**{'0': KONOHA}), notice=notice,
    ).items():
        put(row, key, value)
    put(events, NEW_EVENT_ID, row)
    put(huodong, 'monster', story.pack(events))


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    add_event(fields(node)['Huodong'])
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'])
    if not apply:
        print('validated; use --apply to write')
        return
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
