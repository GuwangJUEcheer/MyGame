"""Recolour the 120-tier equipment icons into 130 / 140 tier icons (new SWF per item).

Run with a Python that has Pillow:  py -3 gen_gear_icons.py [--preview out.png]

Every ZhuangBei_<id>_info.swf holds one 34x34 bitmap (DefineBitsJPEG3 or DefineBitsLossless2) and
a class named ZhuangBei_<id>_info_icon.  A new item id of the same length lets us rename that class
by a plain byte replacement, so the client loads the new icon by the new id.
"""
import colorsys
import io
import struct
import sys
import zlib
from pathlib import Path

from PIL import Image, ImageFilter

SWF_DIR = Path(__file__).resolve().parents[2] / "www/act_web_nya_208_isolated/swf/ZhuangBei"

SOURCE_IDS = (
    1010071, 1010072, 1010073, 1010074, 1030071, 1030072, 1030073, 1030074,
    1040071, 1040072, 1040073, 1040074, 1050071, 1050072, 1050073, 1050074,
    1060071, 1060072, 1060073, 1060074, 1020070, 1070070, 1080070, 1090070,
    1100070, 1110070, 1120070,
)
# tier step (+10 per tier on the id) -> style.  The original colours and shading are kept; the hue
# is pulled toward the tier colour, highlights are tinted, the lit edge gets a rim light and a small
# sparkle badge marks the tier.
TIERS = {
    1: dict(palette=((0, 52, 70), (24, 196, 184), (232, 255, 248)), mix=0.58, rim=(205, 255, 245), badge=((225, 255, 250), (110, 222, 208))),   # 130 (仙): jade
    2: dict(palette=((74, 34, 0), (246, 168, 16), (255, 246, 206)), mix=0.58, rim=(255, 232, 150), badge=((255, 252, 230), (255, 196, 64))),    # 140 (神): gold
}
# The two tiers above 神 are recoloured from the same 120 originals (single gauntlet, single boot, a different shape per class):
# 超影 (+30 on the id) deep crimson, 准六道 (+40) white and pale gold, 六道 (+50) white, egg-yolk yellow and gold edges. Dark outlines and the original shading stay, so they read like the originals.
TOP_TIERS = {
    3: dict(palette=((60, 8, 22), (200, 36, 52), (255, 214, 190)), mix=0.88, rim=(255, 196, 170), badge=((255, 236, 220), (255, 120, 96))),
    4: dict(palette=((96, 92, 110), (238, 236, 226), (255, 252, 232)), mix=0.88, rim=(255, 246, 200), badge=((255, 255, 240), (255, 220, 120))),
    5: dict(palette=((176, 140, 64), (252, 228, 142), (255, 252, 238)), mix=0.88, rim=(255, 226, 120), badge=((255, 252, 236), (244, 200, 80))),
}
JPEG3, LOSSLESS2 = 35, 36


def read_tags(body: bytes):
    nbits = body[0] >> 3
    index = (5 + nbits * 4 + 7) // 8 + 4
    header = body[:index]
    tags = []
    while index < len(body):
        head = struct.unpack_from("<H", body, index)[0]
        index += 2
        code, length = head >> 6, head & 0x3F
        if length == 0x3F:
            length = struct.unpack_from("<I", body, index)[0]
            index += 4
        tags.append((code, body[index:index + length]))
        index += length
    return header, tags


def write_tags(header: bytes, tags) -> bytes:
    out = bytearray(header)
    for code, data in tags:
        if len(data) < 0x3F:
            out += struct.pack("<H", (code << 6) | len(data))
        else:
            out += struct.pack("<HI", (code << 6) | 0x3F, len(data))
        out += data
    return bytes(out)


