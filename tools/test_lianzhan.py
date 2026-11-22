"""连斩 counts kills of monsters at or above the player's level, and any monster of level 80 or more."""
from types import SimpleNamespace
import unittest

import fake_flash_server as game
import test_monster_rewards as rewards

EDO_TENSEI_COPY_ID = 4
EDO_BOSS = 5_600_262
CARD_POOL = set(game.GAME_DATA_CATALOG.collection_card_candidates())


def counts(player_level, monster_level):
    player = SimpleNamespace(character=SimpleNamespace(level=player_level),
                             LIANZHAN_ALWAYS_COUNTS_FROM_LEVEL=game.FakeFlashSession.LIANZHAN_ALWAYS_COUNTS_FROM_LEVEL)
    return game.FakeFlashSession._counts_for_lianzhan(player, monster_level)


class LianzhanTests(unittest.TestCase):
    def test_a_monster_at_or_above_the_player_counts(self):
        self.assertEqual([counts(100, level) for level in (100, 101, 170, 300)], [True] * 4)

    def test_a_monster_of_level_80_or_more_counts_even_below_the_player(self):
        self.assertEqual([counts(150, level) for level in (80, 99, 149)], [True] * 3)

    def test_a_weaker_monster_below_level_80_does_not_count(self):
        self.assertEqual([counts(150, level) for level in (79, 50, 1)] + [counts(60, 59)], [False] * 4)


class EdoTenseiBossCardTests(unittest.TestCase):
    def cards_dropped(self, copy_id):
        result = rewards.session(3)
        result.active_copy_id = copy_id
        drops = rewards.kill(result, EDO_BOSS, extras=True)
        return [drop for drop in drops if drop.item_id in CARD_POOL]

    def test_each_boss_of_the_edo_tensei_copy_drops_30_different_album_cards(self):
        cards = self.cards_dropped(EDO_TENSEI_COPY_ID)
        self.assertEqual((len(cards), len({card.item_id for card in cards})), (30, 30))

    def test_the_other_copies_do_not_drop_them(self):
        self.assertEqual(len(self.cards_dropped(3)), 0)


if __name__ == '__main__':
    unittest.main()
