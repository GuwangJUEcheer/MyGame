"""角都 at Kage strength, with his four hearts as four clones as strong as he is.

  body    【BOSS】角都 (2100025): level 120 and the numbers of a Kage (the 水影's HP, attack, defence and the
          rest), plus everything a player gets from a fully trained 结印 (stage 12: HP, chakra, attack,
          defence); he knows the class jutsu of all four elements (火遁 水遁 风遁 雷遁)
  hearts  【角都分身】火之心 / 水之心 / 风之心 / 雷之心 (2100053-2100056): the same numbers as the body, each
          casting only its own element's jutsu, and each painted in its own colour

The server brings the hearts out when his first hit lands (fake_flash_server: BOSS_SUMMONS).
Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct
import zlib

from PIL import Image

import add_boss_second_phases as second_phases
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'kakuzu-kage-strength-and-four-hearts-v1'

KAKUZU, KAGE_REFERENCE = 2100025, 2100023            # the 水影 is the level-120 Kage the numbers are taken from
KAKUZU_LEVEL = 120
STRENGTH_FIELDS = ('maxHP', 'atk', 'def', 'eva', 'bsk', 'speed')     # copied from the Kage
JIEYIN_SYSTEM, JIEYIN_MAX_STAGE = 'JieYin', 12
JIEYIN_FIELD = {'maxhp': 'maxHP', 'maxmp': 'maxMP', 'atk': 'atk', 'def': 'def'}   # the stage's attribute -> the Mob field

# element -> (the class jutsu of that element, heart template, name, tint colour)
ELEMENTS = {
    'fire': ((1001001, 1001002, 1001003), 2100053, '【角都分身】火之心', (255, 90, 40)),
    'water': ((2001001, 2001002, 2001003), 2100054, '【角都分身】水之心', (60, 140, 255)),
    'wind': ((4001001, 4001002, 4001003), 2100055, '【角都分身】风之心', (70, 220, 150)),
    'thunder': ((3001001, 3001002, 3001003), 2100056, '【角都分身】雷之心', (255, 225, 50)),
}
PLAIN_HIT, PLAIN_HIT_RATE, JUTSU_RATE = 8000, 40, 12
TINT_STRENGTH = 0.38
WORLD_BOSS_DESC_ADDITION = '他的四颗心脏化作火、水、风、雷四个分身，与本体同样强大，各自施展自己的遁术。'


def jieyin_maximum(root) -> dict[str, int]:
    """What a player with the 结印 trained to its last stage gets (read from the game's own table)."""
    config = unpack(fields(root['Etc'])[JIEYIN_SYSTEM])
    stages = fields(config).get('stages', config)
    stage = fields(fields(stages)[f'stage{JIEYIN_MAX_STAGE}'])
    attributes = fields(stage['attrs'])
    return {fields(attribute)['type']: fields(attribute)['value'] for attribute in attributes.values()}


def set_kage_strength(root, record) -> None:
    mobs = root['Mob']
    kage = fields(fields(unpack(fields(mobs)[str(KAGE_REFERENCE)]))['info'])
    info = fields(record)['info']
    put(info, 'level', KAKUZU_LEVEL)
    for key in STRENGTH_FIELDS:
        put(info, key, kage[key])
    for attribute, value in jieyin_maximum(root).items():
        field = JIEYIN_FIELD[attribute]
        put(info, field, fields(info).get(field, 0) + value)


def jutsu_rows(skill_ids: tuple[int, ...]) -> dict:
    rows = {'0': obj(stance='attack1', skill=PLAIN_HIT, skillRate=PLAIN_HIT_RATE, level=1, attackAfter=600)}
    for index, skill_id in enumerate(skill_ids, start=1):
        rows[str(index)] = obj(stance='attack2', skill=skill_id, skillRate=JUTSU_RATE, level=KAKUZU_LEVEL, attackAfter=700)
    return rows


def set_jutsu(record, skill_ids: tuple[int, ...]) -> None:
    put(fields(record)['info'], 'skill', obj(**jutsu_rows(skill_ids)))


# --- the hearts' colours ----------------------------------------------------------------

def tinted(image: Image.Image, colour: tuple[int, int, int]) -> Image.Image:
    base = image.convert('RGBA')
    colour_layer = Image.new('RGBA', base.size, colour + (255,))
    mixed = Image.blend(base, colour_layer, TINT_STRENGTH)
    mixed.putalpha(base.getchannel('A'))
    return mixed


def tinted_swf(source: str, target: str, colour: tuple[int, int, int]) -> bytes:
    """The monster's art with every bitmap tinted, under a new name."""
    raw = (LIVE / f'swf/Mob/{source}.swf').read_bytes()
    header, tags = art.swf_parts(raw)
    rebuilt = []
    for code, payload in tags:
        if code in art.BITMAP_TAGS:
            character, image = art.bitmap(code, payload)
            code, payload = 36, art.encode_bitmap(36, character, tinted(image, colour))
        rebuilt.append((code, payload))
    body = art.write_tags(header, rebuilt).replace(source.encode(), target.encode())
    return b'CWS' + raw[3:4] + struct.pack('<I', len(body) + 8) + zlib.compress(body, 9)


def rename_art(record, source: str, target: str) -> None:
    """Point every frame, and the portrait, at the target's swfs."""
    for action, frames in fields(record).items():
        if action == 'info':
            continue
        for frame in fields(frames).values():
            value = fields(fields(frame)['value'])
            put(fields(frame)['value'], 'swfName', value['swfName'].replace(source, target))
            put(fields(frame)['value'], 'className', value['className'].replace(source, target))
    portrait = fields(fields(fields(record)['info'])['portrait'])['value']
    for key in ('swfName', 'className'):
        put(portrait, key, fields(portrait)[key].replace(source, target))


def new_heart(body, element: str):
    skill_ids, template_id, name, colour = ELEMENTS[element]
    record = story.clone(body)
    set_jutsu(record, skill_ids)
    source, target = f'Mob_{KAKUZU}', f'Mob_{template_id}'
    rename_art(record, source, target)
    put(fields(record)['info'], 'boss', 0)
    put(fields(record)['info'], 'exp', 0)
    portrait = (LIVE / f'swf/Mob/{source}_info_portrait.swf').read_bytes()
    swfs = {f'swf/Mob/{target}.swf': tinted_swf(source, target, colour),
            f'swf/Mob/{target}_info_portrait.swf': second_phases.rename_swf(portrait, source, target)}
    return record, swfs


# --- the world-boss listing ---------------------------------------------------------------

def update_listing(root) -> None:
    etc = root['Etc']
    listing = unpack(fields(etc)['BossWang'])
    entries = fields(fields(listing)['boss'])
    entry = next(entry for entry in entries.values() if fields(entry)['mobid'] == KAKUZU)
    put(entry, 'mobDesc', fields(entry)['mobDesc'] + WORLD_BOSS_DESC_ADDITION)
    put(etc, 'BossWang', story.pack(listing))


# --- assembling ---------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already reworked')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    mobs = root['Mob']
    if any(str(spec[1]) in fields(mobs) for spec in ELEMENTS.values()):
        raise ValueError('Heart template ids are already occupied')
    body = unpack(fields(mobs)[str(KAKUZU)])
    set_kage_strength(root, body)
    set_jutsu(body, tuple(skill for spec in ELEMENTS.values() for skill in spec[0]))
    put(mobs, str(KAKUZU), story.pack(body))
    swfs = {}
    for element, (_, template_id, _, _) in ELEMENTS.items():
        heart, made = new_heart(body, element)
        put(mobs, str(template_id), story.pack(heart))
        swfs.update(made)
    story.add_names(root, 'Mob', {spec[1]: dict(name=spec[2]) for spec in ELEMENTS.values()})
    update_listing(root)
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
    print('sha256', manifest['runtimeGameDataSha256'], {name: len(body) for name, body in swfs.items()})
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
