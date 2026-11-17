"""Stop the client from killing a monster on its own say-so.

Client.applyClientPveAttack rolls the hit itself and, when its own HP bookkeeping says the monster
is dead, starts the death locally (beginPendingMonsterDeath). If the server disagrees (a miss it
rolled itself, a different HP total, a crit that overflowed) the monster vanishes on the client
while it is still alive on the server - no kill, no drops, a ghost Boss.

The server already kills the monster and sends KILL_MONSTER when the client's claim says it died,
and the client already starts the death on that packet. So the local call is skipped by flipping
the guarding `iffalse` to `iftrue` (same length): the client keeps showing the monster until the
server confirms.

Run with --apply to update asset/MainLib.swf (a one-time .bak copy is kept). The byte pattern must
match exactly once or nothing is written.
"""
from pathlib import Path
import argparse
import re
import struct
import zlib

IFFALSE, IFTRUE = 0x12, 0x11
# getlocal3; getproperty isDie; not; iffalse ->; getlex API; getproperty world;
# getproperty monsterHandler; getlocal2; getproperty mobId; callpropvoid beginPendingMonsterDeath, 1
SELF_KILL_GUARD = re.compile(
    rb"\xd3\x66[\x00-\xff]{1,3}\x96(\x12)[\x00-\xff]{3}\x60[\x00-\xff]{1,3}\x66[\x00-\xff]{1,3}"
    rb"\x66[\x00-\xff]{1,3}\xd2\x66[\x00-\xff]{1,3}\x4f[\x00-\xff]{1,3}\x01",
    re.S,
)
PATCHED_GUARD = re.compile(SELF_KILL_GUARD.pattern.replace(rb"(\x12)", rb"(\x11)"), re.S)


def patch_swf(data: bytes) -> bytes:
    if data[:3] != b"CWS":
        raise ValueError("expected a zlib-compressed SWF")
    raw = bytearray(zlib.decompress(data[8:]))
    if struct.unpack_from("<I", data, 4)[0] != len(raw) + 8:
        raise ValueError("invalid SWF length")
    if len(list(PATCHED_GUARD.finditer(bytes(raw)))) == 1 and not SELF_KILL_GUARD.search(bytes(raw)):
        return data
    matches = list(SELF_KILL_GUARD.finditer(bytes(raw)))
    if len(matches) != 1:
        raise ValueError(f"expected exactly one match, found {len(matches)}")
    raw[matches[0].start(1)] = IFTRUE
    return data[:8] + zlib.compress(bytes(raw))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    path = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset/MainLib.swf"
    original = path.read_bytes()
    result = patch_swf(original)
    if args.apply and result != original:
        backup = path.with_name("MainLib.before-server-kills.swf.bak")
        if not backup.exists():
            backup.write_bytes(original)
        temporary = path.with_suffix(".swf.tmp")
        temporary.write_bytes(result)
        temporary.replace(path)
    print("already patched" if result == original else "patched" if args.apply else "patch validated; use --apply to write")
