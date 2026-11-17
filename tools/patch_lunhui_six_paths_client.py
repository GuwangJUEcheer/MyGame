"""Teach the client's 轮回眼 panel a ninth stage, 轮回六道.

LunHuiYanManager.updateLunHuiYanProps ignores every stage above 8, and the panel takes its
stage list from the LUNHUIYAN_JIEDUAN_NAMES resource string (8 names, so 外道 was "final" and
showed 已达成). Two edits: the `currJieShu > 8` check becomes `> 9`, and a ninth name is appended
in both the simplified and traditional string tables. The panel already lights every stage image
once the stage reaches 8, so stage 9 keeps the 外道 background.

Run with --apply to write; each original is kept once as .before-lunhui-six-paths.swf.bak.
Every replaced byte sequence must be present exactly once or the script fails closed.
"""
from pathlib import Path
import argparse
import struct
import zlib

STAGE_CHECK = (bytes.fromhex("d066c61f2408af12"), bytes.fromhex("d066c61f2409af12"))
NAME_LISTS = (
    ("六道开启#天道#畜生道#人间道#修罗道#饿鬼道#地狱道#外道", "#轮回六道"),
    ("六道開啟#天道#畜生道#人間道#修羅道#餓鬼道#地獄道#外道", "#輪迴六道"),
)


def encode_u30(value: int) -> bytes:
    result = bytearray()
    while value > 127:
        result.append((value & 127) | 128)
        value >>= 7
    return bytes(result) + bytes([value])


def name_pairs() -> list[tuple[bytes, bytes]]:
    pairs = []
    for old, suffix in NAME_LISTS:
        old_bytes, new_bytes = old.encode("utf-8"), (old + suffix).encode("utf-8")
        pairs.append((encode_u30(len(old_bytes)) + old_bytes, encode_u30(len(new_bytes)) + new_bytes))
    return pairs


def patch_raw(raw: bytes, pairs: list[tuple[bytes, bytes]]) -> bytes:
    if all(raw.count(new) == 1 and old not in raw for old, new in pairs):
        return raw
    for old, _ in pairs:
        if raw.count(old) != 1:
            raise ValueError(f"expected exactly one {old[:12].hex()}…, found {raw.count(old)}")
    for old, new in pairs:
        raw = raw.replace(old, new, 1)
    return raw


def patch_swf(data: bytes, pairs: list[tuple[bytes, bytes]]) -> bytes:
    if data[:3] not in (b"FWS", b"CWS"):
        raise ValueError("Unsupported SWF compression")
    raw = zlib.decompress(data[8:]) if data[:3] == b"CWS" else data[8:]
    patched = patch_raw(raw, pairs)
    if patched == raw:
        return data
    # The edit changes the ABC tag's length, so rewrite its header instead of the whole file.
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
        if tag in (72, 82) and all(old in payload or new in payload for old, new in pairs):
            for old, new in pairs:
                payload = payload.replace(old, new, 1)
            rebuilt = raw[:start] + struct.pack("<HI", (tag << 6) | 63, len(payload)) + payload + raw[pos + length:]
            header_bytes = data[:4] + struct.pack("<I", len(rebuilt) + 8)
            return header_bytes + (zlib.compress(rebuilt) if data[:3] == b"CWS" else rebuilt)
        pos += length
    raise ValueError("The patched pieces were not inside one ABC tag")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated"
    for relative, pairs in (
        ("asset/MainLib.swf", [STAGE_CHECK, *name_pairs()]),
        ("Main.swf", name_pairs()),
    ):
        path = root / relative
        original = path.read_bytes()
        result = patch_swf(original, pairs)
        if args.apply and result != original:
            backup = path.with_name(path.stem + ".before-lunhui-six-paths.swf.bak")
            if not backup.exists():
                backup.write_bytes(original)
            temporary = path.with_suffix(".swf.tmp")
            temporary.write_bytes(result)
            temporary.replace(path)
        print(relative, "already patched" if result == original else "patched" if args.apply else "validated")
