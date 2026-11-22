"""Make the painted tailed beasts as imposing as the 一尾.

The original 一尾 stands 329 px tall (its box 392 wide) and the 八尾 313, but the beasts painted later (二尾, 三尾 .. 七尾 and
the 九尾 of the 尾兽 arc) were drawn at 160-220 px, little taller than a player. Their frames are rebuilt from the same painted
sheets (and the 二尾's player model) at a standing height of the 一尾's size, the 九尾 bigger still:

  二尾猫又 2100147   300      三尾 2100140   320      四尾 2100141   340      五尾 2100142   340
  六尾 2100143       320      七尾 2100144   340      九尾 2100145   470      (一尾 329, 八尾 313, original 九尾 521)

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_four_war_zone as zone
import build_fire_temple_gameplay as story
import fix_char_boss_facing_and_size as char_fix
from patch_tsuchikage_model import fields, put, unpack
import prepare_tailed_arc_art as briefs

LIVE = story.LIVE
MARKER = 'tail-beasts-imposing-v1'
SHEETS = briefs.ART / 'originals'
CAT_MODEL = 10_000_030
CAT, CAT_HEIGHT = 2_100_147, 300
PAINTED = {                                   # template id -> (sprite sheet, standing height)
    2_100_140: ('three-tails', 320), 2_100_141: ('four-tails', 340), 2_100_142: ('five-tails', 340),
    2_100_143: ('six-tails', 320), 2_100_144: ('seven-tails', 340), 2_100_145: ('nine-tails', 470),
}


def enlarge(root) -> dict:
    swfs = {}
    char_fix.BOSS_HEIGHT = CAT_HEIGHT
    swfs.update(char_fix.redraw(root, CAT, CAT_MODEL))
    for template_id, (stem, height) in PAINTED.items():
        record = unpack(fields(root['Mob'])[str(template_id)])
        version = zone.ObitoVersion(template_id, '', {}, 0, stem, 0, '', '', (), (), '')
        swfs.update(zone.sheet_art(record, version, SHEETS, height))
        put(root['Mob'], str(template_id), story.pack(record))
    return swfs


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already enlarged')
    node = story.amf.Parser(raw).value()
    swfs = enlarge(fields(node))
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
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs')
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
