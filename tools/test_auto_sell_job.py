"""Auto-sell's 职业 filter: the window sends a drop-down index (0 any, 1 火, 2 水, 3 雷, 4 风), not a bit mask."""
import unittest

import fake_flash_server as game

matches = game.FakeFlashSession._auto_sell_job_matches
JOBS = {"火": 100, "水": 200, "雷": 300, "风": 400}


class AutoSellJobTests(unittest.TestCase):
    def test_each_job_choice_keeps_only_its_own_equipment(self):
        for index, job in enumerate(JOBS.values(), start=1):
            self.assertEqual([matches(other, index) for other in JOBS.values()],
                             [other == job for other in JOBS.values()])

    def test_any_job_choice_keeps_every_job(self):
        self.assertEqual([matches(job, 0) for job in JOBS.values()], [True] * 4)

    def test_equipment_for_every_job_is_always_a_match(self):
        self.assertEqual([matches(0, index) for index in range(5)], [True] * 5)


if __name__ == "__main__":
    unittest.main()
