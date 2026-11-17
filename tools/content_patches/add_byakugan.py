"""白眼 (Byakugan): its own cultivation system, modelled on 写轮眼 (Etc.XieLunYan).

One stage, laid out like a 写轮眼 stage: opening it costs 1000 柔拳灵符, its progress bar
takes 10000 叛忍精魄, and its attributes grow with the filled share of that bar. The rules
for a full 白眼 (the 柔拳 bonuses x5, 八卦空掌 damage x2) live in the server.

Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put

LIVE = story.LIVE
MARKER = 'byakugan-own-cultivation-system-v1'

CONFIG = 'Byakugan'
STAGE = 'stage1'
NAME = '白眼'
ROUQUAN_TALISMAN = 16000057   # 柔拳灵符
ROUQUAN_TALISMANS_NEEDED = 1000
REBEL_NINJA_SPIRIT = 15022001  # 叛忍精魄
SPIRITS_NEEDED = 10000
ATTRIBUTES = (  # type, value at a full progress bar
    ('maxhp', 100_000), ('atk', 15_000), ('def', 15_000),
    ('damage_reduce', 10), ('damage_reflect', 10),
    ('avd', 5_000), ('bsk', 2_000), ('atkspeed', 300),
)


def byakugan_config():
    stage = obj(
        name=NAME,
        attrs=obj(**{str(index): obj(type=name, value=value) for index, (name, value) in enumerate(ATTRIBUTES)}),
        stageUp=obj(needItemId=ROUQUAN_TALISMAN, needItemCnt=ROUQUAN_TALISMANS_NEEDED),
        levelUp=obj(itemId=REBEL_NINJA_SPIRIT, maxItemCnt=SPIRITS_NEEDED, gain='1'),
    )
    return obj(**{STAGE: stage})


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    etc = fields(node)['Etc']
    if CONFIG in fields(etc):
        raise ValueError('Etc.Byakugan is already occupied')
    put(etc, CONFIG, story.pack(byakugan_config()))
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
