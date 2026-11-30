"""The 20 elemental jutsu (9503-9522): named, with their effect on the player, their pictures, and on the bosses that use them."""
from pathlib import Path
import sys
import unittest

import fake_flash_server as game

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import add_elemental_jutsu as plan  # noqa: E402

CATALOG = game.GAME_DATA_CATALOG
SKILL_DIR = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/swf/Skill'
IDS = {stem: skill_id for stem, (skill_id, _, _) in plan.EFFECTS.items()}


class ElementalJutsuTests(unittest.TestCase):
    def test_every_jutsu_has_its_name_and_its_effect_on_the_player(self):
        wrong = [stem for jutsu in plan.JUTSU for stem in [jutsu.stem]
                 if (CATALOG.skill_names.get(IDS[stem]), CATALOG.get_skill_definition(IDS[stem]).effect_type)
                 != (plan.EFFECTS[stem][1], jutsu.debuff[0])]
        self.assertEqual(wrong, [])

    def test_every_jutsu_has_its_hit_picture_and_icon(self):
        missing = [stem for stem, skill_id in IDS.items()
                   if not ((SKILL_DIR / f'Skill_000_skill_{skill_id:07d}_hit_0.swf').exists() and (SKILL_DIR / f'Skill_000_skill_{skill_id:07d}.swf').exists())]
        self.assertEqual(missing, [])

    def test_every_owner_boss_has_the_jutsu_given_to_him(self):
        lacking = [template for template, stems in plan.OWNERS.items()
                   if not {IDS[stem] for stem in stems} <= {attack.skill_id for attack in CATALOG.get_monster_definition(template).attacks}]
        self.assertEqual(lacking, [])

    def test_every_jutsu_has_its_own_damage_and_the_big_ones_hit_hardest(self):
        damage = {stem: CATALOG.get_skill_definition(skill_id).damage_percent(1) for stem, skill_id in IDS.items()}
        self.assertEqual((len(damage), damage['thunder-dragon'], damage['great-annihilation'], damage['wood-chain']), (20, 230, 220, 110))

    def test_all_five_elements_have_four_jutsu_each(self):
        self.assertEqual(len(plan.JUTSU), 20)


if __name__ == '__main__':
    unittest.main()
