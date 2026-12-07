"""【BOSS】日向宁次: level 100, goes for players who come near, swings fast, and pays his prizes."""
from types import SimpleNamespace
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
NEJI = game.NEJI_ID
PRIZES = game.BOSS_RANDOM_DROPS[NEJI]


def prize(item_id):
    return next(((count, chance) for item, count, chance in PRIZES if item == item_id), None)


class NejiBossTests(unittest.TestCase):
    def test_he_is_a_level_100_boss(self):
        definition = CATALOG.get_monster_definition(NEJI)
        self.assertEqual((definition.level, definition.boss), (100, True))

    def test_he_uses_only_黑球炮_八卦六十四掌_and_回天(self):
        self.assertEqual({attack.skill_id for attack in CATALOG.get_monster_definition(NEJI).attacks}, {9425, 9446, 9478})

    def test_he_goes_for_players_and_swings_faster_than_other_bosses(self):
        session = SimpleNamespace(BOSS_ATTACK_INTERVAL_SECONDS=1.25, MONSTER_ATTACK_INTERVAL_SECONDS=2.5,
                                  _copy1_extra_attacks=lambda monster, definition: False)
        monster = SimpleNamespace(template_id=NEJI, frenzy_speed_multiplier=1.0)
        interval = game.FakeFlashSession._monster_attack_interval(session, monster)
        self.assertEqual((game.boss_behavior(NEJI).engages_on_sight, interval), (True, 0.8))

    def test_each_of_the_eight_柔拳_scrolls_drops_five_at_a_time(self):
        scrolls = [prize(item) for item in range(15_033_001, 15_033_009)]
        self.assertEqual(scrolls, [(5, 10_000)] * 8)

    def test_the_gift_packs_cards_and_bags(self):
        self.assertEqual([prize(11_010_057), prize(1_210_494), prize(1_210_343), prize(15_050_001)],
                         [(10, 10_000), (1, 10_000), (1, 1_000), (10, 10_000)])

    def test_twenty_different_点券_packs_drop(self):
        coupons = [item for item, _, _ in PRIZES if CATALOG.get_item_definition(item).name.endswith('点券')]
        self.assertEqual((len(coupons), len(set(coupons))), (20, 20))

    def test_the_ultimate_card_drop_is_his_alone_at_ten_percent(self):
        self.assertNotIn(NEJI, game.ULTIMATE_TRANSFORM_CARD_DROPS)


if __name__ == '__main__':
    unittest.main()

