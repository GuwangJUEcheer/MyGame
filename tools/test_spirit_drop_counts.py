"""Monsters that drop 精魄 give 1-5 of them at a time."""
from unittest.mock import patch
import random
import unittest

import fake_flash_server as game
import test_monster_rewards as rewards

SPIRIT = 15_022_009
ROCK_MONSTER = 1_000_049            # 岩甲土蛊, whose special table drops four kinds of spirit


class SpiritRowTests(unittest.TestCase):
    def counts(self, row, rolls=400):
        session = rewards.session(1)
        session.random = random.Random(7)
        return [session._roll_row_count(row) for _ in range(rolls)]

    def test_a_spirit_row_of_one_gives_one_to_five_and_every_number_comes(self):
        counts = self.counts({'itemId': SPIRIT, 'count': 1})
        self.assertEqual((min(counts), max(counts), set(counts)), (1, 5, {1, 2, 3, 4, 5}))

    def test_every_kind_of_spirit_counts(self):
        for item_id in game.SPIRIT_DROP_ITEM_IDS:
            self.assertGreater(max(self.counts({'itemId': item_id, 'count': 1}, 100)), 1, item_id)

    def test_a_spirit_row_that_names_a_bigger_amount_keeps_it(self):
        self.assertEqual(set(self.counts({'itemId': SPIRIT, 'count': 20}, 50)), {20})

    def test_a_row_with_its_own_range_keeps_that_range(self):
        counts = self.counts({'itemId': SPIRIT, 'count': 1, 'minCount': 7, 'maxCount': 9})
        self.assertEqual(set(counts), {7, 8, 9})

    def test_other_items_stay_at_their_count(self):
        self.assertEqual(set(self.counts({'itemId': 16_000_016, 'count': 1}, 100)), {1})


class RareDropTests(unittest.TestCase):
    def rolls(self, template, level, spirit_forced=True, count=1500):
        session = rewards.session(1)
        session.random = random.Random(11)
        config = dict(game.GAME_DATA_CATALOG._balance_monster_drops())
        if spirit_forced:
            config['spiritRatePerMillion'] = 200_000          # the highest rate allowed: one roll in five
        with patch.object(game.GAME_DATA_CATALOG, '_balance_monster_drops', return_value=config):
            ladder = [session._roll_monster_item_drop(template, level, False) for _ in range(count)]
            apart = [roll for _ in range(count) for roll in session._roll_card_and_spirit_drops(template, level)]
            return ladder + apart

    def test_the_ordinary_rare_spirit_drop_gives_one_to_five(self):
        spirits = [roll for roll in self.rolls(ROCK_MONSTER, 100) if roll is not None and roll[0] in game.SPIRIT_DROP_ITEM_IDS]
        quantities = [roll[2] for roll in spirits]
        self.assertGreater(len(spirits), 50)
        self.assertEqual((min(quantities), max(quantities), set(quantities)), (1, 5, {1, 2, 3, 4, 5}))

    def test_other_rare_drops_stay_single(self):
        others = [roll for roll in self.rolls(ROCK_MONSTER, 100, spirit_forced=False)
                  if roll is not None and roll[0] not in game.SPIRIT_DROP_ITEM_IDS and not game.GAME_DATA_CATALOG.is_equipment_item(roll[0])]
        self.assertTrue(others)
        self.assertEqual({roll[2] for roll in others}, {1})


if __name__ == '__main__':
    unittest.main()
