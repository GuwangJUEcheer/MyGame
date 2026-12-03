"""Clicking a 须佐 stage button in the 写轮眼 window opens the form picker (patch_susanoo_picker_client.py)."""
import struct
import unittest
import zlib
from pathlib import Path

import patch_bag_pages_client as bag
import patch_susanoo_picker_client as patch

MAIN_LIB = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset/MainLib.swf"


def click_handler_names(swf: bytes) -> list[str]:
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
        if tag in (72, 82) and b"onClickBtn" in payload and b"TongshuWindow" in payload:
            abc = bag.Abc(payload[bag.abc_start(payload, tag):])
            code = abc.code(abc.method_index("TongshuWindow", "onClickBtn"))
            return [abc.name(i.operands[0]) for i in bag.decode(code) if i.opcode in (0x60, 0x61, 0x66, 0x4F)]
        pos += length
    raise AssertionError("no ABC with TongshuWindow")


class SusanooPickerClientTests(unittest.TestCase):
    def test_clicking_a_susanoo_stage_button_asks_the_server_for_the_picker(self):
        names = click_handler_names(MAIN_LIB.read_bytes())
        self.assertEqual(names[-4:], ["effectSwitchPendingPopup", "API", "client", "requestEffectSwitch"])

    def test_the_patch_is_refused_once_applied(self):
        with self.assertRaises(ValueError):
            patch.patch_swf(MAIN_LIB.read_bytes())


if __name__ == "__main__":
    unittest.main()
