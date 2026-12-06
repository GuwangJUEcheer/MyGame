"""通灵潜力符 are capped per pet by its stage (counted in big ones) and raised 1000 at a time by 潜力扩容符."""
import unittest

import fake_flash_server as game

cap = game.potential_talisman_cap_points
BIG = game.POTENTIAL_BIG_TALISMAN_POINTS


class PotentialTalismanCapTests(unittest.TestCase):
    def test_cap_per_stage_in_big_talismans(self):
        self.assertEqual([cap(stage, 0) // BIG for stage in (7, 8, 9, 10, 11)], [1000, 1000, 1500, 2000, 3000])

    def test_each_expansion_adds_a_thousand_big_talismans(self):
        self.assertEqual(cap(8, 2) // BIG, 3000)

    def test_expansion_talisman_is_an_item_sold_for_ten_thousand_yuanbao(self):
        definition = game.GAME_DATA_CATALOG.get_item_definition(game.POTENTIAL_EXPANSION_TALISMAN_ID)
        self.assertEqual(game.cash_shop_default_price(definition, 6), 10_000)


if __name__ == "__main__":
    unittest.main()
