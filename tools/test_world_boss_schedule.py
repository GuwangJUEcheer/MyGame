"""The 世界BOSS 宇智波斑 comes at 8, 12, 15, 18 and 21 o'clock and never attacks a player below level 30."""
from types import SimpleNamespace
import unittest

import fake_flash_server as game


def player_of_level(level):
    return SimpleNamespace(character=SimpleNamespace(level=level))


class WorldBossScheduleTests(unittest.TestCase):
    def test_madara_spares_exactly_the_players_below_level_30(self):
        players = {1: player_of_level(1), 2: player_of_level(29), 3: player_of_level(30), 4: player_of_level(150)}
        self.assertEqual(game.players_below_madara_level(players), {1, 2})

    def test_madara_comes_five_times_a_day_on_the_hour(self):
        self.assertEqual(game.FakeFlashSession.WORLD_BOSS_SCHEDULE_TIMES, ((8, 0), (12, 0), (15, 0), (18, 0), (21, 0)))


if __name__ == '__main__':
    unittest.main()
