"""Build the purple complete 须佐能乎 (face 10000090) with a gourd-hilt 十拳剑.

It starts from the blue 10000074 art: every frame is recoloured to the purple
of the 十拳剑 effect (face 10000039), and the sword gets a gourd-shaped pommel
drawn behind its hilt. The original faces stay untouched.

Run with --apply to install.
"""
from __future__ import annotations

import argparse
import functools
import hashlib
import io
import json
import math
import struct
import zlib

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

import build_fire_temple_gameplay as story
from gen_gear_icons import JPEG3, LOSSLESS2, decode_bitmap, encode_bitmap, write_tags
from patch_tsuchikage_model import character_art, fields, put, read_swf, unpack

LIVE = story.LIVE
MARKER = 'purple-complete-susanoo-gourd-sword-face-10000090-v1'
SOURCE_FACE, REFERENCE_FACE, NEW_FACE = 10000074, 10000039, 10000090
REFERENCE_FRAME = 'stand_0_body'
SYMBOL_CLASS_TAG = 76
BITMAP_TAGS = (6, 20, 21, JPEG3, LOSSLESS2)
JPEG_QUALITY = 92

# Hilt detection: the sword's guard is the densest patch of near-white pixels,
# and the blade is the near-white line running out of it.
WHITE_VALUE, WHITE_SATURATION, WHITE_ALPHA = 235, 80, 200
HILT_BLUR_RADIUS = 22
MIN_WHITE_PIXELS, MAX_WHITE_PIXELS = 200, 14_000  # above this the frame is a slash effect
BLADE_NEAR, BLADE_FAR, BLADE_HALF_WIDTH = 45, 520, 22
MIN_BLADE_PIXELS = 80


def char_swf(face: int) -> bytes:
    return (LIVE / f'swf/Char/Char_{face}.swf').read_bytes()


# --- recolouring -----------------------------------------------------------

def mean_hue_degrees(image: Image.Image) -> float:
    pixels = np.asarray(image.convert('RGBA')).astype(float)
    hsv = np.asarray(Image.fromarray(pixels[..., :3].astype('uint8')).convert('HSV')).astype(float)
    weight = (hsv[..., 1] / 255) * (hsv[..., 2] / 255) * (pixels[..., 3] / 255)
    angle = hsv[..., 0] / 255 * 2 * np.pi
    return float(np.degrees(np.arctan2((np.sin(angle) * weight).sum(), (np.cos(angle) * weight).sum())) % 360)


def hue_shift_degrees() -> float:
    def reference(face: int) -> float:
        return mean_hue_degrees(character_art(char_swf(face))[f'Char_{face}_{REFERENCE_FRAME}'])
    return reference(REFERENCE_FACE) - reference(SOURCE_FACE)


def shift_hue(image: Image.Image, degrees: float) -> Image.Image:
    image = image.convert('RGBA')
    hsv = np.asarray(image.convert('RGB').convert('HSV')).astype(int)
    hsv[..., 0] = (hsv[..., 0] + round(degrees / 360 * 256)) % 256
    shifted = Image.fromarray(hsv.astype('uint8'), 'HSV').convert('RGB')
    shifted.putalpha(image.getchannel('A'))
    return shifted


# --- gourd hilt ------------------------------------------------------------

def white_mask(image: Image.Image) -> np.ndarray:
    pixels = np.asarray(image.convert('RGBA')).astype(float)
    hsv = np.asarray(Image.fromarray(pixels[..., :3].astype('uint8')).convert('HSV')).astype(float)
    return (hsv[..., 2] > WHITE_VALUE) & (hsv[..., 1] < WHITE_SATURATION) & (pixels[..., 3] > WHITE_ALPHA)


