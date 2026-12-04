"""Build the 六道后裔 rank-title banner (the cloud badge shown beside a character's name).

The banner reuses the purple cloud art of an existing 十大 title and replaces its lettering,
so the new badge matches the others in size, glow and style.
"""
import argparse
import io
import re
import shutil
import struct
import sys
import zlib

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

import build_fire_temple_gameplay as story
from gen_gear_icons import write_tags
from patch_tsuchikage_model import read_swf

SWF = story.LIVE / 'swf/Effect/Effect_PaiHangBang.swf'
CLOUD_SOURCE_BITMAP = 22          # the purple 忍术仙人 banner
JPEG3, SHAPE, SPRITE, SYMBOL_CLASS = 35, 2, 39, 76
SYMBOL = 'Effect_PaiHangBang_25'
BITMAP_FILL = bytes([0x43])    # fill-style type 'clipped bitmap', followed by the bitmap id
PLACE_DEPTH = bytes([0x01, 0x00])  # PlaceObject2 tail: depth 1, then the shape id
TEMPLATE_SYMBOL = 'Effect_PaiHangBang_24'   # a banner of the same size whose bitmap/shape/sprite are cloned
TEXT = '六道后裔'
TEXT_BOX = (42, 5, 97, 20)        # x0, y0, x1, y1 of the lettering area, inside the two clouds
FONT = 'C:/Windows/Fonts/msyhbd.ttc'
SUPERSAMPLE = 8
FILL_TOP, FILL_BOTTOM = (255, 236, 120), (255, 140, 30)
OUTLINE = (55, 0, 35)
GLOW = (190, 90, 255)
FEATHER = 4                       # pixels over which the cleared area fades back into the cloud glow


def cloud_banner(source_bitmap: int = CLOUD_SOURCE_BITMAP) -> Image.Image:
    _, tags = read_swf(SWF.read_bytes())
    for code, payload in tags:
        if code == JPEG3 and struct.unpack_from('<H', payload)[0] == source_bitmap:
            length = struct.unpack_from('<I', payload, 2)[0]
            return Image.open(io.BytesIO(payload[6:6 + length])).convert('RGBA')
    raise ValueError('cloud source bitmap not found')


def clear_lettering(banner: Image.Image) -> Image.Image:
    """Erase the old lettering; the erase fades out near its edges so no hard box remains."""
    pixels = np.array(banner).astype(float)
    x0, _, x1, _ = TEXT_BOX
    columns = np.arange(pixels.shape[1])
    inside = np.clip(np.minimum(columns - (x0 - FEATHER), (x1 + FEATHER) - columns) / FEATHER, 0, 1)
    pixels[..., 3] *= (1 - inside)[None, :]
    return Image.fromarray(pixels.astype(np.uint8))


def glow_behind(lettering_layer: Image.Image) -> Image.Image:
    halo = lettering_layer.getchannel('A').filter(ImageFilter.GaussianBlur(1.6))
    halo = halo.point(lambda value: int(value * 0.55))
    layer = Image.new('RGBA', lettering_layer.size, GLOW + (0,))
    layer.putalpha(halo)
    return layer


def vertical_gradient(size: tuple[int, int]) -> Image.Image:
    width, height = size
    column = np.linspace(0, 1, height)[:, None, None]
    top, bottom = np.array(FILL_TOP), np.array(FILL_BOTTOM)
    rgb = (top + (bottom - top) * column).astype(np.uint8)
    return Image.fromarray(np.repeat(rgb, width, axis=1)).convert('RGBA')


