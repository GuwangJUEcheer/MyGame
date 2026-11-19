"""Five more field bosses for the 四战 zone maps: 秽土转生 初代火影 / 二代火影 / 长门 / 大蛇丸 and the 神树根须巨像.

Each stands on a platform of two or three zone maps (beside the bosses already there) and comes back after 15-20 minutes.
Their rewards are in the server's FIELD_BOSS_REWARDS.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_elites_and_field_bosses as field_bosses
from add_elites_and_field_bosses import FieldBoss
import add_four_war_zone as zone
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields

LIVE = story.LIVE
MARKER = 'more-field-bosses-v1'
NEW_BOSSES = (
    FieldBoss(2100098, '【BOSS】秽土转生·初代火影', 'first-hokage', 150, 178,
              dict(maxHP=450_000_000, atk=1_000_000, bsk=2_000, exp=1_200_000, **{'def': 220_000}),
              (*zone.WATER, *zone.WIND), 900, (115140000, 115150000, 115180000), 0.70),
    FieldBoss(2100099, '【BOSS】秽土转生·二代火影', 'second-hokage', 140, 176,
              dict(maxHP=380_000_000, atk=850_000, bsk=2_000, exp=1_100_000, **{'def': 200_000}),
              (*zone.WATER, *zone.THUNDER), 900, (115150000, 115160000, 115170000), 0.85),
    FieldBoss(2100100, '【BOSS】秽土转生·长门', 'edo-nagato', 150, 182,
              dict(maxHP=500_000_000, atk=1_100_000, bsk=2_500, exp=1_400_000, **{'def': 240_000}),
              (*zone.FIRE, 8014, 8015), 900, (115190000, 115210000, 115100000), 0.70),
    FieldBoss(2100101, '【BOSS】秽土转生·大蛇丸', 'edo-orochimaru', 150, 176,
              dict(maxHP=350_000_000, atk=800_000, bsk=2_000, exp=1_100_000, **{'def': 180_000}),
              (*zone.WIND, *zone.THUNDER), 900, (115110000, 115130000, 115200000), 0.70),
    FieldBoss(2100102, '【BOSS】神树根须巨像', 'root-colossus', 200, 185,
              dict(maxHP=700_000_000, atk=1_300_000, bsk=3_000, exp=1_800_000, speed=200, **{'def': 300_000}),
              (*zone.THUNDER, *zone.WATER, *zone.FIRE), 1200, (115090000, 115120000, 115080000), 0.70),
)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs = field_bosses.boss_records(root, NEW_BOSSES)
    field_bosses.place_bosses(root, NEW_BOSSES)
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
