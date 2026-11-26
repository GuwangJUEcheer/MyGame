"""写轮眼 gets a 15th stage after 净眼, 三大瞳术掌握.

It is 净眼 again with ten times the main attributes (生命, 查克拉, 攻击, 防御; the counters stay as they are) and a bar of
100,000 精魄, counted apart from 净眼's own bar. Its 闪避 and 暴击 (100,000 each) are given by the server, because the client's
eye page has bars for nine attributes only and would fail on more.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import copy
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'eye-mastery-stage-v1'
SYSTEM = 'XieLunYan'
SOURCE_STAGE, NEW_STAGE = 'stage14', 'stage15'
NAME = '三大瞳术掌握'
TENFOLD_TYPES = frozenset({'maxhp', 'maxmp', 'atk', 'def'})
SPIRIT_BAR = 100_000


def mastery_stage(source):
    stage = copy.deepcopy(source)
    put(stage, 'name', NAME)
    for attribute in fields(fields(stage)['attrs']).values():
        if fields(attribute)['type'] in TENFOLD_TYPES:
            put(attribute, 'value', int(fields(attribute)['value']) * 10)
    put(fields(stage)['levelUp'], 'maxItemCnt', SPIRIT_BAR)
    return stage


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    etc = fields(node)['Etc']
    config = unpack(fields(etc)[SYSTEM])
    put(config, NEW_STAGE, mastery_stage(fields(config)[SOURCE_STAGE]))
    put(etc, SYSTEM, story.pack(config))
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