def decode_bitmap(code: int, data: bytes):
    """Return (character id, RGBA image) for a JPEG3 or Lossless2 tag."""
    if code == JPEG3:
        character, jpeg_length = struct.unpack_from("<HI", data, 0)
        colour = Image.open(io.BytesIO(data[6:6 + jpeg_length])).convert("RGBA")
        alpha = zlib.decompress(data[6 + jpeg_length:])
        colour.putalpha(Image.frombytes("L", colour.size, alpha[: colour.size[0] * colour.size[1]]))
        return character, colour
    character, fmt, width, height = struct.unpack_from("<HBHH", data, 0)
    assert fmt == 5, fmt
    argb = zlib.decompress(data[7:])
    pixels = bytearray()
    for offset in range(0, width * height * 4, 4):
        a, r, g, b = argb[offset:offset + 4]
        if a:  # Flash stores premultiplied colour
            r, g, b = (min(255, c * 255 // a) for c in (r, g, b))
        pixels += bytes((r, g, b, a))
    return character, Image.frombytes("RGBA", (width, height), bytes(pixels))


def encode_bitmap(code: int, character: int, image: Image.Image) -> bytes:
    width, height = image.size
    if code == JPEG3:
        buffer = io.BytesIO()
        image.convert("RGB").save(buffer, "JPEG", quality=100, subsampling=0)
        jpeg = buffer.getvalue()
        return struct.pack("<HI", character, len(jpeg)) + jpeg + zlib.compress(image.getchannel("A").tobytes(), 9)
    argb = bytearray()
    for r, g, b, a in image.get_flattened_data() if hasattr(image, 'get_flattened_data') else image.getdata():
        argb += bytes((a, r * a // 255, g * a // 255, b * a // 255))
    return struct.pack("<HBHH", character, 5, width, height) + zlib.compress(bytes(argb), 9)


def gradient(palette, value: float):
    shadow, middle, highlight = palette
    low, high, t = (shadow, middle, value * 2) if value < 0.5 else (middle, highlight, value * 2 - 1)
    return tuple(low[i] + (high[i] - low[i]) * t for i in range(3))


def _tone(pixel, style):
    r, g, b, a = pixel
    luminance = (0.299 * r + 0.587 * g + 0.114 * b) / 255
    if luminance < 0.16:  # keep the dark outline crisp
        return (r, g, b, a)
    shaped = min(1.0, max(0.0, (luminance - 0.5) * 1.18 + 0.5))  # a little extra contrast
    tone = gradient(style["palette"], shaped)
    mix = style["mix"]
    r, g, b = (c * (1 - mix) + t * mix for c, t in zip((r, g, b), tone))
    h, sat, val = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
    r, g, b = (c * 255 for c in colorsys.hsv_to_rgb(h, min(1.0, sat * 1.22 + 0.03), val))
    return (round(min(255, r)), round(min(255, g)), round(min(255, b)), a)


def _rim_light(out: Image.Image, base: Image.Image, colour) -> None:
    """Lighten opaque pixels whose upper-left neighbour is empty: a thin lit edge."""
    width, height = base.size
    src, dst = base.load(), out.load()
    for y in range(height):
        for x in range(width):
            if src[x, y][3] < 128:
                continue
            above = src[x, y - 1][3] if y else 0
            left = src[x - 1, y][3] if x else 0
            if above < 128 or left < 128:
                r, g, b, a = dst[x, y]
                dst[x, y] = tuple(round(c + (t - c) * 0.55) for c, t in zip((r, g, b), colour)) + (a,)


def _sparkle(out: Image.Image, centre, colours) -> None:
    """A four-point star: bright core, tinted arms, one-pixel dark shadow so it reads on any icon."""
    bright, tint = colours
    cx, cy = centre
    width, height = out.size
    put = out.load()
    arms = {(0, 0): bright + (255,)}
    for step, colour in ((1, bright), (2, tint), (3, tint)):
        for dx, dy in ((step, 0), (-step, 0), (0, step), (0, -step)):
            arms[(dx, dy)] = colour + (255 if step < 3 else 190,)
    arms[(1, 1)] = tint + (230,)
    arms[(-1, -1)] = tint + (230,)
    arms[(1, -1)] = tint + (230,)
    arms[(-1, 1)] = tint + (230,)
    for (dx, dy), colour in arms.items():  # shadow first
        x, y = cx + dx + 1, cy + dy + 1
        if 0 <= x < width and 0 <= y < height and (dx, dy) not in arms or (dx + 1, dy + 1) not in arms:
            if 0 <= x < width and 0 <= y < height and put[x, y][3] > 0:
                r, g, b, a = put[x, y]
                put[x, y] = (r // 2, g // 2, b // 2, a)
    for (dx, dy), colour in arms.items():
        x, y = cx + dx, cy + dy
        if 0 <= x < width and 0 <= y < height:
            put[x, y] = colour


def recolour(image: Image.Image, style) -> Image.Image:
    out = image.copy()
    source, target = image.load(), out.load()
    for y in range(image.height):
        for x in range(image.width):
            target[x, y] = _tone(source[x, y], style)
    _rim_light(out, image, style["rim"])
    _sparkle(out, (image.width - 6, 5), style["badge"])
    return out


def original_icon(source_id: int) -> Image.Image:
    raw = (SWF_DIR / f"ZhuangBei_{source_id:08d}_info.swf").read_bytes()
    _, tags = read_tags(zlib.decompress(raw[8:]))
    code, data = next((code, data) for code, data in tags if code in (JPEG3, LOSSLESS2))
    return decode_bitmap(code, data)[1]


def build_icon(source_id: int, tier_step: int, styles=TIERS):
    style = styles[tier_step]
    new_id = source_id + 10 * tier_step
    source_name, target_name = f"{source_id:08d}", f"{new_id:08d}"
    raw = (SWF_DIR / f"ZhuangBei_{source_name}_info.swf").read_bytes()
    assert raw[:3] == b"CWS"
    header, tags = read_tags(zlib.decompress(raw[8:]))
    rebuilt, preview = [], None
    for code, data in tags:
        if code in (JPEG3, LOSSLESS2):
            character, image = decode_bitmap(code, data)
            preview = recolour(image, style)
            data = encode_bitmap(code, character, preview)
        elif code in (76, 82):  # SymbolClass / ABC carry the class name
            data = data.replace(source_name.encode(), target_name.encode())
        rebuilt.append((code, data))
    assert preview is not None, source_id
    body = write_tags(header, rebuilt)
    swf = b"CWS" + raw[3:4] + struct.pack("<I", len(body) + 8) + zlib.compress(body, 9)
    (SWF_DIR / f"ZhuangBei_{target_name}_info.swf").write_bytes(swf)
    return new_id, preview


def main() -> None:
    results = {}
    for source_id in SOURCE_IDS:
        for tier_step in TIERS:
            results[(source_id, tier_step)] = build_icon(source_id, tier_step)[1]
    print("wrote", len(results), "icons")
    if "--preview" in sys.argv:
        path = Path(sys.argv[sys.argv.index("--preview") + 1])
        scale = 4
        cell = 34 * scale + 6
        sheet = Image.new("RGBA", (9 * cell, 3 * cell * 3 + 6), (60, 60, 70, 255))
        for number, source_id in enumerate(SOURCE_IDS):
            column, block = number % 9, number // 9
            images = [original_icon(source_id), results[(source_id, 1)], results[(source_id, 2)]]
            for row, image in enumerate(images):
                big = image.resize((34 * scale, 34 * scale), Image.NEAREST)
                sheet.alpha_composite(big, (column * cell + 3, (block * 3 + row) * cell + 3))
        sheet.save(path)
        print("preview", path)


if __name__ == "__main__":
    main()
