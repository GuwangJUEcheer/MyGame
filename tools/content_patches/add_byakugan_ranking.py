"""六道后裔榜: a ranking tab (and cloud title badge) for everyone who has opened the 白眼.

Menu 23 of Etc.PaiHangBang. Its badge art is Effect_PaiHangBang_25 (build_byakugan_rank_title.py).
Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'byakugan-ranking-v1'
MENU_ID = '23'
VALUE_TYPE = 'BYAKUGAN'


def ranking_entry():
    description = '开启白眼的玩家都会上榜，不计先后，并获得“六道后裔”称号。'
    return obj(
        name='六道后裔榜', desc=description, title='六道后裔', valueName='白眼阶段',
        valueType=VALUE_TYPE, showType=0, tongDesc=description,
        req=obj(type=VALUE_TYPE, value=1), iconLink='Effect_PaiHangBang_25',
    )


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    etc = fields(node)['Etc']
    ranking = unpack(fields(etc)['PaiHangBang'])
    if MENU_ID in fields(ranking):
        raise ValueError(f'PaiHangBang {MENU_ID} is already occupied')
    put(ranking, MENU_ID, ranking_entry())
    put(etc, 'PaiHangBang', story.pack(ranking))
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
