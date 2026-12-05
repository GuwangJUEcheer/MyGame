"""The 柔拳 page shows eleven stages instead of eight (八卦空掌, 八卦空壁掌 and 八卦掌回天 come after 空天, see content_patches/add_soft_fist_stages.py).

RouQuanPanel was built for eight stages: eight round buttons around the picture of the 八卦 circle, a character picture for each, `PageComponent(8, 1)`, and `setPage` only
accepts pages below 9. RouQuanManager treats stage 8 as the last one. The patch, edited as P-code (FFDec replaces whole method bodies):

  RouQuanPanel.createChildren          three more `_charPosition` points, three more buttons (in the free corners of the picture), `PageComponent(11, 1)`
  RouQuanPanel.createRouQuanButton     a button above 8 takes its skin from `UISwf_RouQuanBtn<n>_Image` (the first eight keep `UISwf_RouQuanUI_Button<n>`)
  RouQuanPanel.setPage                 pages up to 11
  RouQuanManager.getRouQuanProps       stages up to 11, the last one cannot be raised further

and writes the new pictures (movie_expansion/soft_fist_ui, made by soft_fist_ui_art.py) as swfs next to the others in swf/UISwf: UISwf_RouQuanChar9-11.swf (class
UISwf_RouQuanChar<n>_Image, 71x99) and UISwf_RouQuanBtn9-11.swf (class UISwf_RouQuanBtn<n>_Image, 37x37), each a copy of an existing UISwf swf with its bitmap and
its shape's size replaced.

Run with --apply to write. The current MainLib.swf is kept once as MainLib.before-soft-fist.swf.bak and every run starts from it.
"""
from pathlib import Path
import argparse
import shutil
import struct
import sys
import tempfile
import zlib

from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE / 'content_patches'))
import patch_byakugan_client as base  # noqa: E402
from abc_method_bodies import abc_blobs, class_method_bodies  # noqa: E402
from build_iwagakure_art import pack_swf, swf_parts, u30  # noqa: E402
from gen_gear_icons import encode_bitmap  # noqa: E402
from patch_byakugan_client import SWF, export_class, method_block, replace_body, single_index  # noqa: E402

base.FFDEC = HERE / 'ffdec' / 'ffdec-cli.jar'
PANEL = 'com.mxw.uifl.controls.rouQuan.RouQuanPanel'
MANAGER = 'com.mxw.uifl.controls.rouQuan.RouQuanManager'
ART = HERE.parent / 'movie_expansion' / 'soft_fist_ui'
UI_SWF = SWF.parents[1] / 'swf' / 'UISwf'
OLD_STAGES, NEW_STAGES = 8, 11
CHAR_POSITIONS = ((165, 18), (164, 22), (166, 20))                  # where the character picture of stage 9, 10, 11 goes (the pictures carry an aura around the figure)
BUTTON_POSITIONS = ((10, 8), (361, 8), (361, 154))                  # stage 9, 10, 11 buttons: the free corners of the 八卦 picture
BUILTIN_PUSH = 'callpropvoid QName(Namespace("http://adobe.com/AS3/2006/builtin"),"push"), 1'
PRIVATE = 'PrivateNamespace(null,"274")'
POINT = 'QName(PackageNamespace("flash.geom"),"Point")'


def push_int(value: int) -> str:
    return f'pushbyte {value}' if -128 <= value <= 127 else f'pushshort {value}'


def more_char_positions(block: list[str]) -> list[str]:
    anchor = single_index(block, 'pushscope')
    added = []
    for x, y in CHAR_POSITIONS:
        added += ['getlocal0', f'getproperty QName({PRIVATE},"_charPosition")', f'findpropstrict {POINT}', push_int(x), push_int(y), f'constructprop {POINT}, 2', BUILTIN_PUSH]
    return block[:anchor + 1] + added + block[anchor + 1:]


def more_buttons(block: list[str]) -> list[str]:
    """After the call that makes button 8 and pushes it into `buttons`, the same for 9, 10 and 11."""
    anchor = single_index(block, 'pushbyte 47')
    if block[anchor - 1] != 'pushbyte 60' or block[anchor + 1] != 'pushbyte 8' or not block[anchor + 2].startswith('callproperty ') or block[anchor + 3] != BUILTIN_PUSH:
        raise ValueError('createChildren: button 8 is not where expected')
    call = block[anchor + 2]
    added = []
    for number, (x, y) in enumerate(BUTTON_POSITIONS, start=OLD_STAGES + 1):
        added += ['getlocal0', f'getproperty QName({PRIVATE},"buttons")', 'getlocal0', push_int(x), push_int(y), push_int(number), call, BUILTIN_PUSH]
    return block[:anchor + 4] + added + block[anchor + 4:]


