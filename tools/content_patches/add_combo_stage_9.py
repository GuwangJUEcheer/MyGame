"""A ninth 连斩 (combo) tier for 900-1000 kills, following the rule of the eight that exist.

Each tier is 100 kills; the buff lasts 15 minutes, gives +10% more experience (stage 9: +100%) and "+50% more damage to
elites and bosses" in its text (stage 9: 550%); the character carries a ring of its own colour (white, lime, green, cyan,
blue, pink, purple, gold ... and now crimson) and the buff has a framed sword-slash icon.

  Etc.Lianzhan             interval and exp rows 9 (and 10, which the client reads at exactly 1000 kills)
  Buff.Lianzhan            the row 900: 九百连
  Skill 900                skill 9000009, whose icon is the buff's picture in the buff panel
  swf/Skill, Buff, Effect  the crimson icon, buff picture and ring (the stage-8 art with its colour turned to red)

The client side (a buff icon id computed from the stage instead of a fixed list) is patch_lianzhan_stage_client.py.
Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import colorsys
import hashlib
import json
import struct
import zlib

from PIL import Image, ImageDraw, ImageFont

import build_fire_temple_gameplay as story
from gen_gear_icons import decode_bitmap, encode_bitmap, write_tags
from patch_tsuchikage_model import fields, obj, put, read_swf, unpack

LIVE = story.LIVE
MARKER = 'combo-stage-nine-v1'
STAGE, SOURCE_STAGE = 9, 8
BITMAP_TAGS = (20, 35, 36)               # lossless, JPEG3, lossless2
INTERVAL_MS, EXP_PERCENT = 1_000, 100
DAMAGE_PERCENT = 550
CHINESE_HUNDREDS = '九'

SKILL_ICON = ('Skill/Skill_900_skill_9000008.swf', 'Skill_900_skill_9000008', 'Skill_900_skill_9000009', 150)   # swf, old, new, hue shift
BUFF_ICON = ('Buff/Buff_Lianzhan_800.swf', 'Buff_Lianzhan_800', 'Buff_Lianzhan_900', 150)
BADGE_BOX = (17, 20, 38, 38)             # where the tier's gold number sits in a buff picture
BADGE_FONT, BADGE_GOLD, BADGE_BACKGROUND = 'arialbd.ttf', (255, 214, 38), (28, 14, 22)
RING = ('Effect/Effect_LianZhanGuanHuan_8.swf', 'Effect_LianZhanGuanHuan_8', 'Effect_LianZhanGuanHuan_9', -58)


def turn_hue(image: Image.Image, degrees: int) -> Image.Image:
    """The picture with every colour's hue turned; grey, white and the alpha are left alone."""
    pixels = []
    rgba = image.convert('RGBA')
    for r, g, b, a in (rgba.get_flattened_data() if hasattr(rgba, 'get_flattened_data') else rgba.getdata()):
        hue, saturation, value = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        r, g, b = colorsys.hsv_to_rgb((hue + degrees / 360) % 1, min(1, saturation * 1.05), value)
        pixels.append((round(r * 255), round(g * 255), round(b * 255), a))
    result = Image.new('RGBA', image.size)
    result.putdata(pixels)
    return result


def with_badge(original: Image.Image, recoloured: Image.Image, digit: int) -> Image.Image:
    """The recoloured buff picture, its number badge repainted gold with the new tier's digit."""
    result = recoloured.copy()
    result.paste(Image.new('RGBA', (BADGE_BOX[2] - BADGE_BOX[0], BADGE_BOX[3] - BADGE_BOX[1]), (*BADGE_BACKGROUND, 255)), BADGE_BOX[:2])
    pen = ImageDraw.Draw(result)
    font = ImageFont.truetype(BADGE_FONT, 19)
    centre = ((BADGE_BOX[0] + BADGE_BOX[2]) / 2, (BADGE_BOX[1] + BADGE_BOX[3]) / 2)
    pen.text(centre, str(digit), font=font, fill=(*BADGE_GOLD, 255), anchor='mm', stroke_width=1, stroke_fill=(70, 30, 0, 255))
    return result


def recoloured_swf(source: bytes, old_name: str, new_name: str, degrees: int, badge_digit: int | None = None) -> bytes:
    """The same swf (frames, timeline) with its bitmaps recoloured and its class names renamed (the same length)."""
    assert len(old_name) == len(new_name)
    header, tags = read_swf(source)
    rebuilt = []
    for code, payload in tags:
        if code in BITMAP_TAGS:
            character, image = decode_bitmap(code, payload)
            turned = turn_hue(image, degrees)
            payload = encode_bitmap(code, character, with_badge(image, turned, badge_digit) if badge_digit else turned)
        rebuilt.append((code, payload.replace(old_name.encode(), new_name.encode())))
    body = write_tags(header, rebuilt)
    return source[:4] + struct.pack('<I', len(body) + 8) + zlib.compress(body, 9)


def swf_files() -> dict[str, bytes]:
    files = {}
    for (relative, old, new, degrees), badge_digit in ((SKILL_ICON, None), (BUFF_ICON, STAGE), (RING, None)):
        folder = relative.split('/')[0]
        files[f'swf/{folder}/{new}.swf'] = recoloured_swf((LIVE / 'swf' / relative).read_bytes(), old, new, degrees, badge_digit)
    return files


def buff_row(template):
    row = story.clone(template)
    put(row, 'buffName', f'{CHINESE_HUNDREDS}百连')
    put(row, 'buffDesc', f'{STAGE * 100}次连斩达成，打怪经验+{EXP_PERCENT}%，对精英怪和BOSS可造成{DAMAGE_PERCENT}%伤害，效果持续15分钟')
    put(row, 'icon', obj(origin=obj(y=0, x=0), value=obj(className=f'{BUFF_ICON[2]}_icon', swfName=BUFF_ICON[2])))
    return row


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)

    etc = unpack(fields(root['Etc'])['Lianzhan'])
    config = fields(etc)
    for stage in (STAGE, STAGE + 1):
        put(config['interval'], str(stage), INTERVAL_MS)
    put(config['exp'], str(STAGE), EXP_PERCENT)
    put(root['Etc'], 'Lianzhan', story.pack(etc))

    buffs = unpack(fields(root['Buff'])['Lianzhan'])
    put(buffs, str(STAGE * 100), buff_row(fields(buffs)[str((STAGE - 1) * 100)]))
    put(root['Buff'], 'Lianzhan', story.pack(buffs))

    skills = unpack(fields(root['Skill'])['900'])
    table = fields(skills)['skill']
    skill_id = f'{9_000_000 + STAGE:07d}'
    if skill_id in fields(table):
        raise ValueError('Skill id is already occupied')
    record = story.clone(fields(table)[f'{9_000_000 + SOURCE_STAGE:07d}'])
    put(record, 'icon', obj(value=obj(className=f'{SKILL_ICON[2]}_icon', swfName=SKILL_ICON[2]), origin=obj(x=20, y=20), z=0))
    put(table, skill_id, record)
    put(root['Skill'], '900', story.pack(skills))

    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swf_files()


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
