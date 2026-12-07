"""Write a monster-frame swf without the Flex compiler: one DefineBitsLossless2 per picture, one `class X extends BitmapData` per picture, and the SymbolClass that names them.

The bytes follow what mxmlc made for the game's own Mob swfs (Mob_1000049.swf): the first tags of that file (file attributes, background, scene labels) are reused as they are, so
the client loads this file the same way. The ABC is the smallest that does the job: one script per class, each with an empty static initialiser, a constructor that calls
BitmapData's with (width, height), and the script initialiser that builds the class.
"""
from __future__ import annotations

import struct
import sys
import io
import zlib
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

GAME = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(GAME / "tools" / "content_patches"))
from gen_gear_icons import LOSSLESS2, encode_bitmap, read_tags  # noqa: E402

TEMPLATE = GAME / "www" / "act_web_nya_208_isolated" / "swf" / "Mob" / "Mob_1000049.swf"
KEEP_FROM_TEMPLATE = (69, 77, 9, 86)          # file attributes, metadata, background colour, scene and frame labels
DO_ABC2, SYMBOL_CLASS, SHOW_FRAME, END = 82, 76, 1, 0


def u30(value: int) -> bytes:
    out = bytearray()
    while True:
        byte = value & 0x7F
        value >>= 7
        out.append(byte | (0x80 if value else 0))
        if not value:
            return bytes(out)


def string_info(text: str) -> bytes:
    data = text.encode("utf-8")
    return u30(len(data)) + data


def build_abc(class_names: list[str]) -> bytes:
    strings = ["", "Number", "flash.display", "BitmapData", "Object", *class_names]     # the empty package name is an entry of its own, as in the compiled originals
    index = {text: i + 1 for i, text in enumerate(strings)}
    # namespaces: 1 = package "", 2 = package flash.display (kind 0x16 is a package namespace)
    namespaces = [(0x16, index[""]), (0x16, index["flash.display"])]
    # multinames (all QName, kind 7): 1 Number, 2 Object, 3 flash.display.BitmapData, then one per class
    multinames = [(1, index["Number"]), (1, index["Object"]), (2, index["BitmapData"])] + [(1, index[name]) for name in class_names]
    count = len(class_names)
    pool = bytearray()
    pool += u30(1) + u30(1) + u30(1)                                                  # no ints, uints, doubles
    pool += u30(len(strings) + 1) + b"".join(string_info(text) for text in strings)
    pool += u30(len(namespaces) + 1) + b"".join(bytes([kind]) + u30(name) for kind, name in namespaces)
    pool += u30(1)                                                                    # no ns sets
    pool += u30(len(multinames) + 1) + b"".join(bytes([7]) + u30(ns) + u30(name) for ns, name in multinames)
    # methods: per class i: 3i static init, 3i+1 constructor, 3i+2 script init
    methods = bytearray(u30(count * 3))
    for _ in range(count):
        methods += u30(0) + u30(0) + u30(0) + bytes([0])                              # static initialiser: no params, returns *, unnamed
        methods += u30(2) + u30(0) + u30(1) + u30(1) + u30(0) + bytes([0])            # constructor: (Number, Number)
        methods += u30(0) + u30(0) + u30(0) + bytes([0])                              # script initialiser
    metadata = u30(0)
    instances, classes, scripts = bytearray(u30(count)), bytearray(), bytearray(u30(count))
    for i in range(count):
        name_multiname = 4 + i
        instances += u30(name_multiname) + u30(3) + bytes([0]) + u30(0) + u30(3 * i + 1) + u30(0)       # name, super BitmapData, flags (none), interfaces 0, iinit, no traits
        classes += u30(3 * i) + u30(0)                                                                  # cinit, no traits
        scripts += u30(3 * i + 2) + u30(1) + u30(name_multiname) + bytes([4]) + u30(1) + u30(i)         # one class trait: slot 1, class index i
    classes = bytes(classes)
    bodies = bytearray(u30(count * 3))
    for i in range(count):
        name_multiname = 4 + i
        static_code = bytes([0xD0, 0x30, 0x47])                                                         # getlocal0 pushscope returnvoid
        bodies += u30(3 * i) + u30(1) + u30(1) + u30(4) + u30(5) + u30(len(static_code)) + static_code + u30(0) + u30(0)
        constructor_code = bytes([0xD0, 0x30, 0xD0, 0xD1, 0xD2, 0x49, 2, 0x47])                         # getlocal0 pushscope getlocal0 getlocal1 getlocal2 constructsuper 2 returnvoid
        bodies += u30(3 * i + 1) + u30(3) + u30(3) + u30(5) + u30(6) + u30(len(constructor_code)) + constructor_code + u30(0) + u30(0)
        script_code = (bytes([0xD0, 0x30, 0x65, 0, 0x60]) + u30(2) + bytes([0x30, 0x60]) + u30(3) + bytes([0x30, 0x60]) + u30(3)
                       + bytes([0x58]) + u30(i) + bytes([0x1D, 0x1D, 0x68]) + u30(name_multiname) + bytes([0x47]))
        bodies += u30(3 * i + 2) + u30(2) + u30(1) + u30(1) + u30(4) + u30(len(script_code)) + script_code + u30(0) + u30(0)
    return struct.pack("<HH", 16, 46) + bytes(pool) + bytes(methods) + metadata + bytes(instances) + classes + bytes(scripts) + bytes(bodies)


