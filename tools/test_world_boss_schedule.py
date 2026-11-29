"""The 世界BOSS 宇智波斑 comes at 8, 12, 15, 18 and 21 o'clock."""
import unittest

import fake_flash_server as game


class WorldBossScheduleTests(unittest.TestCase):
    def test_madara_comes_five_times_a_day_on_the_hour(self):
        self.assertEqual(game.FakeFlashSession.WORLD_BOSS_SCHEDULE_TIMES, ((8, 0), (12, 0), (15, 0), (18, 0), (21, 0)))


if __name__ == '__main__':
    unittest.main()
