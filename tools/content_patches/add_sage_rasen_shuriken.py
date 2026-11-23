"""手里剑 stage 8, 仙法螺旋手里剑: one stage past 螺旋手里剑 that only a player who has 仙人模式 active can break through to.

  data      Etc.AnQi.stage8: a stronger copy of stage 7 (range 540, five targets, higher damage and trigger rates), four levels
            whose mastery fills at 100,000, and a breakthrough that costs 9,999 手里剑木桩 (always succeeds once paid)
  skin      UIBmp.ShouLiJian.stage8 and swf/UIBmp/UIBmp_ShouLiJian_stage8.swf: the 螺旋手里剑 picture under the stage-8 names
The client's page count (7 -> 8) is patched by patch_shuriken_stage8_client.py; the 仙人模式 requirement is in the server.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import copy
import hashlib
import json
import struct
import zlib

import build_fire_temple_gameplay as story
from gen_gear_icons import write_tags
from patch_tsuchikage_model import fields, put, read_swf, unpack

LIVE = story.LIVE
MARKER = 'sage-rasen-shuriken-stage-8-v1'
NAME = '仙法螺旋手里剑'
STAKE_ITEM_ID, STAKE_COUNT = 16_000_032, 9_999        # 手里剑木桩
MASTERY_MAX = 100_000
LEVEL_RATES = {'1': (60, 50), '2': (65, 52), '3': (70, 54), '4': (75, 56)}    # level -> (atk_rate, triggle_rate)
RANGE, TARGETS = 540, 5
SKIN_LEVELS = (('25', '29'), ('26', '30'), ('27', '31'), ('28', '32'))    # stage 7's level key -> stage 8's


def stage_eight(stage_seven):
    stage = copy.deepcopy(stage_seven)
    put(stage, 'name', NAME)
    attack = fields(stage)['attack']
    put(attack, 'range', RANGE)
    put(attack, 'target', TARGETS)
    stage_up = fields(stage)['stageUp']
    for key, value in dict(prob=100, needItemId=STAKE_ITEM_ID, needItemCnt=STAKE_COUNT, needMoney=0, needZq=0,
                           zhufu_min=0, zhufu_max=10, zhufu_show=10).items():
        put(stage_up, key, value)
    stage_up_fields = fields(stage_up)
    if 'fakeItemId' in stage_up_fields:                 # no substitute stake: only the real ones count
        stage_up.dynamic[:] = [(k, v) for k, v in stage_up.dynamic if k != 'fakeItemId']
    for level, level_data in fields(fields(stage)['levels']).items():
        atk_rate, trigger_rate = LEVEL_RATES[level]
        put(level_data, 'atk_rate', atk_rate)
        put(level_data, 'triggle_rate', trigger_rate)
        put(level_data, 'master_max', MASTERY_MAX)
    return stage


def skin_stage_eight(skin_stage_seven):
    skin = copy.deepcopy(skin_stage_seven)
    old = fields(skin_stage_seven)
    skin.dynamic[:] = []
    for old_key, new_key in SKIN_LEVELS:
        entry = copy.deepcopy(old[old_key])
        value = fields(entry)['value']
        put(value, 'className', f'UIBmp_ShouLiJian_stage8_{new_key}')
        put(value, 'swfName', 'UIBmp_ShouLiJian_stage8')
        skin.dynamic.append((new_key, entry))
    return skin


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)

    anqi = unpack(fields(root['Etc'])['AnQi'])
    if 'stage8' in fields(anqi):
        raise ValueError('stage8 is already there')
    anqi.dynamic.append(('stage8', stage_eight(fields(anqi)['stage7'])))
    put(root['Etc'], 'AnQi', story.pack(anqi))

    skins = unpack(fields(root['UIBmp'])['ShouLiJian'])
    skins.dynamic.append(('stage8', skin_stage_eight(fields(skins)['stage7'])))
    put(root['UIBmp'], 'ShouLiJian', story.pack(skins))

    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result


def skin_swf() -> bytes:
    """swf/UIBmp/UIBmp_ShouLiJian_stage7.swf with the names stage7_25..28 turned into stage8_29..32 (same lengths)."""
    template = (LIVE / 'swf/UIBmp/UIBmp_ShouLiJian_stage7.swf').read_bytes()
    header, tags = read_swf(template)
    body = write_tags(header, tags)
    for old_key, new_key in SKIN_LEVELS:
        body = body.replace(f'stage7_{old_key}'.encode(), f'stage8_{new_key}'.encode())
    body = body.replace(b'ShouLiJian_stage7', b'ShouLiJian_stage8')
    return b'CWS' + template[3:4] + struct.pack('<I', len(body) + 8) + zlib.compress(body, 9)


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
    (LIVE / 'swf/UIBmp/UIBmp_ShouLiJian_stage8.swf').write_bytes(skin_swf())
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
