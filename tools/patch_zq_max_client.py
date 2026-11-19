"""Raise the client's chakra-essence cap (UIConfig.ZQ_MAX, shown on the essence bar and tooltip) from 500000 to 20000000.

The constant lives only in the ABC integer pool, referenced by index everywhere, so changing that one pool entry is
enough and no code offsets move. A client without exactly one 500000 entry fails closed.

Run with --apply to update asset/MainLib*.swf (a .bak of the original is kept beside each).
"""
from pathlib import Path
import argparse
import struct
import zlib

OLD_VALUE, NEW_VALUE = 500_000, 20_000_000
ASSET_DIR = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset"
DO_ABC_TAGS = (72, 82)
ABC_VERSION = bytes([16, 0, 46, 0])                   # minor 16, major 46


def read_u30(data: bytes, pos: int) -> tuple[int, int]:
    value = shift = 0
    while True:
        byte = data[pos]
        pos += 1
        value |= (byte & 127) << shift
        shift += 7
        if not byte & 128:
            return value, pos


def encode_s32(value: int) -> bytes:
    value &= 0xFFFFFFFF
    result = bytearray()
    while True:
        byte = value & 127
        value >>= 7
        if value:
            result.append(byte | 128)
        else:
            result.append(byte)
            return bytes(result)


def abc_start(payload: bytes, tag: int) -> int:
    """Where the ABC data starts in a DoABC tag payload."""
    if tag == 72:
        return 0
    return payload.index(b"\0", 4) + 1


def patch_abc(payload: bytes, tag: int) -> bytes | None:
    """The payload with the integer-pool entry changed, or None if it has no such entry."""
    start = abc_start(payload, tag)
    if payload[start:start + 4] != ABC_VERSION:
        raise ValueError("Unexpected ABC header")
    pos = start + 4                                   # minor and major version
    count, pos = read_u30(payload, pos)
    for _ in range(max(0, count - 1)):
        entry_start = pos
        value, pos = read_u30(payload, pos)
        if value == OLD_VALUE:
            return payload[:entry_start] + encode_s32(NEW_VALUE) + payload[pos:]
    return None


def patch_swf(data: bytes) -> bytes:
    if data[:3] not in (b"FWS", b"CWS"):
        raise ValueError("Unsupported SWF compression")
    raw = zlib.decompress(data[8:]) if data[:3] == b"CWS" else data[8:]
    pos = (5 + (raw[0] >> 3) * 4 + 7) // 8 + 4
    changed = 0
    while pos < len(raw):
        start = pos
        header = struct.unpack_from("<H", raw, pos)[0]
        pos += 2
        tag, length = header >> 6, header & 63
        if length == 63:
            length = struct.unpack_from("<I", raw, pos)[0]
            pos += 4
        payload = raw[pos:pos + length]
        if tag in DO_ABC_TAGS:
            patched = patch_abc(payload, tag)
            if patched is not None:
                tag_header = struct.pack("<HI", (tag << 6) | 63, len(patched))
                raw = raw[:start] + tag_header + patched + raw[pos + length:]
                pos = start + len(tag_header) + len(patched)
                changed += 1
                continue
        pos += length
    if changed != 1:
        raise ValueError(f"Expected exactly one ABC integer entry of {OLD_VALUE}, found {changed}")
    header = data[:4] + struct.pack("<I", len(raw) + 8)
    return header + (zlib.compress(raw) if data[:3] == b"CWS" else raw)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    for path in sorted(ASSET_DIR.glob("MainLib*.swf")):
        original = path.read_bytes()
        try:
            result = patch_swf(original)
        except ValueError as error:
            print(f"{path.name}: skipped ({error})")
            continue
        if apply:
            backup = path.with_name(path.stem + ".before-zq-max.swf.bak")
            if not backup.exists():
                backup.write_bytes(original)
            temporary = path.with_suffix(".swf.tmp")
            temporary.write_bytes(result)
            temporary.replace(path)
        print(f"{path.name}: {'patched' if apply else 'patch validated; use --apply to write'}")


if __name__ == "__main__":
    main()
