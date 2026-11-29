"""写轮眼 stages 1-14 take a hundredth of the 精魄 they once did; the 15th stage keeps its own bar."""
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
ORIGINAL_BARS = [20_000 + 5_000 * index for index in range(13)] + [50_000]
MASTERY_BAR = 100_000


def bars() -> list[int]:
    return [CATALOG.cultivation_progress_requirement("XieLunYan", stage) for stage in range(1, 16)]


class EyeSpiritBarTests(unittest.TestCase):
    def test_stages_one_to_fourteen_take_a_hundredth_of_the_original_spirits(self):
        self.assertEqual(bars()[:14], [bar // 100 for bar in ORIGINAL_BARS])

    def test_the_mastery_stage_keeps_its_own_bar(self):
        self.assertEqual(bars()[14], MASTERY_BAR)

    def test_the_first_stage_asks_for_two_hundred_rebel_ninja_spirits(self):
        self.assertEqual(bars()[0], 200)


if __name__ == "__main__":
    unittest.main()