def eleven_pages(block: list[str]) -> list[str]:
    anchors = [n for n in range(1, len(block) - 1) if block[n] == 'pushbyte 8' and 'PageComponent' in block[n - 1] and block[n + 1] == 'pushbyte 1']
    if len(anchors) != 1:
        raise ValueError(f'createChildren: expected one PageComponent(8, 1), found {len(anchors)}')
    return block[:anchors[0]] + [f'pushbyte {NEW_STAGES}'] + block[anchors[0] + 1:]


def create_children(block: list[str]) -> list[str]:
    return eleven_pages(more_buttons(more_char_positions(block)))


def new_button_skin(block: list[str]) -> list[str]:
    """style = {upSkin: n > 8 ? "UISwf_RouQuanBtn" + n + "_Image" : "UISwf_RouQuanUI_Button" + n}"""
    anchor = single_index(block, 'pushstring "UISwf_RouQuanUI_Button"')
    if block[anchor + 1:anchor + 3] != ['getlocal3', 'add']:
        raise ValueError('createRouQuanButton: the skin name is not where expected')
    old, join = 'ofsOldSkin', 'ofsSkinJoined'
    replacement = ['getlocal3', f'pushbyte {OLD_STAGES}', f'ifngt {old}',
                   'pushstring "UISwf_RouQuanBtn"', 'getlocal3', 'add', 'pushstring "_Image"', 'add', f'jump {join}',
                   f'{old}:', 'pushstring "UISwf_RouQuanUI_Button"', 'getlocal3', 'add',
                   f'{join}:']
    return block[:anchor] + replacement + block[anchor + 3:]


def pages_to_eleven(block: list[str]) -> list[str]:
    anchor = single_index(block, 'pushbyte 9')
    if block[anchor + 1] != 'lessthan':
        raise ValueError('setPage: the page limit is not where expected')
    return block[:anchor] + [f'pushbyte {NEW_STAGES + 1}'] + block[anchor + 1:]


def stages_to_eleven(block: list[str]) -> list[str]:
    """`param1 > 8` (no such stage) and `param1 == 8` (the last stage cannot be raised) become 11."""
    block = list(block)
    for following in ('greaterthan', 'equals'):
        anchors = [n for n in range(1, len(block) - 1) if block[n] == 'pushbyte 8' and block[n - 1] == 'getlocal1' and block[n + 1] == following]
        if len(anchors) != 1:
            raise ValueError(f'getRouQuanProps: expected one "param1 {following} 8", found {len(anchors)}')
        block[anchors[0]] = f'pushbyte {NEW_STAGES}'
    return block


def ui_swf(template: str, old_class: str, new_class: str, picture: Image.Image) -> bytes:
    """A copy of a UISwf swf (one bitmap, one rectangle filled with it, one sprite, one class) holding this picture under this class name."""
    raw = (UI_SWF / template).read_bytes()
    header, tags = swf_parts(raw)
    width, height = picture.size
    old, new = old_class.encode(), new_class.encode()
    rebuilt = []
    for code, payload in tags:
        if code == 35:
            character = struct.unpack_from('<H', payload)[0]
            code, payload = 36, encode_bitmap(36, character, picture)
        elif code == 2:
            payload = rectangle_shape(struct.unpack_from('<H', payload)[0], bitmap_of(payload), width, height)
        elif code == 82:
            needle = u30(len(old)) + old
            if payload.count(needle) != 1:
                raise ValueError('expected one ABC class-name string')
            payload = payload.replace(needle, u30(len(new)) + new)
        elif code == 76:
            payload = payload.replace(old + b'\0', new + b'\0')
        rebuilt.append((code, payload))
    return pack_swf(raw, header, rebuilt)


def bitmap_of(shape: bytes) -> int:
    """The bitmap id of the one bitmap fill (type 0x43) in the template shape: it follows the bounds, a fill count of 1 and the type byte."""
    marker = shape.index(b'\x01\x43', 2)
    return struct.unpack_from('<H', shape, marker + 2)[0]


class Bits:
    def __init__(self) -> None:
        self.items: list[int] = []

    def put(self, value: int, count: int) -> None:
        value &= (1 << count) - 1
        self.items += [(value >> (count - 1 - n)) & 1 for n in range(count)]

    def align(self) -> bytes:
        while len(self.items) % 8:
            self.items.append(0)
        return bytes(int(''.join(map(str, self.items[n:n + 8])), 2) for n in range(0, len(self.items), 8))