def blade_direction(offsets_x: np.ndarray, offsets_y: np.ndarray) -> np.ndarray | None:
    """Unit vector from the hilt along the blade, refined with pixels near the line."""
    keep = np.ones(len(offsets_x), bool)
    axis = np.zeros(2)
    for _ in range(3):
        _, vectors = np.linalg.eigh(np.cov(np.vstack([offsets_x[keep], offsets_y[keep]])))
        axis = vectors[:, 1]
        keep = np.abs(-offsets_x * axis[1] + offsets_y * axis[0]) < BLADE_HALF_WIDTH
        if keep.sum() < MIN_BLADE_PIXELS:
            return None
    along = offsets_x[keep] * axis[0] + offsets_y[keep] * axis[1]
    return -axis if np.percentile(along, 98) < -np.percentile(along, 2) else axis


def find_hilt(image: Image.Image) -> tuple[float, float, np.ndarray] | None:
    mask = white_mask(image)
    if not MIN_WHITE_PIXELS < mask.sum() < MAX_WHITE_PIXELS:
        return None
    density = np.asarray(Image.fromarray((mask * 255).astype('uint8')).filter(ImageFilter.BoxBlur(HILT_BLUR_RADIUS)))
    hilt_y, hilt_x = np.unravel_index(np.argmax(density), density.shape)
    ys, xs = np.nonzero(mask)
    distance = np.hypot(xs - hilt_x, ys - hilt_y)
    blade = (distance > BLADE_NEAR) & (distance < BLADE_FAR)
    if blade.sum() < MIN_BLADE_PIXELS:
        return None
    axis = blade_direction((xs[blade] - hilt_x).astype(float), (ys[blade] - hilt_y).astype(float))
    return None if axis is None else (float(hilt_x), float(hilt_y), axis)


@functools.cache
def gourd_hilt_sprite() -> Image.Image:
    """Guard, wrapped handle and a gourd pommel; the sprite's left-middle is the hilt, +x runs away from the blade."""
    scale, length, height, final_scale = 3, 330, 140, 0.58
    sprite = Image.new('RGBA', (length * scale, height * scale), (0, 0, 0, 0))
    draw = ImageDraw.Draw(sprite)
    middle = height * scale // 2
    fill, line, stroke = (150, 92, 236, 205), (236, 218, 255, 255), scale * 3

    def x(units: float) -> int:
        return int(units * scale)

    draw.rounded_rectangle((x(4), middle - x(44), x(20), middle + x(44)), radius=x(6), fill=fill, outline=line, width=stroke)
    draw.rounded_rectangle((x(18), middle - x(9), x(112), middle + x(9)), radius=x(8), fill=fill, outline=line, width=stroke)
    for band in (36, 56, 76, 96):
        draw.line((x(band), middle - x(9), x(band + 8), middle + x(9)), fill=line, width=scale * 2)
    draw.ellipse((x(112), middle - x(24), x(160), middle + x(24)), fill=fill, outline=line, width=stroke)
    draw.ellipse((x(140), middle - x(42), x(224), middle + x(42)), fill=fill, outline=line, width=stroke)
    draw.ellipse((x(112) + stroke, middle - x(24) + stroke, x(160) - stroke, middle + x(24) - stroke), fill=fill)
    draw.line((x(190), middle - x(26), x(206), middle - x(22)), fill=(255, 255, 255, 230), width=scale * 4)
    draw.rounded_rectangle((x(222), middle - x(8), x(238), middle + x(8)), radius=x(4), fill=fill, outline=line, width=stroke)
    draw.line((x(238), middle, x(262), middle - x(12)), fill=line, width=stroke)
    glow = Image.new('RGBA', sprite.size, (0, 0, 0, 0))
    glow.paste((170, 90, 255, 150), mask=sprite.filter(ImageFilter.GaussianBlur(scale * 9)).getchannel('A'))
    glow.alpha_composite(sprite)
    return glow.resize((int(length * final_scale), int(height * final_scale)), Image.Resampling.LANCZOS)


