"""A critical or evasion stat is linear up to 50% and then keeps adding, more slowly, without reaching 100%."""
import unittest

import fake_flash_server as game


class CombatRateTests(unittest.TestCase):
    def test_below_the_old_cap_nothing_changed(self):
        self.assertEqual([game.combat_rate(value) for value in (0, 100, 300, 500)], [0.0, 0.1, 0.3, 0.5])

    def test_above_it_every_point_still_counts_but_less(self):
        rates = [game.combat_rate(value) for value in (500, 1_000, 2_500, 10_000, 100_000)]
        gains = [after - before for before, after in zip(rates, rates[1:])]
        self.assertEqual((rates == sorted(rates), all(rate < 1 for rate in rates), round(rates[1], 2), round(rates[2], 2)), (True, True, 0.75, 0.9))
        self.assertTrue(gains[0] > gains[1] > gains[2] > gains[3] > 0)

    def test_the_two_parts_meet_without_a_step(self):
        self.assertAlmostEqual(game.combat_rate(500), game.combat_rate(500.001), places=5)

    def test_a_negative_stat_is_nothing(self):
        self.assertEqual(game.combat_rate(-50), 0.0)


if __name__ == "__main__":
    unittest.main()
