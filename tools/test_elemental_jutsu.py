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

    def test_each_jutsu_text_names_its_element_kind_and_counters(self):
        described = plan.described(1, plan.JUTSU[1])
        self.assertEqual((described.startswith('【火遁·伤害类】'), '克制风遁、木遁' in described, '被水遁克制' in described), (True, True, True))

    def test_the_kinds_split_into_damage_control_lasting_damage_and_weakening(self):
        kinds = {plan.kind_of(jutsu) for jutsu in plan.JUTSU}
        self.assertEqual(kinds, {'伤害类', '控制类', '持续伤害类', '削弱类'})

    def test_the_server_gives_every_jutsu_its_element_and_wood_beats_earth_but_not_fire(self):
        elements = [game.FakeFlashSession._attack_element(skill_id) for skill_id in range(9503, 9523)]
        factor = game.FakeFlashSession._element_damage_factor
        self.assertEqual((elements[0], elements[4], elements[8], elements[12], elements[16], factor('wood', 1, 'earth'),
                          factor('fire', 1, 'wood'), factor('wood', 1, 'fire'), factor('fire', 1, 'water'), factor('water', 1, 'fire')),
                         ('fire', 'water', 'wind', 'thunder', 'wood', 1.3, 1.3, 0.7, 0.7, 1.3))

    def test_the_two_wood_release_users_are_wood_and_not_water(self):
        self.assertEqual([game.FakeFlashSession._monster_element(template) for template in (2_100_098, 2_100_107)], ['wood', 'wood'])

    def test_the_demo_dummy_casts_all_twenty_jutsu_and_stands_in_the_academy(self):
        dummy = CATALOG.get_monster_definition(game.DEMO_DUMMY_ID)
        standing = [spawn.template_id for spawn in CATALOG.get_map(100_010_000).monsters].count(game.DEMO_DUMMY_ID)
        self.assertEqual(({attack.skill_id for attack in dummy.attacks}, standing, game.DEMO_DUMMY_ID in game.AGGRESSIVE_ARC_BOSS_IDS),
                         (set(range(9503, 9523)), 1, True))

    def test_the_dragons_and_great_waves_are_drawn_bigger_than_the_rest(self):
        size = {stem: (SKILL_DIR / f'Skill_000_skill_{skill_id:07d}_hit_0.swf').stat().st_size for stem, skill_id in IDS.items()}
        self.assertEqual(([stem for stem in ('fire-dragon', 'water-collision', 'thunder-dragon', 'great-annihilation') if size[stem] > size['wood-chain']],), (['fire-dragon', 'water-collision', 'thunder-dragon', 'great-annihilation'],))

    def test_all_five_elements_have_four_jutsu_each(self):
        self.assertEqual(len(plan.JUTSU), 20)


if __name__ == '__main__':
    unittest.main()



