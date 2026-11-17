"""Every tail beast's 融魂 is open, and the 通灵潜力符 can be used by the whole stack."""
from pathlib import Path
import unittest

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
POTENTIAL_CHARMS = (15_023_001, 15_023_002, 15_023_003, 15_023_004)


class SoulFusionAndPotentialUseAllTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)

    def test_all_nine_tail_beasts_are_open_for_soul_fusion(self):
        enabled = [self.catalog.get_pet_evolution_config(int(pet))['enable']
                   for pet in game.PetSoulFusionSelection.__members__.values()
                   for pet in [game.PetSoulFusionSelection(pet).target_pet_id()]]
        self.assertEqual(enabled, [1] * 9)

    def test_every_potential_charm_has_the_use_all_button(self):
        self.assertEqual([self.catalog.get_item_definition(item).use_all for item in POTENTIAL_CHARMS],
                         [True] * 4)


if __name__ == '__main__':
    unittest.main()
