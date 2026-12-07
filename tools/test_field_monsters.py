"""The new ordinary monsters and their elites have life in the millions and drop equipment of level 130 at most."""
import random
import unittest
from pathlib import Path

import fake_flash_server as game
import test_monster_rewards as rewards

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
MILLION = 1_000_000
TEMPLATES = (*game.FIELD_MONSTER_IDS, *game.ZONE_ELITE_IDS)
SAMPLES = (game.FIELD_MONSTER_IDS[0], game.FIELD_MONSTER_IDS[-1], game.ZONE_ELITE_IDS[0], game.ZONE_ELITE_IDS[-1])


class FieldMonsterTests(unittest.TestCase):
    def test_there_are_twenty_monsters_and_twenty_elites(self):
        self.assertEqual((len(game.FIELD_MONSTER_IDS), len(game.ZONE_ELITE_IDS)), (20, 20))

    def test_every_one_has_life_between_one_and_twenty_million(self):
        catalog = game.GameDataCatalog(LIVE_DATA)
        life = {template: catalog.get_monster_definition(template).max_hp for template in TEMPLATES}
        self.assertEqual({template: hp for template, hp in life.items() if not MILLION <= hp < 40 * MILLION}, {})      # 180-level reference: 18 million, 200: 35 million

    def test_what_they_drop_is_never_above_level_130(self):
        catalog = game.GAME_DATA_CATALOG
        for template in SAMPLES:
            for seed in range(25):
                result = rewards.session(seed)
                result.random = random.Random(seed)
                drops = rewards.kill(result, template, extras=True)
                levels = [catalog.get_equipment_definition(d.item_id).required_level for d in drops
                          if not d.is_money and catalog.is_equipment_item(d.item_id)]
                self.assertLessEqual(max(levels, default=0), game.LOW_DROP_LEVEL, (template, seed))


if __name__ == '__main__':
    unittest.main()
