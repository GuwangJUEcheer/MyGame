"""Each 晓 member of the 晓组织出没 event drops one 八门神符 on every kill (they are not world Bosses)."""
import unittest

import fake_flash_server as game


class AkatsukiTalismanDropTests(unittest.TestCase):
    def test_every_akatsuki_boss_drops_a_talisman_for_certain(self):
        lacking = [boss for boss in game.AKATSUKI_BOSS_LEVELS
                   if (game.EIGHT_GATES_TALISMAN_ID, 1, 10_000) not in game.BOSS_RANDOM_DROPS.get(boss, ())]
        self.assertEqual(lacking, [])

    def test_itachi_keeps_his_hammer_chance(self):
        self.assertIn((game.CONSECRATION_HAMMER_ID, 1, 1_000), game.BOSS_RANDOM_DROPS[2_100_152])


if __name__ == "__main__":
    unittest.main()