def rectangle_shape(shape_id: int, bitmap_id: int, width: int, height: int) -> bytes:
    """DefineShape: a width x height rectangle filled with the bitmap at 1:1 (twips are 1/20 pixel), no outline."""
    w, h = width * 20, height * 20
    bounds_bits = max(w, h).bit_length() + 1
    bounds = Bits()
    bounds.put(bounds_bits, 5)
    for value in (0, w, 0, h):
        bounds.put(value, bounds_bits)
    matrix = Bits()
    matrix.put(1, 1)
    matrix.put(22, 5)
    matrix.put(20 * 65536, 22)
    matrix.put(20 * 65536, 22)
    matrix.put(0, 1)
    matrix.put(0, 5)
    path = Bits()
    path.put(0, 1)
    path.put(0b00101, 5)                                 # style change: move to, fill style 1
    path.put(bounds_bits, 5)
    path.put(w, bounds_bits)
    path.put(0, bounds_bits)
    path.put(1, 1)
    edges = ((True, h), (False, -w), (True, -h), (False, w))   # vertical / horizontal lines
    for vertical, delta in edges:
        path.put(1, 1)                                   # edge record
        path.put(1, 1)                                   # straight
        path.put(bounds_bits - 2, 4)
        path.put(0, 1)                                   # not a general line
        path.put(1 if vertical else 0, 1)
        path.put(delta, bounds_bits)
    path.put(0, 1)
    path.put(0, 5)                                       # end of shape
    return (struct.pack('<H', shape_id) + bounds.align() + b'\x01\x43' + struct.pack('<H', bitmap_id) + matrix.align()
            + b'\x00' + b'\x10' + path.align())


def fitted(picture: Image.Image, size: tuple[int, int]) -> Image.Image:
    picture = picture.copy()
    picture.thumbnail(size, Image.LANCZOS)
    canvas = Image.new('RGBA', size)
    canvas.alpha_composite(picture, ((size[0] - picture.width) // 2, size[1] - picture.height))
    return canvas


def new_swfs() -> dict[str, bytes]:
    swfs = {}
    for number in range(OLD_STAGES + 1, NEW_STAGES + 1):
        character = fitted(Image.open(ART / f'char{number}.png').convert('RGBA'), (71, 99))
        swfs[f'UISwf_RouQuanChar{number}.swf'] = ui_swf('UISwf_RouQuanChar8.swf', 'UISwf_RouQuanChar8_Image', f'UISwf_RouQuanChar{number}_Image', character)
        button = Image.open(ART / f'button{number}.png').convert('RGBA')
        swfs[f'UISwf_RouQuanBtn{number}.swf'] = ui_swf('UISwf_RouQuanChar8.swf', 'UISwf_RouQuanChar8_Image', f'UISwf_RouQuanBtn{number}_Image', button)
    return swfs


def patched_swf(source: Path, target: Path, work: Path) -> None:
    swf = source.read_bytes()
    indexes = {}
    for script, cls in ((PANEL, 'RouQuanPanel'), (MANAGER, 'RouQuanManager')):
        abc = next(blob for blob in abc_blobs(swf) if class_method_bodies(blob, cls))
        indexes[script] = class_method_bodies(abc, cls)
    lines = {PANEL: export_class(source, PANEL, work / 'panel'), MANAGER: export_class(source, MANAGER, work / 'manager')}
    steps = [(PANEL, 'createChildren', create_children), (PANEL, 'createRouQuanButton', new_button_skin), (PANEL, 'setPage', pages_to_eleven),
             (MANAGER, 'getRouQuanProps', stages_to_eleven)]
    current = source
    for number, (script, method, edit) in enumerate(steps):
        following = work / f'step-{number}.swf'
        replace_body(current, following, script, indexes[script][method], edit(method_block(lines[script], method)), work)
        current = following
    shutil.copyfile(current, target)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    backup = SWF.with_name('MainLib.before-soft-fist.swf.bak')
    swfs = new_swfs()
    with tempfile.TemporaryDirectory() as temp:
        patched = Path(temp) / 'patched.swf'
        patched_swf(backup if backup.exists() else SWF, patched, Path(temp))
        if apply:
            if not backup.exists():
                shutil.copyfile(SWF, backup)
            shutil.copyfile(patched, SWF)
            for name, body in swfs.items():
                (UI_SWF / name).write_bytes(body)
    print('patched' if apply else 'validated', sorted(swfs))


if __name__ == '__main__':
    main()
