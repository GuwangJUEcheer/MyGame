"""Add a purple option to the client's one-click equipment sale window (QuickSaleWindow).

The window's quality combo is built from the SHOP_QUICKSALE_COLORARR resource string and
mapped to aptitude numbers through the `_colorArr` array its instance initializer builds
([1, 2, 3]). Both are extended by one entry: the label "紫品及以下" and the value 4.
The server already honours any maximum aptitude the client sends.

Run with --apply to update asset/MainLib.swf; the original is kept once as a .bak file.
Every replaced byte sequence must be present exactly once or the script fails closed.
"""
from pathlib import Path
import argparse
import struct
import zlib

OLD_INIT = bytes.fromhex(
    "d030d024142428243c245024642478560661ffe402d024012402240356036180e502"
    "d0240324042405240656046186e502d0259a0325ac0226490347"
)
NEW_INIT = OLD_INIT.replace(
    bytes.fromhex("d024012402240356036180e502"),
    bytes.fromhex("d02401240224032404560461 80e502".replace(" ", "")),
    1,
)
assert len(NEW_INIT) == len(OLD_INIT) + 2

COLOR_LABELS = (
    ("白品及以下,绿品及以下,蓝品及以下", "白品及以下,绿品及以下,蓝品及以下,紫品及以下"),
    ("白品及以下,綠品及以下,藍品及以下", "白品及以下,綠品及以下,藍品及以下,紫品及以下"),
)


def encode_u30(value: int) -> bytes:
    result = bytearray()
    while value > 127:
        result.append((value & 127) | 128)
        value >>= 7
    return bytes(result) + bytes([value])


def replacements(include_init: bool = True) -> list[tuple[bytes, bytes]]:
    pairs = []
    if include_init:
        pairs.append((encode_u30(len(OLD_INIT)) + OLD_INIT, encode_u30(len(NEW_INIT)) + NEW_INIT))
    for old, new in COLOR_LABELS:
        old_bytes, new_bytes = old.encode("utf-8"), new.encode("utf-8")
        pairs.append(
            (encode_u30(len(old_bytes)) + old_bytes, encode_u30(len(new_bytes)) + new_bytes)
        )
    return pairs


def patch_swf(data: bytes, include_init: bool = True) -> bytes:
    if data[:3] not in (b"FWS", b"CWS"):
        raise ValueError("Unsupported SWF compression")
    raw = zlib.decompress(data[8:]) if data[:3] == b"CWS" else data[8:]
    if struct.unpack_from("<I", data, 4)[0] != len(raw) + 8:
        raise ValueError("Invalid SWF length")
    pairs = replacements(include_init)
    if all(raw.count(new) == 1 and old not in raw for old, new in pairs):
        return data
    if any(raw.count(old) != 1 for old, _ in pairs):
        raise ValueError("Expected every original byte sequence exactly once")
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
        if tag in (72, 82) and all(old in payload for old, _ in pairs):
            for old, new in pairs:
                payload = payload.replace(old, new, 1)
            tag_header = struct.pack("<HI", (tag << 6) | 63, len(payload))
            raw = raw[:start] + tag_header + payload + raw[pos + length:]
            header = data[:4] + struct.pack("<I", len(raw) + 8)
            return header + (zlib.compress(raw) if data[:3] == b"CWS" else raw)
        pos += length
    raise ValueError("The QuickSaleWindow pieces were not inside one ABC tag")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated"
    # MainLib holds the window code; Main.swf holds the resource table that supplies the labels.
    for relative, include_init in (("asset/MainLib.swf", True), ("Main.swf", False)):
        path = root / relative
        original = path.read_bytes()
        result = patch_swf(original, include_init)
        if args.apply and result != original:
            backup = path.with_name(path.stem + ".before-quick-sale-purple.swf.bak")
            if not backup.exists():
                backup.write_bytes(original)
            temporary = path.with_suffix(".swf.tmp")
            temporary.write_bytes(result)
            temporary.replace(path)
        status = "already patched" if result == original else "patched" if args.apply else "validated"
        print(relative, status)
