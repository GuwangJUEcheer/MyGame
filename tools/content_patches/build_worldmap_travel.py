"""Add two model-painted native map buttons without rebuilding the existing map."""
from __future__ import annotations

import hashlib
import json
from pathlib import Path
import struct
import subprocess
import xml.etree.ElementTree as ET
import zlib

from PIL import Image, ImageDraw, ImageFont
import amf3rt as amf
from patch_tsuchikage_model import fields, obj, put, unpack
from build_iwagakure_art import swf_parts, pack_swf, encode_bitmap, write_tags

ROOT = Path(__file__).resolve().parents[2]
LIVE = ROOT / 'www/act_web_nya_208_isolated'
ART = ROOT / 'output/imagegen/worldmap-travel'
AUDIT = ROOT / 'output/worldmap-travel-audit'
CANDIDATE = ART / 'candidate'
FRONT = 'swf/WorldMap/WorldMap_Front.swf'
MARKER = 'worldmap-earth-and-fire-temple-travel-v1'
JAVA = Path('C:/Program Files/JetBrains/WebStorm 2025.1.3/jbr/bin/java.exe')
FFDEC = ROOT.parent / 'ffdec_25.1.3/ffdec.jar'
DESTINATIONS = (
    dict(index=13, mapid='113010000', mapName='土之国', reqLevel=100,
         mobLevel='122级-132级', farmLevel='-', bossName='土影',
         bossTime='见世界Boss活动', output='装备 / 强化材料', portalId=0,
         stem='land-of-earth', x=150, y=30),
    dict(index=14, mapid='114010000', mapName='火之寺', reqLevel=100,
         mobLevel='100级', farmLevel='-', bossName='角都 / 飞段',
         bossTime='击败后5分钟', output='强化灵珠 / 剧情奖励', portalId=0,
         stem='fire-temple', x=440, y=255),
)


def digest(data):
    return hashlib.sha256(data).hexdigest()


