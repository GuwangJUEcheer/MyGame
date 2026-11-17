"""Stop the client's own damage roll from overflowing a 32-bit int.

Client.applyClientPveAttack keeps the hit in an `int` local (register 12). A big attack value
times the skill percent, then times 2 on a critical, can pass 2**31 and wrap negative/small,
after which the client reports the monster as dead or hit for 0. Both assignments are changed
from `convert_i` to `convert_d` (same length), so the intermediate result stays a Number; the
final `Math.min(clientCombatHp, damage)` still converts back to an int that fits.

Run with --apply to update asset/MainLib.swf (a one-time .bak copy is kept). Every pattern must
match exactly once or the script stops without writing.
"""
from pathlib import Path
import argparse
import re
import struct
import zlib

CONVERT_I, CONVERT_D = 0x73, 0x75
# getlocal 7; multiply; pushbyte 100; divide; Math.round(1); Math.max(2); convert_i; setlocal 12
DAMAGE_ROLL = re.compile(rb"\x62\x07\xa2\x24\x64\xa3\x46[\x00-\xff]{1,3}\x01\x46[\x00-\xff]{1,3}\x02(\x73)\x63\x0c")
# getlocal 12; pushbyte 2; multiply; convert_i; setlocal 12   (critical doubles the hit)
CRITICAL_DOUBLE = re.compile(rb"\x62\x0c\x24\x02\xa2(\x73)\x63\x0c")
PATTERNS = (DAMAGE_ROLL, CRITICAL_DOUBLE)


def patch_abc(raw: bytearray) -> int:
    """Rewrite the matched convert_i bytes in place; return how many were changed."""
    changed = 0
    for pattern in PATTERNS:
        matches = list(pattern.finditer(raw))
        if len(matches) != 1:
            raise ValueError(f"expected exactly one match, found {len(matches)}")
        raw[matches[0].start(1)] = CONVERT_D
        changed += 1
    return changed


def already_patched(raw: bytes) -> bool:
    return not any(pattern.search(raw) for pattern in PATTERNS)


def patch_swf(data: bytes) -> bytes:
    if data[:3] != b"CWS":
        raise ValueError("expected a zlib-compressed SWF")
    raw = bytearray(zlib.decompress(data[8:]))
    if struct.unpack_from("<I", data, 4)[0] != len(raw) + 8:
        raise ValueError("invalid SWF length")
    if already_patched(raw):
        return data
    patch_abc(raw)
    return data[:8] + zlib.compress(bytes(raw))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    path = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset/MainLib.swf"
    original = path.read_bytes()
    result = patch_swf(original)
    if args.apply and result != original:
        backup = path.with_name("MainLib.before-damage-number.swf.bak")
        if not backup.exists():
            backup.write_bytes(original)
        temporary = path.with_suffix(".swf.tmp")
        temporary.write_bytes(result)
        temporary.replace(path)
    print("already patched" if result == original else "patched" if args.apply else "patch validated; use --apply to write")
