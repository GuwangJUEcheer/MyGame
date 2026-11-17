"""Recolour the 神话 equipment frame from the gold-orange-pink-violet rainbow to a flat light pink (five near-identical values, so they stay distinct pool entries).

The frame is the orange frame shape filled with ItemFactory.ZB_LINGHUA_TRUE_COLORS (five integers
in the ABC constant pool, each used once). They are replaced by same-length integers, so nothing
else in the file moves. The tooltip / stall / trade name gradients read the same constant and follow.

Run with --apply to update asset/MainLib.swf; the original is kept once as a .bak file.
"""
from pathlib import Path
import argparse
import struct
import zlib

OLD_COLORS = (0xFFE06B, 0xFFBF63, 0xFF9BB3, 0xDD88FF, 0xAF6DFF)
NEW_COLORS = (0xFFC8DC, 0xFFC8DD, 0xFFC9DC, 0xFFC9DD, 0xFFC9DE)


def encode_int(value: int) -> bytes:
    result = bytearray()
    while value > 127:
        result.append((value & 127) | 128)
        value >>= 7
    return bytes(result) + bytes([value])


def patch_abc_payload(payload: bytes) -> bytes:
    for old, new in zip(OLD_COLORS, NEW_COLORS):
        payload = payload.replace(encode_int(old), encode_int(new), 1)
    return payload


def patch_swf(data: bytes) -> bytes:
    raw = zlib.decompress(data[8:])
    olds = [encode_int(c) for c in OLD_COLORS]
    news = [encode_int(c) for c in NEW_COLORS]
    assert all(len(o) == len(n) == 4 for o, n in zip(olds, news))
    if all(raw.count(n) == 1 for n in news) and not any(o in raw for o in olds):
        return data
    if any(raw.count(o) != 1 for o in olds):
        raise ValueError("Expected every original colour exactly once")
    pos = (5 + (raw[0] >> 3) * 4 + 7) // 8 + 4
    while pos < len(raw):
        header = struct.unpack_from("<H", raw, pos)[0]
        body = pos + 2
        tag, length = header >> 6, header & 63
        if length == 63:
            length = struct.unpack_from("<I", raw, body)[0]
            body += 4
        payload = raw[body:body + length]
        if tag in (72, 82) and all(o in payload for o in olds):
            raw = raw[:body] + patch_abc_payload(payload) + raw[body + length:]
            return data[:4] + struct.pack("<I", len(raw) + 8) + zlib.compress(raw)
        pos = body + length
    raise ValueError("The colours were not inside one ABC tag")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    path = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset/MainLib.swf"
    original = path.read_bytes()
    result = patch_swf(original)
    if args.apply and result != original:
        backup = path.with_name(path.stem + ".before-myth-frame-pink.swf.bak")
        if not backup.exists():
            backup.write_bytes(original)
        path.write_bytes(result)
    print("already patched" if result == original else "patched" if args.apply else "validated")
