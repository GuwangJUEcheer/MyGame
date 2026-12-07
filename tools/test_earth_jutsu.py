"""The six 土遁 jutsu (9523-9528): named, with their earth element, their damage, their pictures, and on the Tsuchikage who use them."""
from pathlib import Path
import sys
import unittest

import fake_flash_server as game

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import add_earth_jutsu as earth  # noqa: E402

CATALOG = game.GAME_DATA_CATALOG
SKILL_DIR = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/swf/Skill'
IDS = {jutsu.stem: earth.EFFECTS[jutsu.stem][0] for jutsu in earth.EARTH}


class EarthJutsuTests(unittest.TestCase):
    def test_each_jutsu_has_its_name_effect_element_and_pictures(self):
        wrong = [stem for jutsu in earth.EARTH for stem in [jutsu.stem]
                 if (CATALOG.skill_names.get(IDS[stem]), CATALOG.get_skill_definition(IDS[stem]).effect_type,
                     game.FakeFlashSession._attack_element(IDS[stem]),
                     (SKILL_DIR / f'Skill_000_skill_{IDS[stem]:07d}_hit_0.swf').exists())
                 != (earth.EFFECTS[stem][1], jutsu.debuff[0], 'earth', True)]
        self.assertEqual(wrong, [])

    def test_the_rock_rain_and_earth_dragon_hit_hardest_and_the_prison_least(self):
        damage = {stem: CATALOG.get_skill_definition(skill_id).damage_percent(1) for stem, skill_id in IDS.items()}
        self.assertEqual((damage['rock-rain'], damage['earth-dragon'], damage['earth-prison']), (200, 190, 120))

    def test_the_tsuchikage_and_kakuzu_have_their_earth_jutsu(self):
        lacking = [template for template, stems in earth.OWNERS.items()
                   if not {IDS[stem] for stem in stems} <= {attack.skill_id for attack in CATALOG.get_monster_definition(template).attacks}]
        self.assertEqual(lacking, [])

    def test_earth_beats_water_and_loses_to_thunder_and_wood(self):
        factor = game.FakeFlashSession._element_damage_factor
        self.assertEqual((factor('earth', 1, 'water'), factor('thunder', 1, 'earth'), factor('wood', 1, 'earth'), factor('earth', 1, 'thunder')),
                         (1.3, 1.3, 1.3, 0.7))


if __name__ == '__main__':
    unittest.main()
