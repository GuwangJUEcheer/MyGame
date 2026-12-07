"""Auto-sell's 强化星级≤ drop-down: bits 5-9 of the config flags carry the highest star it may sell (31 = no limit)."""
import unittest

import fake_flash_server as game

limit = game.FakeFlashSession._auto_sell_strength_limit
saved_limit = game.FakeFlashSession._saved_auto_sell_strength_limit
ENABLED = 1


class AutoSellStrengthTests(unittest.TestCase):
    def test_the_chosen_star_is_read_from_bits_five_to_nine(self):
        self.assertEqual([limit(ENABLED | (star << 5)) for star in (6, 10, 20, 31)], [6, 10, 20, 31])

    def test_an_older_window_without_the_drop_down_keeps_plus_seven_and_up(self):
        self.assertEqual(limit(ENABLED), 6)

    def test_an_older_window_with_its_sell_strengthened_box_ticked_sells_every_star(self):
        self.assertEqual(limit(ENABLED | 0x10), 31)

    def test_a_saved_config_from_before_the_drop_down_still_means_what_it_did(self):
        self.assertEqual((saved_limit({}), saved_limit({"autoSellStrengthened": True}), saved_limit({"autoSellMaxStrength": 12})), (6, 31, 12))


if __name__ == "__main__":
    unittest.main()
