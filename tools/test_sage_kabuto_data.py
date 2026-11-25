"""The 仙人兜 patch as applied to the live GameData: five level-180 bosses with their own kits, six skills, a world-boss listing entry."""
import json
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import add_sage_kabuto as patch_module  # noqa: E402
import fake_flash_server as game  # noqa: E402

LIVE = patch_module.LIVE


class SageKabutoDataTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE / 'dat/GameData.dat')

    def definition(self, template_id):
        return self.catalog.get_monster_definition(template_id)

    def test_the_five_are_level_180_bosses_with_their_names(self):
        found = {f.template_id: (self.definition(f.template_id).name, self.definition(f.template_id).level, self.definition(f.template_id).boss)
                 for f in patch_module.FIGURES}
        self.assertEqual(found, {f.template_id: (f.name, 180, True) for f in patch_module.FIGURES})

    def test_each_figure_casts_its_kit_and_a_signature_skill_of_its_own(self):
        own = {skill.skill_id for skill in patch_module.SKILLS}
        for figure in patch_module.FIGURES:
            cast = {a.skill_id for a in self.definition(figure.template_id).attacks}
            self.assertEqual(cast, {8000} | {skill for skill, _, _ in figure.kit}, figure.name)
            self.assertTrue(cast & own, figure.name)

    def test_the_second_tsuchikage_cannot_kill_at_once(self):
        cast = {a.skill_id for a in self.definition(patch_module.EDO_KAGE[3].template_id).attacks}
        self.assertNotIn(game.DUST_RELEASE_SKILL_ID, cast)

    def test_he_is_the_last_world_boss_of_the_list_and_stands_in_the_tree_roots(self):
        entry = self.catalog.wang_boss_entries()[-1]
        self.assertEqual((entry['index'], entry['mobId'], entry['mapId']),
                         (int(patch_module.LISTING_INDEX), patch_module.SAGE_KABUTO.template_id, patch_module.HOME_MAP))

    def test_the_list_stays_in_level_order(self):
        levels = [(self.definition(e['mobId']).level, self.definition(e['mobId']).max_hp) for e in self.catalog.wang_boss_entries()]
        self.assertEqual(levels, sorted(levels))

    def test_the_art_the_effects_and_the_panel_picture_are_written(self):
        written = [f'swf/Mob/Mob_{figure.template_id}.swf' for figure in patch_module.FIGURES] + ['swf/Effect/Effect_Wang_23.swf']
        written += [f'swf/Skill/Skill_000_skill_{skill.skill_id:07d}.swf' for skill in patch_module.SKILLS]
        self.assertEqual([name for name in written if not (LIVE / name).exists()], [])

    def test_running_it_twice_is_refused(self):
        manifest = json.loads((LIVE / 'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
        with self.assertRaises(ValueError):
            patch_module.patch((LIVE / 'dat/GameData.dat').read_bytes(), manifest)


if __name__ == '__main__':
    unittest.main()
