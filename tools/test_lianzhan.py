"""连斩 counts kills of monsters at or above the player's level; only monsters far below it stop counting."""
from types import SimpleNamespace
import unittest

import fake_flash_server as game


def counts(player_level, monster_level):
    player = SimpleNamespace(character=SimpleNamespace(level=player_level),
                             LIANZHAN_LEVEL_RANGE=game.FakeFlashSession.LIANZHAN_LEVEL_RANGE)
    return game.FakeFlashSession._counts_for_lianzhan(player, monster_level)


class LianzhanLevelTests(unittest.TestCase):
    def test_a_monster_far_above_the_player_counts(self):
        self.assertEqual([counts(100, level) for level in (100, 115, 116, 170, 300)], [True] * 5)

    def test_a_monster_within_fifteen_levels_below_counts(self):
        self.assertEqual([counts(100, level) for level in (99, 90, 85)], [True] * 3)

    def test_a_monster_more_than_fifteen_levels_below_does_not_count(self):
        self.assertEqual([counts(100, level) for level in (84, 50, 1)], [False] * 3)


if __name__ == '__main__':
    unittest.main()
