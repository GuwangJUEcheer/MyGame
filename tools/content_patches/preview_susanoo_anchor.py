"""Local preview only (no GameData, no swf is written): where the 须佐能乎 sits on its caster now, and where it would sit if it stood on the caster's feet at a size that fits him.

Every Char frame is a bitmap plus an `origin`, the pixel of the bitmap that lands on the character's own position. For ordinary models that pixel is the middle of the bottom edge
(the feet: 59 x 105 with origin (29, 104)); the complete 须佐 is 447 x 694 with origin (224, 415), so its belly is on the caster's feet and 279 pixels of it hang below the ground.

python preview_susanoo_anchor.py OUT.png [--scale 0.45]
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_fire_temple_gameplay as story  # noqa: E402
from gen_gear_icons import decode_bitmap, read_tags  # noqa: E402
from patch_tsuchikage_model import fields, unpack  # noqa: E402

import struct
import zlib

LIVE = story.LIVE
SUSANOO_FACE, CASTER_FACE = '10000090', '10000018'     # the complete 须佐, and an ordinary player model as the size reference
ZOOM = 1.0                                              # preview in game pixels (the game window shows them about 2.2 times larger on the screenshot)
FONT = ImageFont.truetype('C:/Windows/Fonts/msyh.ttc', 15)


def stand_frame(face: str):
    root = story.amf.Parser((LIVE / 'dat/GameData.dat').read_bytes()).value()
    record = fields(unpack(fields(fields(root)['M_Char'])[face]))
    body = fields(fields(fields(record['stand'])['0'])['body'])
    value, origin = fields(body['value']), fields(body['origin'])
    data = (LIVE / f"swf/Char/{value['swfName']}.swf").read_bytes()
    _, tags = read_tags(zlib.decompress(data[8:]) if data[:3] == b'CWS' else data[8:])
    names = {}
    for code, payload in tags:
        if code == 76:
            count, offset = struct.unpack_from('<H', payload)[0], 2
            for _ in range(count):
                character = struct.unpack_from('<H', payload, offset)[0]
                end = payload.index(0, offset + 2)
                names[payload[offset + 2:end].decode()] = character
                offset = end + 1
    for code, payload in tags:
        if code in (35, 36):
            character, image = decode_bitmap(code, payload)
            if character == names[value['className']]:
                return image.convert('RGBA'), (origin['x'], origin['y'])
    raise LookupError(face)


def feet_of(image: Image.Image) -> tuple[int, int]:
    """The point under the figure's boots: the lowest solid row, and the middle of the solid pixels of the bottom 80 rows."""
    alpha = np.array(image)[..., 3]
    rows = np.where((alpha > 200).any(axis=1))[0]
    bottom = int(rows.max())
    block = alpha[max(0, bottom - 80):bottom + 1] > 200
    columns = np.where(block.any(axis=0))[0]
    weights = block.sum(axis=0)
    return int(round((columns * weights[columns]).sum() / weights[columns].sum())), bottom


def draw_scene(draw_on: Image.Image, ground_y: int, x: int, caster, susanoo, origin, scale: float, label: str) -> dict:
    caster_image, caster_origin = caster
    big = susanoo.resize((round(susanoo.width * scale * ZOOM), round(susanoo.height * scale * ZOOM)), Image.Resampling.LANCZOS)
    anchor = (origin[0] * scale * ZOOM, origin[1] * scale * ZOOM)
    top_left = (round(x - anchor[0]), round(ground_y - anchor[1]))
    draw_on.alpha_composite(big, top_left)
    figure = caster_image.resize((round(caster_image.width * ZOOM), round(caster_image.height * ZOOM)), Image.Resampling.LANCZOS)
    draw_on.alpha_composite(figure, (round(x - caster_origin[0] * ZOOM), round(ground_y - caster_origin[1] * ZOOM)))
    draw = ImageDraw.Draw(draw_on)
    draw.rectangle((top_left[0], top_left[1], top_left[0] + big.width, top_left[1] + big.height), outline=(255, 255, 0, 200), width=1)
    draw.line((x - 14, ground_y, x + 14, ground_y), fill=(255, 40, 40, 255), width=3)                 # the caster's feet
    draw.line((x, ground_y - 14, x, ground_y + 14), fill=(255, 40, 40, 255), width=3)
    draw.ellipse((x - 6, ground_y - 6, x + 6, ground_y + 6), outline=(255, 255, 0, 255), width=2)      # where the picture's origin lands
    return dict(label=label, top_left=top_left, size=big.size)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('out', type=Path)
    parser.add_argument('--scale', type=float, default=0.45)
    arguments = parser.parse_args()
    susanoo, (origin_x, origin_y) = stand_frame(SUSANOO_FACE)
    caster = stand_frame(CASTER_FACE)
    feet_x, feet_y = feet_of(susanoo)
    caster_height = caster[0].height
    new_height = susanoo.height * arguments.scale
    width, height, ground = 1000, 860, 500
    sheet = Image.new('RGBA', (width, height), (60, 70, 90, 255))
    panels = []
    for column, (title, origin, scale) in enumerate((('现在: origin 在腹部 (224, 415), 原始尺寸', (origin_x, origin_y), 1.0),
                                                      (f'建议: origin 落在须佐脚底 ({feet_x}, {feet_y}), 缩放 {arguments.scale:g}', (feet_x, feet_y), arguments.scale))):
        panel = Image.new('RGBA', (width // 2, height), (70, 80, 100, 255))
        ImageDraw.Draw(panel).rectangle((0, ground, width // 2, height), fill=(120, 110, 100, 255))
        ImageDraw.Draw(panel).line((0, ground, width // 2, ground), fill=(240, 240, 240, 255), width=2)
        info = draw_scene(panel, ground, width // 4, caster, susanoo, origin, scale, title)
        draw = ImageDraw.Draw(panel)
        draw.text((10, 8), title, font=FONT, fill=(255, 255, 255, 255))
        sheet.paste(panel, (column * width // 2, 0))
        panels.append((info, origin, scale))
    draw = ImageDraw.Draw(sheet)
    legend = ['红十字 = 施术者脚底 (角色坐标基准)', '黄圆 = 特效图 origin 落点', '黄框 = 特效图画布', f'参照角色 {caster[0].width}x{caster_height} px, 预览 1:1 游戏像素 (截图里约放大 2.2 倍)']
    for line, text in enumerate(legend):
        draw.text((10, 34 + 20 * line), text, font=FONT, fill=(255, 255, 160, 255))
    old_height = susanoo.height
    below = old_height - origin_y
    notes = [
        f'现在: 须佐 {susanoo.width}x{old_height}px = 角色高度的 {old_height / caster_height:.1f} 倍; 画布 {below}px 在脚底以下, {origin_y}px 在脚底以上',
        f'建议: 须佐 {susanoo.width * arguments.scale:.0f}x{new_height:.0f}px = 角色高度的 {new_height / caster_height:.1f} 倍; 脚底正好踩在施术者脚底 (偏移 0px)',
        f'origin 修改: ({origin_x}, {origin_y}) -> ({feet_x}, {feet_y})  [图内像素, 缩放前]; 画布缩放 {arguments.scale:g}',
    ]
    for line, text in enumerate(notes):
        draw.text((10, height - 70 + 22 * line), text, font=FONT, fill=(255, 255, 255, 255))
    arguments.out.parent.mkdir(parents=True, exist_ok=True)
    sheet.convert('RGB').save(arguments.out)
    print('feet of the figure in its picture:', (feet_x, feet_y), '| old below-ground part:', below, 'px | caster', caster[0].size, 'origin', caster[1])


if __name__ == '__main__':
    main()
