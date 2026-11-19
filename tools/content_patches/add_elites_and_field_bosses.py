"""Elite monsters and field bosses for the 四战 zone maps.

  elites  【精英】 versions of the eight zone monsters (1000070-1000077, boss=2): four times the HP, 1.5 times the
          attack and defence, three times the experience; every eighth monster spot of the zone maps holds one
  bosses  守财鼠 (2100095, fast, evasive, pays 20 bags of gold), 黑绝 (2100096) and 十尾幼体 (2100097), each standing on
          a platform of several zone maps and coming back after 5-10 minutes

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import dataclass

import add_edo_army as edo
import add_five_kage_battlefield as battlefield
import add_four_war_zone as zone
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack
import prepare_field_boss_art as boss_art

LIVE = story.LIVE
MARKER = 'elites-and-field-bosses-v1'
SHEETS = boss_art.ART / 'originals'
ELITE_LEVEL, ELITE_EVERY = 172, 8
PLAIN_ATTACK_WEIGHT = 5
BOSS_SOURCE = 2100023                       # the 水影's record holds the full animation set
ELITE_FIRST_ID = 1000070
BASE_MONSTERS = tuple(m[0] for m in (*zone.MONSTERS, *edo.MONSTERS))     # the eight zone monsters
ELITE_OF = {base: ELITE_FIRST_ID + position for position, base in enumerate(BASE_MONSTERS)}
BASE_NAMES = {m[0]: m[1] for m in (*zone.MONSTERS, *edo.MONSTERS)}


@dataclass(frozen=True)
class FieldBoss:
    template_id: int
    name: str
    stem: str
    height: int
    level: int
    stats: dict
    jutsu: tuple[int, ...]
    respawn_seconds: int
    maps: tuple[int, ...]
    spot_share: float = 0.25        # where on the widest platform he stands: 0 left end, 1 right end


FIELD_BOSSES = (
    FieldBoss(2100095, '【BOSS】守财鼠', 'treasure-rat', 120, 172,
              dict(maxHP=60_000_000, atk=120_000, eva=150_000, bsk=800, exp=500_000, speed=450, **{'def': 40_000}),
              zone.THUNDER, 300, (115080000, 115150000, 115200000, 115170000, 115130000)),
    FieldBoss(2100096, '【BOSS】黑绝', 'black-zetsu', 160, 175,
              dict(maxHP=250_000_000, atk=700_000, bsk=1_500, exp=800_000, **{'def': 150_000}),
              (*zone.WIND, *zone.WATER), 600, (115090000, 115140000, 115110000, 115210000)),
    FieldBoss(2100097, '【BOSS】十尾幼体', 'ten-tails-cub', 180, 180,
              dict(maxHP=400_000_000, atk=900_000, bsk=2_000, exp=1_000_000, speed=250, **{'def': 200_000}),
              (*zone.FIRE, *zone.THUNDER, *zone.WIND, *zone.WATER), 600, (115120000, 115190000, 115160000, 115180000)),
)
ALL_ZONE_MAPS = (115080000, 115090000, 115100000, *range(115110000, 115220000, 10000))


# --- the elites ---------------------------------------------------------------------------------

def add_elites(root, elite_of=ELITE_OF, base_names=BASE_NAMES) -> None:
    mobs = root['Mob']
    names = {}
    for base, elite in elite_of.items():
        if str(elite) in fields(mobs):
            raise ValueError('Elite template id already used')
        record = story.clone(unpack(fields(mobs)[str(base)]))
        info = fields(record)['info']
        put(info, 'maxHP', fields(info)['maxHP'] * 4)
        put(info, 'atk', round(fields(info)['atk'] * 1.5))
        put(info, 'def', round(fields(info)['def'] * 1.5))
        put(info, 'exp', fields(info)['exp'] * 3)
        put(info, 'level', ELITE_LEVEL)
        put(info, 'boss', 2)
        put(mobs, str(elite), story.pack(record))
        names[elite] = dict(name='【精英】' + base_names[base])
    story.add_names(root, 'Mob', names)


def seed_elites(root, map_ids=ALL_ZONE_MAPS, elite_of=ELITE_OF) -> None:
    """Every eighth ordinary monster spot of the maps becomes the elite of the same kind."""
    maps = root['Map1']
    for map_id in map_ids:
        game_map = unpack(fields(maps)[str(map_id)])
        counter = 0
        for entry in fields(fields(game_map)['life']).values():
            template = int(fields(entry)['id']) if fields(entry).get('type') == 'm' else 0
            if template not in elite_of:
                continue
            counter += 1
            if counter % ELITE_EVERY == 0:
                put(entry, 'id', str(elite_of[template]))
        put(maps, str(map_id), story.pack(game_map))


# --- the bosses -----------------------------------------------------------------------------------

def boss_records(root, bosses=FIELD_BOSSES) -> dict:
    swfs = {}
    for boss in bosses:
        if str(boss.template_id) in fields(root['Mob']):
            raise ValueError('Boss template id already used')
        kage = battlefield.Kage(boss.template_id, boss.name, boss.level, boss.stats, BOSS_SOURCE, boss.jutsu, 0)
        record = story.clone(unpack(fields(root['Mob'])[str(BOSS_SOURCE)]))
        battlefield.set_stats(record, kage)
        put(fields(record)['info'], 'firstAttack', 0)
        put(fields(record)['info'], 'skill',
            obj(**{'0': obj(stance='attack1', skill=8000, skillRate=PLAIN_ATTACK_WEIGHT, level=1, attackAfter=600)}))
        battlefield.add_jutsu(record, kage)
        version = zone.ObitoVersion(boss.template_id, boss.name, boss.stats, 0, boss.stem, 0, '', '', (), (), '')
        swfs.update(zone.sheet_art(record, version, SHEETS, boss.height))
        put(root['Mob'], str(boss.template_id), story.pack(record))
    story.add_names(root, 'Mob', {b.template_id: dict(name=b.name) for b in bosses})
    return swfs


def place_bosses(root, bosses=FIELD_BOSSES) -> None:
    maps = root['Map1']
    for boss in bosses:
        for map_id in boss.maps:
            game_map = unpack(fields(maps)[str(map_id)])
            foothold, left, right, y = zone.widest_platform(game_map)
            x = round(left + (right - left) * boss.spot_share)
            life = fields(game_map)['life']
            entry = story.clone(next(e for e in fields(life).values() if fields(e).get('type') == 'm'))
            for field, value in dict(id=str(boss.template_id), x=x, y=y, cy=y, fh=foothold, mobTime=boss.respawn_seconds,
                                     rx0=-zone.WORLD_PATROL, rx1=zone.WORLD_PATROL).items():
                put(entry, field, value)
            put(life, str(max(int(key) for key in fields(life)) + 1), entry)
            put(maps, str(map_id), story.pack(game_map))


# --- assembling -----------------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    add_elites(root)
    seed_elites(root)
    swfs = boss_records(root)
    place_bosses(root)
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
