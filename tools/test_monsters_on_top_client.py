"""The client draws every monster on the topmost layer (patch_monsters_on_top_client.py)."""
import struct
import unittest
import zlib
from pathlib import Path

import patch_bag_pages_client as bag
import patch_monsters_on_top_client as patch

MAIN_LIB = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset/MainLib.swf"
PUSH_TOP_LAYER = bytes([0x24, patch.TOP_LAYER])


def monster_layer_code(swf: bytes) -> bytes:
    raw = zlib.decompress(swf[8:]) if swf[:3] == b"CWS" else swf[8:]
    pos = (5 + (raw[0] >> 3) * 4 + 7) // 8 + 4
    while pos < len(raw):
        header = struct.unpack_from("<H", raw, pos)[0]
        pos += 2
        tag, length = header >> 6, header & 63
        if length == 63:
            length = struct.unpack_from("<I", raw, pos)[0]
            pos += 4
        payload = raw[pos:pos + length]
        if tag in (72, 82) and b"tikcLayer" in payload and b"bianyiOrBossEffect" in payload:
            abc = bag.Abc(payload[bag.abc_start(payload, tag):])
            return abc.code(abc.method_index("Monster", "tikcLayer"))
        pos += length
    raise AssertionError("no ABC with Monster")


class MonstersOnTopTests(unittest.TestCase):
    def test_patched_client_puts_a_monster_on_the_top_layer_not_its_foothold_layer(self):
        code = monster_layer_code(MAIN_LIB.read_bytes())
        self.assertIn(PUSH_TOP_LAYER, code)
        self.assertNotIn(patch.SUPER_CALL, code)

    def test_patch_is_refused_on_a_client_it_does_not_recognise(self):
        patched = patch.patch_swf(MAIN_LIB.read_bytes()) if patch.SUPER_CALL in monster_layer_code(MAIN_LIB.read_bytes()) else MAIN_LIB.read_bytes()
        with self.assertRaises(ValueError):
            patch.patch_swf(patched)


if __name__ == "__main__":
    unittest.main()