def tag(code: int, data: bytes) -> bytes:
    if len(data) < 0x3F:
        return struct.pack("<H", (code << 6) | len(data)) + data
    return struct.pack("<HI", (code << 6) | 0x3F, len(data)) + data


JPEG3 = 35


def bleed_colour_into_transparency(picture: Image.Image) -> Image.Image:
    """The colours of nearly transparent pixels are meaningless and noisy, and a JPEG would smear them into the visible pixels next to them: replace them by the colours around (a blur weighted by opacity)."""
    pixels = np.asarray(picture, dtype=np.float32)
    weight = pixels[..., 3] / 255
    spread = lambda layer: np.asarray(Image.fromarray(np.clip(layer, 0, 255).round().astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(6)), dtype=np.float32)
    coverage = np.maximum(spread(weight * 255), 1)
    near = np.dstack([spread(pixels[..., c] * weight) * 255 / coverage for c in range(3)])
    weight = weight[..., None]
    fill = np.clip(near, 0, 255)
    keep = np.clip(weight * 16, 0, 1)                     # the painted colours are kept from about 6% opacity up; only the almost invisible pixels are replaced
    rgb = pixels[..., :3] * keep + fill * (1 - keep)
    return Image.fromarray(np.dstack([rgb, pixels[..., 3]]).round().astype(np.uint8), "RGBA")


def jpeg3_bitmap(character: int, picture: Image.Image, quality: int) -> bytes:
    """DefineBitsJPEG3: the colours as a JPEG and the opacity as a separate zlib-compressed byte per pixel. Far smaller than the lossless tag for soft, glowing paintings."""
    picture = bleed_colour_into_transparency(picture.convert("RGBA"))
    jpeg = io.BytesIO()
    picture.convert("RGB").save(jpeg, "JPEG", quality=quality, subsampling=0, optimize=True)
    return struct.pack("<HI", character, jpeg.tell()) + jpeg.getvalue() + zlib.compress(picture.getchannel("A").tobytes(), 9)


def build_swf(pictures: dict[str, Image.Image], jpeg_quality: int | None = None) -> bytes:
    """pictures: class name -> RGBA picture. Returns the compressed swf; with jpeg_quality the pictures are stored as JPEG + opacity instead of lossless."""
    raw = TEMPLATE.read_bytes()
    body = zlib.decompress(raw[8:]) if raw[:3] == b"CWS" else raw[8:]
    header, template_tags = read_tags(body)
    out = bytearray(header)
    for code, data in template_tags:
        if code in KEEP_FROM_TEMPLATE:
            out += tag(code, data)
    names = list(pictures)
    for character, name in enumerate(names, start=1):
        if jpeg_quality is None:
            out += tag(LOSSLESS2, encode_bitmap(LOSSLESS2, character, pictures[name]))
        else:
            out += tag(JPEG3, jpeg3_bitmap(character, pictures[name], jpeg_quality))
    out += tag(DO_ABC2, struct.pack("<I", 1) + b"frame1\0" + build_abc(names))
    out += tag(SYMBOL_CLASS, struct.pack("<H", len(names)) + b"".join(struct.pack("<H", i) + name.encode() + b"\0" for i, name in enumerate(names, start=1)))
    out += tag(SHOW_FRAME, b"") + tag(END, b"")
    swf = struct.pack("<I", len(out) + 8)
    return b"CWS" + bytes([raw[3]]) + swf + zlib.compress(bytes(out), 9)
