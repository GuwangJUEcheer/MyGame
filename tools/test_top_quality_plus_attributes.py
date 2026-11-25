"""Purple pieces have five extra attributes and orange six; 超影 and above can hold them."""
import random
import unittest
from pathlib import Path

import fake_flash_server as game
from fake_flash_server import ORANGE_APTITUDE, PURPLE_APTITUDE

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
SUPER_SHADOW_STAGE = 10


class PlusAttributeCountTests(unittest.TestCase):
    def test_a_purple_drop_has_five_and_an_orange_one_six(self):
        rng = random.Random(1)
        self.assertEqual([game.equipment_plus_attribute_count(a, rng) for a in (PURPLE_APTITUDE, ORANGE_APTITUDE)], [5, 6])

    def test_a_four_attribute_super_shadow_piece_lacks_one_when_purple_and_two_when_orange(self):
        lacking = [game.missing_plus_attributes(a, SUPER_SHADOW_STAGE, 4) for a in (PURPLE_APTITUDE, ORANGE_APTITUDE)]
        self.assertEqual(lacking, [1, 2])

    def test_pieces_below_super_shadow_and_below_purple_lack_nothing(self):
        self.assertEqual([game.missing_plus_attributes(PURPLE_APTITUDE, 9, 4), game.missing_plus_attributes(3, SUPER_SHADOW_STAGE, 2)], [0, 0])


class SuperShadowRowsTests(unittest.TestCase):
    def test_every_part_of_stage_10_lists_at_least_six_candidates(self):
        catalog = game.GameDataCatalog(LIVE_DATA)
        plus = catalog.get_equipment_system_config('plus')[f'stage{SUPER_SHADOW_STAGE}']
        self.assertEqual({part: len(rows) for part, rows in plus.items() if len(rows) < 6}, {})


if __name__ == '__main__':
    unittest.main()
