"""Walk speed sources after the rebalance: 百鬼夜行 100, 蹑影追风 200 at level 20, and the whole 柔拳 adds 100."""
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG


class WalkSpeedRebalanceTests(unittest.TestCase):
    def test_a_level_20_bai_gui_ye_xing_adds_a_hundred(self):
        self.assertEqual(CATALOG.spirit_attribute_values(503, 20)['wlkspeed'], 100)

    def test_a_level_20_shadow_chaser_adds_two_hundred(self):
        self.assertEqual(CATALOG.spirit_attribute_values(703, 20)['wlkspeed'], 200)

    def test_the_whole_soft_fist_adds_a_hundred(self):
        stages = (game.FakeFlashSession._cultivation_attributes_from_catalog('RouQuan', stage).get('wlkspeed', 0) for stage in range(1, 12))
        self.assertEqual(sum(stages), 100)


if __name__ == '__main__':
    unittest.main()
