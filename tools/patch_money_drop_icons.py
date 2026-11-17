"""Patch only PicTool.getMesoPic in the current client, preserving other SWF patches.

Run with --apply to update asset/MainLib.swf. The exact original method signature
is required; a different client fails closed instead of replacing shared constants.
"""
from pathlib import Path
import argparse
import struct
import zlib


OLD_CODE = bytes.fromhex(
    "d0 30 ef 01 da f0 01 00 00 ef 01 dd f0 01 01 00 ef 01 ee f6 01 02 82 03 "
    "24 00 73 d7 d1 24 64 0c 09 00 00 2d f2 04 73 d7 10 27 00 00 "
    "d1 25 f4 03 0c 09 00 00 2d f3 04 73 d7 10 16 00 00 "
    "d1 25 e8 07 0c 09 00 00 2d f4 04 73 d7 10 05 00 00 2d f5 04 73 d7 "
    "5d a8 02 60 a8 02 66 c7 cc 01 d3 60 f9 bd 01 4a a8 02 03 48"
)
# getlocal1; pushshort 1000; ifgt bills; otherwise coin. The selected integer
# pool entries are the existing 90000001 (gold coin) and 90000002 (banknotes).
NEW_CODE = bytes.fromhex(
    "d0 30 d1 25 e8 07 17 09 00 00 2d f3 04 73 d7 10 05 00 00 2d f4 04 73 d7 "
    "5d a8 02 60 a8 02 66 c7 cc 01 d3 60 f9 bd 01 4a a8 02 03 48"
)


def encode_u30(value: int) -> bytes:
    result = bytearray()
    while value > 127:
        result.append((value & 127) | 128)
        value >>= 7
    return bytes(result) + bytes([value])


def patch_swf(data: bytes) -> bytes:
    if data[:3] not in (b"FWS", b"CWS"):
        raise ValueError("Unsupported SWF compression")
    raw = zlib.decompress(data[8:]) if data[:3] == b"CWS" else data[8:]
    if struct.unpack_from("<I", data, 4)[0] != len(raw) + 8:
        raise ValueError("Invalid SWF length")
    original = encode_u30(len(OLD_CODE)) + OLD_CODE
    patched = encode_u30(len(NEW_CODE)) + NEW_CODE
    if raw.count(patched) == 1 and original not in raw:
        return data
    if raw.count(original) != 1:
        raise ValueError("Expected exactly one original getMesoPic method")
    pos = (5 + (raw[0] >> 3) * 4 + 7) // 8 + 4
    while pos < len(raw):
        start = pos
        header = struct.unpack_from("<H", raw, pos)[0]
        pos += 2
        tag, length = header >> 6, header & 63
        if length == 63:
            length = struct.unpack_from("<I", raw, pos)[0]
            pos += 4
        payload = raw[pos:pos + length]
        if tag in (72, 82) and original in payload:
            payload = payload.replace(original, patched, 1)
            tag_header = struct.pack("<HI", (tag << 6) | 63, len(payload))
            raw = raw[:start] + tag_header + payload + raw[pos + length:]
            header = data[:4] + struct.pack("<I", len(raw) + 8)
            return header + (zlib.compress(raw) if data[:3] == b"CWS" else raw)
        pos += length
    raise ValueError("getMesoPic was not inside an ABC tag")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    path = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset/MainLib.swf"
    original = path.read_bytes()
    result = patch_swf(original)
    if args.apply and result != original:
        backup = path.with_name("MainLib.before-money-threshold.swf.bak")
        if not backup.exists():
            backup.write_bytes(original)
        temporary = path.with_suffix(".swf.tmp")
        temporary.write_bytes(result)
        temporary.replace(path)
    print("already patched" if result == original else "patched" if args.apply else "patch validated; use --apply to write")
