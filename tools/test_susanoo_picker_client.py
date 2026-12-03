"""The 写轮眼 window has a "写轮眼设置" button that opens the 须佐 form picker (patch_susanoo_picker_client.py)."""
import struct
import unittest
import zlib
from pathlib import Path

import patch_bag_pages_client as bag
import patch_susanoo_picker_client as patch

MAIN_LIB = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset/MainLib.swf"


def tongshu_window(swf: bytes):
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
            return tag, payload
        pos += length
    raise AssertionError("no ABC with TongshuWindow")


class SusanooPickerClientTests(unittest.TestCase):
    def test_the_window_builds_a_settings_button_and_names_it(self):
        _, payload = tongshu_window(MAIN_LIB.read_bytes())
        self.assertIn(patch.PICKER_LABEL.encode(), payload)
        self.assertIn(patch.PICKER_NAME.encode(), payload)

    def test_clicking_it_asks_the_server_for_the_picker_before_any_stage_is_switched(self):
        tag, payload = tongshu_window(MAIN_LIB.read_bytes())
        abc = bag.Abc(payload[bag.abc_start(payload, tag):])
        code = abc.code(abc.method_index("TongshuWindow", "onClickBtn"))
        names = [abc.name(i.operands[0]) for i in bag.decode(code) if i.opcode in (0x66, 0x61, 0x4F)]
        self.assertEqual(names[:7], ["target", "name", "effectSwitchPendingPopup", "client", "requestEffectSwitch", "target", "setTab"])

    def test_the_susanoo_stage_buttons_have_names_that_fit(self):
        _, payload = tongshu_window(MAIN_LIB.read_bytes())
        for short in patch.SHORT_LABELS.values():
            self.assertIn(short.encode(), payload)

    def test_the_form_menu_is_as_wide_as_its_longest_label(self):
        tag, payload = tongshu_window(MAIN_LIB.read_bytes())
        abc = bag.Abc(payload[bag.abc_start(payload, tag):])
        code = abc.code(abc.method_index("CharactorInfoPane", "showEffectPickerWithOptions"))
        pushed = [i.operands[0] for i in bag.decode(code) if i.opcode == patch.PUSHBYTE]
        self.assertNotIn(patch.MENU_WIDTH_ARGUMENT, pushed)

    def test_the_patch_is_refused_once_applied(self):
        with self.assertRaises(ValueError):
            patch.patch_swf(MAIN_LIB.read_bytes())


if __name__ == "__main__":
    unittest.main()
