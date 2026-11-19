"""Tell the player the element of every class jutsu and what it counters, in its tooltip.

火遁 / 水遁 / 雷遁 / 风遁 class skills (1001001-3, 2001001-3, 3001001-3, 4001001-3) and 土遁·黄泉沼 (3120)
get a paragraph appended to their String.Skill description. The rules live in the server
(fake_flash_server: ELEMENT_BEATS and the jutsu level rules); this only writes the text.

Run with --apply to write the live GameData (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'jutsu-element-rules-text-v1'
NAME = {'fire': '火遁', 'water': '水遁', 'thunder': '雷遁', 'wind': '风遁', 'earth': '土遁'}
BEATS = {'fire': 'wind', 'wind': 'thunder', 'thunder': 'earth', 'earth': 'water', 'water': 'fire'}
BEATEN_BY = {beaten: beater for beater, beaten in BEATS.items()}
ADVANTAGE, DISADVANTAGE = 130, 70
IGNORE_CONTROL_ABOVE, REVERSE_COUNTER_ABOVE = 25, 50
SKILL_ELEMENT = {
    **{f'{1_001_000 + n:07d}': 'fire' for n in (1, 2, 3)}, **{f'{2_001_000 + n:07d}': 'water' for n in (1, 2, 3)},
    **{f'{3_001_000 + n:07d}': 'thunder' for n in (1, 2, 3)}, **{f'{4_001_000 + n:07d}': 'wind' for n in (1, 2, 3)},
    '0003120': 'earth',
}


def element_text(element: str) -> str:
    return (f'属性：{NAME[element]}。克制{NAME[BEATS[element]]}（对其造成{ADVANTAGE}%伤害），'
            f'被{NAME[BEATEN_BY[element]]}克制（对其只造成{DISADVANTAGE}%伤害）。\r\n'
            f'技能等级大于{IGNORE_CONTROL_ABOVE}：施放时无视眩晕、封印等控制。\r\n'
            f'技能等级大于{REVERSE_COUNTER_ABOVE}：反克制，被克制时不再减伤，反而造成{ADVANTAGE}%伤害。')


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    strings = fields(node)['String']
    table = unpack(fields(strings)['Skill'])
    for skill_key, element in SKILL_ELEMENT.items():
        entry = fields(table)[skill_key]
        put(entry, 'desc', f"{fields(entry)['desc']}\r\n{element_text(element)}")
    put(strings, 'Skill', story.pack(table))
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