class Bits:
    """The small bit fields used by SWF rectangles, matrices and shape edges."""
    def __init__(self):
        self.value = ''

    def add(self, value, size):
        self.value += format(value & ((1 << size) - 1), f'0{size}b') if size else ''
        return self

    def finish(self):
        padded = self.value + '0' * (-len(self.value) % 8)
        return int(padded, 2).to_bytes(len(padded) // 8, 'big')


def signed_bits(*values):
    return max(1, max(abs(v).bit_length() + 1 for v in values))


def rectangle(width, height):
    size = signed_bits(width, height)
    b = Bits().add(size, 5)
    for value in (0, width, 0, height):
        b.add(value, size)
    return b.finish()


def matrix(x=0, y=0, scale=None):
    b = Bits().add(int(scale is not None), 1)
    if scale is not None:
        value = round(scale * 65536)
        size = signed_bits(value)
        b.add(size, 5).add(value, size).add(value, size)
    b.add(0, 1)  # no rotation
    size = signed_bits(x, y) if x or y else 0
    return b.add(size, 5).add(x, size).add(y, size).finish()


def bitmap_shape(character, bitmap, width, height):
    w, h = width * 20, height * 20
    # One clipped bitmap fill, no strokes; labels are baked into the bitmap.
    data = struct.pack('<H', character) + rectangle(w, h)
    data += b'\x01\x41' + struct.pack('<H', bitmap) + matrix(scale=20) + b'\x00'
    b = Bits().add(1, 4).add(0, 4)
    b.add(0, 1).add(5, 5).add(1, 5).add(0, 1).add(0, 1).add(1, 1)
    for dx, dy in ((w, 0), (0, h), (-w, 0), (0, -h)):
        delta = dx or dy
        size = signed_bits(delta)
        b.add(1, 1).add(1, 1).add(size - 2, 4).add(0, 1)
        b.add(int(dy != 0), 1).add(delta, size)
    return data + b.add(0, 6).finish()


def place(character, depth, x=0, y=0, name=None):
    flags = 6 | (32 if name else 0)
    data = struct.pack('<BHH', flags, depth, character) + matrix(x * 20, y * 20)
    return data + (name.encode('ascii') + b'\0' if name else b'')


def tag_stream(raw):
    result = []
    offset = 0
    while offset < len(raw):
        head = struct.unpack_from('<H', raw, offset)[0]
        offset += 2
        code, length = head >> 6, head & 63
        if length == 63:
            length = struct.unpack_from('<I', raw, offset)[0]
            offset += 4
        result.append((code, raw[offset:offset + length]))
        offset += length
    if offset != len(raw):
        raise ValueError('Truncated native tag stream')
    return result


def make_icon(destination):
    image = Image.open(ART / 'originals' / (destination['stem'] + '.png')).convert('RGBA')
    if image.getchannel('A').getextrema()[0] != 0:
        raise ValueError('Model-generated transparent art is required')
    # Remove only faint exterior glow, preserving the model-painted artwork.
    image.putalpha(image.getchannel('A').point(lambda a: 0 if a < 64 else a))
    image = image.crop(image.getchannel('A').getbbox())
    image.thumbnail((72, 65), Image.Resampling.LANCZOS)
    canvas = Image.new('RGBA', (80, 86))
    canvas.alpha_composite(image, ((80 - image.width) // 2, 65 - image.height))
    draw = ImageDraw.Draw(canvas)
    font = ImageFont.truetype('C:/Windows/Fonts/msyhbd.ttc', 15)
    draw.text((40, 67), destination['mapName'], font=font, anchor='mt',
              fill='white', stroke_width=2, stroke_fill='#57432b')
    folder = ART / 'icons'
    folder.mkdir(parents=True, exist_ok=True)
    canvas.save(folder / (destination['stem'] + '.png'))
    return canvas


def patch_front(raw):
    header, tags = swf_parts(raw)
    if b'worldMapItem_14\0' in b''.join(p for _, p in tags):
        raise ValueError('World map buttons already exist; do not patch twice')
    character_ids = {struct.unpack_from('<H', p)[0] for code, p in tags
                     if code in (2, 6, 20, 21, 22, 32, 35, 36, 39, 83, 90)}
    next_id = max(character_ids) + 1
    added = []
    placements = []
    for i, destination in enumerate(DESTINATIONS):
        image = make_icon(destination)
        bitmap_id, shape_id, sprite_id = next_id + 3 * i, next_id + 3 * i + 1, next_id + 3 * i + 2
        added.extend(((36, encode_bitmap(36, bitmap_id, image)),
                      (32, bitmap_shape(shape_id, bitmap_id, image.width, image.height)),
                      (39, struct.pack('<HH', sprite_id, 1) + write_tags(b'',
                          [(26, place(shape_id, 1)), (1, b''), (0, b'')]))))
        x, y = destination['x'], destination['y']
        number = destination['index'] + 1
        placements.extend(((26, place(sprite_id, 64 + i * 2, x, y, f'worldMapItem_{number}')),
                           (26, place(35, 65 + i * 2, x + 40, y + 88, f'bangqi_{number}'))))
    rebuilt = []
    for code, payload in tags:
        if code == 39 and struct.unpack_from('<H', payload)[0] == 42:
            rebuilt.extend(added)
            timeline = tag_stream(payload[4:])
            index = next(i for i, (tag, _) in enumerate(timeline) if tag == 1)
            timeline[index:index] = placements
            payload = payload[:4] + write_tags(b'', timeline)
        rebuilt.append((code, payload))
    return pack_swf(raw, header, rebuilt)


def patch_data(raw, manifest):
    if MARKER in manifest.get('projectOverlays', ()):
        return raw, manifest
    node = amf.Parser(raw).value()
    root = fields(node)
    world = unpack(fields(root['Etc'])['WorldMap'])
    front = fields(world)['front']
    existing = fields(front)
    if any(str(d['index']) in existing for d in DESTINATIONS):
        raise ValueError('New destination indices are already occupied')
    for destination in DESTINATIONS:
        values = {k: v for k, v in destination.items() if k not in ('index', 'stem', 'x', 'y')}
        put(front, str(destination['index']), obj(**values))
    put(root['Etc'], 'WorldMap', zlib.compress(amf.write(world)))
    data = amf.write(node)
    updated = json.loads(json.dumps(manifest))
    updated['runtimeGameDataSha256'] = digest(data)
    updated.setdefault('projectOverlays', []).append(MARKER)
    return data, updated


def ffdec(*args):
    subprocess.run([str(JAVA), '-jar', str(FFDEC), *map(str, args)], check=True,
                   stdout=subprocess.PIPE, stderr=subprocess.PIPE)


def render_preview():
    resource = CANDIDATE / FRONT
    xml = AUDIT / 'after.xml'
    ffdec('-swf2xml', resource, xml)
    root = ET.parse(xml).getroot()
    sprite = next(t for t in root.find('tags') if t.get('spriteId') == '42')
    # Runtime removes placeholder children before placing the position flags.
    for tag in list(sprite.find('subTags')):
        if tag.get('name', '').startswith('bangqi_'):
            sprite.find('subTags').remove(tag)
    clean_xml, clean_swf = AUDIT / 'preview-only.xml', AUDIT / 'preview-only.swf'
    ET.ElementTree(root).write(clean_xml, encoding='utf-8', xml_declaration=True)
    ffdec('-xml2swf', clean_xml, clean_swf)
    ffdec('-selectid', 42, '-export', 'sprite', AUDIT / 'after-sprite', clean_swf)
    front = Image.open(AUDIT / 'after-sprite/DefineSprite_42_WorldMap_Front/1.png').convert('RGBA')
    # Bounds: minimum x=3.3 (original leftmost icon), minimum y=30 (new Earth icon).
    background = Image.open(AUDIT / 'back-sprite/DefineSprite_3_WorldMap_Back/1.png').convert('RGBA')
    preview = Image.new('RGBA', (745, 422), '#eee6b9')
    preview.alpha_composite(background)
    preview.alpha_composite(front, (3, 30))
    preview.convert('RGB').save(ART / 'map-preview.jpg', quality=95)


def build():
    files = ('dat/GameData.dat', 'nya211-gamedata-authority.json', FRONT)
    source = {f: (LIVE / f).read_bytes() for f in files}
    manifest = json.loads(source['nya211-gamedata-authority.json'])
    if manifest['runtimeGameDataSha256'] != digest(source['dat/GameData.dat']):
        raise ValueError('Live GameData authority mismatch')
    data, manifest = patch_data(source['dat/GameData.dat'], manifest)
    output = {'dat/GameData.dat': data, 'nya211-gamedata-authority.json':
              (json.dumps(manifest, ensure_ascii=False, indent=2) + '\n').encode('utf-8'),
              FRONT: patch_front(source[FRONT])}
    for relative, raw in output.items():
        path = CANDIDATE / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    receipt = dict(source={k: digest(v) for k, v in source.items()},
                   candidate={k: digest(v) for k, v in output.items()},
                   server_sha256=digest((ROOT / 'tools/fake_flash_server.py').read_bytes()))
    (ART / 'build-receipt.json').write_text(json.dumps(receipt, indent=2), encoding='utf-8')
    render_preview()
    print('Built candidate and native map preview:', ART / 'map-preview.jpg')


if __name__ == '__main__':
    build()