def add_gourd_hilt(image: Image.Image) -> Image.Image:
    hilt = find_hilt(image)
    if hilt is None:
        return image
    hilt_x, hilt_y, blade = hilt
    sprite = gourd_hilt_sprite()
    pad = sprite.width
    layer = Image.new('RGBA', (pad * 2, pad * 2), (0, 0, 0, 0))
    layer.alpha_composite(sprite, (pad, pad - sprite.height // 2))
    # PIL rotates counter-clockwise on a y-down canvas; the pommel points opposite the blade.
    layer = layer.rotate(math.degrees(math.atan2(blade[1], -blade[0])), resample=Image.Resampling.BICUBIC, center=(pad, pad))
    overlay = Image.new('RGBA', image.size, (0, 0, 0, 0))
    overlay.paste(layer, (round(hilt_x) - pad, round(hilt_y) - pad))
    return Image.alpha_composite(image.convert('RGBA'), overlay)


# --- SWF / GameData --------------------------------------------------------

def class_names(tags) -> dict[int, str]:
    names: dict[int, str] = {}
    for code, payload in tags:
        if code != SYMBOL_CLASS_TAG:
            continue
        offset = 2
        for _ in range(struct.unpack_from('<H', payload)[0]):
            character = struct.unpack_from('<H', payload, offset)[0]
            end = payload.index(b'\0', offset + 2)
            names[character] = payload[offset + 2:end].decode('utf-8')
            offset = end + 1
    return names


def encode_jpeg3(bitmap_id: int, image: Image.Image) -> bytes:
    buffer = io.BytesIO()
    image.convert('RGB').save(buffer, 'JPEG', quality=JPEG_QUALITY)
    jpeg = buffer.getvalue()
    return struct.pack('<HI', bitmap_id, len(jpeg)) + jpeg + zlib.compress(image.getchannel('A').tobytes(), 9)


def restyle_tag(code: int, payload: bytes, name: str, degrees: float) -> tuple[int, bytes]:
    bitmap_id, picture = decode_bitmap(code, payload)
    picture = shift_hue(picture, degrees)
    if name.endswith('_body'):
        picture = add_gourd_hilt(picture)
    if code == JPEG3:
        return code, encode_jpeg3(bitmap_id, picture)
    return LOSSLESS2, encode_bitmap(LOSSLESS2, bitmap_id, picture)


def build_swf(degrees: float) -> bytes:
    template = char_swf(SOURCE_FACE)
    header, tags = read_swf(template)
    names = class_names(tags)
    rebuilt = [restyle_tag(code, payload, names[struct.unpack_from('<H', payload)[0]], degrees)
               if code in BITMAP_TAGS else (code, payload)
               for code, payload in tags]
    body = write_tags(header, rebuilt).replace(f'Char_{SOURCE_FACE}'.encode(), f'Char_{NEW_FACE}'.encode())
    return b'CWS' + template[3:4] + struct.pack('<I', len(body) + 8) + zlib.compress(body, 9)


def rename_strings(node, old: str, new: str) -> None:
    if not hasattr(node, 'dynamic'):
        return
    node.dynamic[:] = [(key, value.replace(old, new) if isinstance(value, str) else value)
                       for key, value in node.dynamic]
    for _, value in node.dynamic:
        rename_strings(value, old, new)


def add_face_record(root) -> None:
    faces = root['M_Char']
    if str(NEW_FACE) in fields(faces):
        raise ValueError('New face id is already occupied')
    record = story.clone(unpack(fields(faces)[str(SOURCE_FACE)]))
    rename_strings(record, f'Char_{SOURCE_FACE}', f'Char_{NEW_FACE}')
    put(faces, str(NEW_FACE), story.pack(record))


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    add_face_record(fields(node))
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
    swf = build_swf(hue_shift_degrees())
    print('sha256', manifest['runtimeGameDataSha256'], 'swf bytes', len(swf))
    if not apply:
        print('validated; use --apply to write')
        return
    (LIVE / f'swf/Char/Char_{NEW_FACE}.swf').write_bytes(swf)
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