def lettering(size: tuple[int, int]) -> Image.Image:
    """Gradient-filled, dark-outlined lettering that fills `size`, drawn large then scaled down."""
    big = (size[0] * SUPERSAMPLE, size[1] * SUPERSAMPLE)
    font = ImageFont.truetype(FONT, big[1])
    mask = Image.new('L', big, 0)
    draw = ImageDraw.Draw(mask)
    left, top, right, bottom = draw.textbbox((0, 0), TEXT, font=font)
    scale = min(big[0] / (right - left), big[1] / (bottom - top))
    font = ImageFont.truetype(FONT, int(big[1] * scale * 0.9))
    left, top, right, bottom = draw.textbbox((0, 0), TEXT, font=font)
    draw.text(((big[0] - (right - left)) // 2 - left, (big[1] - (bottom - top)) // 2 - top), TEXT, font=font, fill=255)
    outline = mask.filter(ImageFilter.MaxFilter(SUPERSAMPLE + 5))
    layer = Image.new('RGBA', big, OUTLINE + (0,))
    layer.paste(Image.new('RGBA', big, OUTLINE + (255,)), mask=outline)
    layer.paste(vertical_gradient(big), mask=mask)
    return layer.resize(size, Image.Resampling.LANCZOS)


def build_banner() -> Image.Image:
    banner = clear_lettering(cloud_banner())
    x0, y0, x1, y1 = TEXT_BOX
    text = lettering((x1 - x0, y1 - y0))
    banner.alpha_composite(glow_behind(text), (x0, y0))
    banner.alpha_composite(text, (x0, y0))
    return banner


def png_bytes(image: Image.Image) -> bytes:
    buffer = io.BytesIO()
    image.save(buffer, 'PNG')
    return buffer.getvalue()


def symbols(tags) -> dict[str, int]:
    payload = next(payload for code, payload in tags if code == SYMBOL_CLASS)
    count, offset, result = struct.unpack_from('<H', payload)[0], 2, {}
    for _ in range(count):
        character = struct.unpack_from('<H', payload, offset)[0]
        end = payload.index(0, offset + 2)
        result[payload[offset + 2:end].decode()] = character
        offset = end + 1
    return result


def with_id(payload: bytes, old: int, new: int) -> bytes:
    return struct.pack('<H', new) + payload[2:] if struct.unpack_from('<H', payload)[0] == old else payload


def add_symbol(data: bytes, banner: Image.Image, symbol: str = SYMBOL) -> bytes:
    """Append the banner as a new bitmap + shape + sprite symbol of the effect swf."""
    header, tags = read_swf(data)
    known = symbols(tags)
    if symbol in known:
        raise ValueError(f'{symbol} already exists; restore the swf backup first')
    template_sprite = known[TEMPLATE_SYMBOL]
    template_shape, template_bitmap = template_sprite - 1, template_sprite - 2
    first_free = max(known.values()) + 1
    bitmap_id, shape_id, sprite_id = first_free, first_free + 1, first_free + 2

    def tag_with_id(code, character):
        return next(payload for tag_code, payload in tags if tag_code == code and struct.unpack_from('<H', payload)[0] == character)

    template_png = tag_with_id(JPEG3, template_bitmap)
    jpeg_length = struct.unpack_from('<I', template_png, 2)[0]
    bitmap = struct.pack('<HI', bitmap_id, len(png_bytes(banner))) + png_bytes(banner) + template_png[6 + jpeg_length:]
    shape = struct.pack('<H', shape_id) + tag_with_id(SHAPE, template_shape)[2:]
    shape = shape.replace(BITMAP_FILL + struct.pack('<H', template_bitmap), BITMAP_FILL + struct.pack('<H', bitmap_id))
    assert bitmap_id.to_bytes(2, 'little') in shape, 'shape does not reference the new bitmap'
    sprite = struct.pack('<H', sprite_id) + tag_with_id(SPRITE, template_sprite)[2:]
    sprite = sprite.replace(PLACE_DEPTH + struct.pack('<H', template_shape), PLACE_DEPTH + struct.pack('<H', shape_id))

    assert shape_id.to_bytes(2, 'little') in sprite, 'sprite does not reference the new shape'
    rebuilt = []
    for code, payload in tags:
        if code == SYMBOL_CLASS:
            payload = struct.pack('<H', len(known) + 1) + payload[2:] + struct.pack('<H', sprite_id) + symbol.encode() + bytes([0])
        rebuilt.append((code, payload))
    last_art = max(index for index, (code, _) in enumerate(rebuilt) if code in (JPEG3, SHAPE, SPRITE))
    rebuilt[last_art + 1:last_art + 1] = [(JPEG3, bitmap), (SHAPE, shape), (SPRITE, sprite)]
    body = write_tags(header, rebuilt)
    return b'CWS' + data[3:4] + struct.pack('<I', len(body) + 8) + zlib.compress(body, 9)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--preview', help='write the banner png here')
    parser.add_argument('--apply', action='store_true')
    arguments = parser.parse_args()
    banner = build_banner()
    if arguments.preview:
        banner.save(arguments.preview)
    swf = add_symbol(SWF.read_bytes(), banner)
    if arguments.apply:
        shutil.copyfile(SWF, SWF.with_suffix('.swf.before-rank-title.bak'))
        SWF.write_bytes(swf)
    print('written' if arguments.apply else 'validated', len(swf))


if __name__ == '__main__':
    main()
