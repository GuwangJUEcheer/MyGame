"""The 忍术 window lists the ninjutsu the server added, eight to a page (patch_new_jutsu_window_client.py)."""
import unittest
import zlib
from pathlib import Path

import patch_new_jutsu_window_client as patch

MAIN_LIB = Path(__file__).resolve().parents[1] / "www/act_web_nya_208_isolated/asset/MainLib.swf"


def swf_body() -> bytes:
    data = MAIN_LIB.read_bytes()
    return zlib.decompress(data[8:]) if data[:3] == b"CWS" else data[8:]


class NewJutsuWindowTests(unittest.TestCase):
    def test_the_window_pages_through_the_added_jutsu(self):
        body = swf_body()
        for name in ("EXTRA_IDS", "onNextPage", "onPrevPage", "上一页".encode()):
            self.assertIn(name if isinstance(name, bytes) else name.encode(), body)

    def test_every_skill_with_a_book_that_the_client_does_not_know_gets_a_cell(self):
        ids = patch.extra_skill_ids()
        self.assertEqual((len(ids), 9_503 in ids, 9_301 in ids, 9_451 in ids, 9_029 in ids), (39, True, True, True, False))

    def test_the_patch_applies_to_the_original_and_not_twice_over_itself(self):
        backup = MAIN_LIB.with_name("MainLib.before-new-jutsu-window.swf.bak")
        self.assertTrue(backup.exists())
        self.assertNotEqual(backup.read_bytes(), MAIN_LIB.read_bytes())
