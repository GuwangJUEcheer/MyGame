"""柔拳: the stage-up request may go past 空天, and its scrolls drop 5 times in 100 from ordinary monsters."""
import unittest

import fake_flash_server as game
from editor_runtime_config import BALANCE_DEFAULTS


class SoftFistTests(unittest.TestCase):
    def test_stages_go_past_the_old_cap_of_eight(self):
        self.assertGreater(game.GAME_DATA_CATALOG.cultivation_max_stage("RouQuan"), 8)

    def test_scroll_drop_rate_defaults_to_five_percent(self):
        self.assertEqual(BALANCE_DEFAULTS["monster_drops"]["rouquanBookRatePerMillion"], 50_000)

    def test_scroll_drop_rate_limit_allows_five_percent(self):
        self.assertGreaterEqual(game.NORMAL_RARE_DROP_RATE_LIMITS_PPM["rouquan"][1], 50_000)


if __name__ == "__main__":
    unittest.main()
