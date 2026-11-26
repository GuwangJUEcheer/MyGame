"""Drop rates: ordinary monsters drop a card one time in four and may drop a 精魄 with it; 四战 bosses give a transform card 1%."""
import contextlib
import io
import random
import unittest

import fake_flash_server as game
import test_monster_rewards as rewards

CATALOG = game.GAME_DATA_CATALOG
ORDINARY_MONSTER = 1_000_016          # 卡多的暴民: it has an album card and a 精魄 of its own
KILLS = 400
TRANSFORM_CARDS = range(1_210_000, 1_220_000)


def kills_of(template_id):
    for seed in range(KILLS):
        result = rewards.session(seed)
        result.random = random.Random(seed)
        yield rewards.kill(result, template_id)


class OrdinaryMonsterTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cards = set(CATALOG.collection_card_candidates())
        spirits = set(game.SPIRIT_DROP_ITEM_IDS)
        cls.outcomes = [(any(d.item_id in cards for d in drops), any(d.item_id in spirits for d in drops)) for drops in kills_of(ORDINARY_MONSTER)]

    def test_a_card_drops_about_one_kill_in_four(self):
        share = sum(card for card, _ in self.outcomes) / KILLS
        self.assertTrue(0.18 <= share <= 0.32, share)

    def test_a_card_and_a_spirit_can_drop_from_the_same_kill(self):
        self.assertTrue(any(card and spirit for card, spirit in self.outcomes))


class BossTransformCardTests(unittest.TestCase):
    def test_every_transform_card_of_a_four_war_boss_drops_one_time_in_a_hundred(self):
        chances = {chance for rows in game.FIVE_KAGE_THEMED_PRIZES.values() for item_id, _, chance in rows if item_id in TRANSFORM_CARDS}
        self.assertEqual(chances, {100})

    def test_a_frenzied_bosss_own_card_is_not_a_sure_thing(self):
        self.assertLess(game.FRENZY_TRANSFORM_CARD_PER_10K, 10_000)


class MadaraTests(unittest.TestCase):
    def test_he_drops_thirty_five_of_his_will_every_time(self):
        rows = rewards.session(1)._madara_bonus_rows()
        will = [row for row in rows if row['itemId'] == 16_000_106]
        self.assertEqual([(row['count'], row['prob10000']) for row in will], [(35, 10_000)])


if __name__ == '__main__':
    unittest.main()
