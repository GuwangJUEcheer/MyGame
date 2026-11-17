"""Make the 须佐能乎 2.5x larger.

Every frame of a face is a bitmap plus an origin (the point of the bitmap that sits on the
character), so a bigger 须佐 is a bigger bitmap and a proportionally moved origin.

  face 10000090 (完全体须佐能乎)  enlarged in place, it is only used by the stage 须佐
  face 10000039 (紫色十拳剑)      copied to the new face 10000091 for 须佐一/二阶段, because
                                  the original is shared with the equippable 十拳剑

Run with --apply to install (a backup of GameData and Char_10000090.swf must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import io
import json
import struct
import zlib

from PIL import Image

import build_fire_temple_gameplay as story
from build_purple_susanoo import rename_strings
from gen_gear_icons import JPEG3, decode_bitmap, write_tags
from patch_tsuchikage_model import fields, put, read_swf, unpack

LIVE = story.LIVE
MARKER = 'big-susanoo-2.5x-v1'
SCALE = 2.5
JPEG_QUALITY = 80
IN_PLACE_FACE = 10000090
COPIED_FACE, COPY_FACE = 10000039, 10000091


def char_swf_path(face: int):
    return LIVE / f'swf/Char/Char_{face}.swf'


def encode_jpeg3(bitmap_id: int, image: Image.Image) -> bytes:
    buffer = io.BytesIO()
    image.convert('RGB').save(buffer, 'JPEG', quality=JPEG_QUALITY)
    jpeg = buffer.getvalue()
    return struct.pack('<HI', bitmap_id, len(jpeg)) + jpeg + zlib.compress(image.getchannel('A').tobytes(), 9)


def enlarge(payload: bytes) -> bytes:
    bitmap_id, picture = decode_bitmap(JPEG3, payload)
    size = (round(picture.width * SCALE), round(picture.height * SCALE))
    return encode_jpeg3(bitmap_id, picture.resize(size, Image.Resampling.LANCZOS))


def enlarged_swf(source: bytes, rename: tuple[bytes, bytes] | None = None) -> bytes:
    header, tags = read_swf(source)
    bitmap_tags = {code for code, _ in tags} - {0, 1, 9, 69, 76, 77, 82, 86}
    if bitmap_tags != {JPEG3}:
        raise ValueError(f'unexpected tags in a Char swf: {sorted(bitmap_tags)}')
    rebuilt = [(code, enlarge(payload) if code == JPEG3 else payload) for code, payload in tags]
    body = write_tags(header, rebuilt)
    if rename:
        body = body.replace(*rename)
    return b'CWS' + source[3:4] + struct.pack('<I', len(body) + 8) + zlib.compress(body, 9)


def scale_origins(node) -> None:
    """Multiply every frame origin (x, y) of a face record by SCALE."""
    if not hasattr(node, 'dynamic'):
        return
    for key, value in node.dynamic:
        if key == 'origin' and hasattr(value, 'dynamic'):
            for index, (axis, number) in enumerate(value.dynamic):
                if axis in ('x', 'y'):
                    value.dynamic[index] = (axis, round(number * SCALE))
        else:
            scale_origins(value)


def enlarge_face_record(root, face: int, copy_to: int | None = None) -> None:
    faces = root['M_Char']
    record = story.clone(unpack(fields(faces)[str(face)]))
    if copy_to is not None:
        if str(copy_to) in fields(faces):
            raise ValueError(f'Face {copy_to} is already occupied')
        rename_strings(record, f'Char_{face}', f'Char_{copy_to}')
    scale_origins(record)
    put(faces, str(copy_to or face), story.pack(record))


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    enlarge_face_record(root, IN_PLACE_FACE)
    enlarge_face_record(root, COPIED_FACE, copy_to=COPY_FACE)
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
    in_place = enlarged_swf(char_swf_path(IN_PLACE_FACE).read_bytes())
    copy = enlarged_swf(
        char_swf_path(COPIED_FACE).read_bytes(),
        rename=(f'Char_{COPIED_FACE}'.encode(), f'Char_{COPY_FACE}'.encode()),
    )
    char_swf_path(IN_PLACE_FACE).write_bytes(in_place)
    char_swf_path(COPY_FACE).write_bytes(copy)
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied', len(in_place), len(copy))


if __name__ == '__main__':
    main()
