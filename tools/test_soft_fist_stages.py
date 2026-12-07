"""The three 柔拳 stages after 空天: their numbers stay inside the agreed limits and ordinary monsters drop the matching scroll by level band."""
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG


def attributes_of(stage: int) -> dict[str, int]:
    return game.FakeFlashSession._cultivation_attributes_from_catalog("RouQuan", stage)


class SoftFistStageTests(unittest.TestCase):
    def test_eleven_stages_exist(self):
        self.assertEqual(CATALOG.cultivation_max_stage("RouQuan"), 11)

    def test_the_eleven_stages_add_up_to_800000_life(self):
        self.assertEqual(sum(attributes_of(stage)["maxhp"] for stage in range(1, 12)), 800_000)

    def test_sky_stage_is_back_on_its_original_numbers(self):
        sky = attributes_of(8)
        self.assertEqual((sky["maxhp"], sky["maxmp"], sky["atk"], sky["def"]), (16_000, 1_500, 6_000, 3_000))

    def test_new_stages_share_the_life_one_to_five_to_ten(self):
        shares = [attributes_of(stage)["maxhp"] for stage in (9, 10, 11)]
        self.assertEqual([share // shares[0] for share in shares], [1, 5, 10])

    def test_reflect_and_reduce_never_pass_twenty(self):
        top = max(max(attributes_of(stage)["damage_reflect"], attributes_of(stage)["damage_reduce"]) for stage in (9, 10, 11))
        self.assertEqual(top, 20)

    def test_scrolls_fill_a_stage_at_200_300_500(self):
        needs = [CATALOG.cultivation_progress_requirement("RouQuan", stage) for stage in (9, 10, 11)]
        self.assertEqual(needs, [200, 300, 500])

    def test_each_stage_is_raised_by_its_own_scroll(self):
        scrolls = [CATALOG.get_cultivation_stage("RouQuan", stage)["levelUp"]["itemId"] for stage in (9, 10, 11)]
        self.assertEqual(scrolls, [15_033_009, 15_033_010, 15_033_011])

    def test_a_monster_drops_the_scroll_of_its_level_band_at_six_percent(self):
        rows = {level: game.FakeFlashSession._soft_fist_band_rows(level) for level in (99, 110, 130, 180, 181)}
        picked = {level: [(row["itemId"], row["prob10000"]) for row in found] for level, found in rows.items()}
        self.assertEqual(picked, {99: [], 110: [(15_033_009, 600)], 130: [(15_033_010, 600)], 180: [(15_033_011, 600)], 181: []})


if __name__ == "__main__":
    unittest.main()
