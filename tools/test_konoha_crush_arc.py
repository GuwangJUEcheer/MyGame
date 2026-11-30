"""The 木叶崩溃 arc: five maps behind a hub reached from the camp, and eight bosses copied from existing ones."""
from pathlib import Path
import sys
import unittest

import fake_flash_server as game

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import add_konoha_crush_arc as arc  # noqa: E402

CATALOG = game.GAME_DATA_CATALOG
MAPS = {index: arc.map_id(index) for index in range(5)}


def skills_of(template_id):
    return {attack.skill_id for attack in CATALOG.get_monster_definition(template_id).attacks}


class KonohaCrushArcTests(unittest.TestCase):
    def test_the_five_maps_have_their_names_and_the_hub_has_a_portal_in_the_camp(self):
        names = [CATALOG.get_map(MAPS[index]).name for index in range(5)]
        hub_portal = CATALOG.get_map(115_010_000).portal_named(arc.HUB_PORTAL_IN_CAMP)
        child_portals = [CATALOG.get_map(MAPS[0]).portal_named(f'crush_{index}') is not None for index in range(1, 5)]
        self.assertEqual((names, hub_portal is not None, child_portals), (['木叶村正门', '崩塌的商店街', '火影大楼', '四紫炎阵', '守鹤暴走之地'], True, [True] * 4))

    def test_each_map_has_its_monsters_and_the_bosses_that_belong_there(self):
        standing = {index: sorted(spawn.template_id for spawn in CATALOG.get_map(MAPS[index]).monsters if spawn.template_id in {b[0] for b in arc.BOSSES})
                    for index in range(5)}
        expected = {index: sorted(boss[0] for boss in arc.BOSSES if index in boss[-1]) for index in range(5)}
        self.assertEqual(standing, expected)

    def test_every_boss_has_his_name_level_and_his_new_jutsu_and_goes_for_players(self):
        wrong = []
        for template_id, name, _, level, _, _, _, jutsu, _ in arc.BOSSES:
            definition = CATALOG.get_monster_definition(template_id)
            if (definition.name, definition.level, definition.boss, {skill for skill, _ in jutsu} <= skills_of(template_id),
                    game.boss_behavior(template_id).engages_on_sight) != (name, level, True, True, True):
                wrong.append(template_id)
        self.assertEqual(wrong, [])

    def test_a_copy_keeps_the_kit_of_the_boss_it_was_made_from(self):
        self.assertEqual(skills_of(2_100_150) <= skills_of(2_100_180), True)

    def test_the_maps_ask_for_level_100_like_the_other_arcs(self):
        self.assertEqual({CATALOG.get_map(MAPS[index]).required_level for index in range(5)}, {100})

    def test_the_backgrounds_are_in_the_game(self):
        back = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/swf/Back'
        self.assertEqual([(back / f'Back_battlefield_{MAPS[index]}.swf').exists() for index in range(5)], [True] * 5)


if __name__ == '__main__':
    unittest.main()



