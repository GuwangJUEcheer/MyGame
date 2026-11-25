"""The 仙人兜 patch, run on the live GameData with synthetic painted sheets: five level-180 bosses and a world-boss listing entry."""
import json
import sys
import tempfile
import unittest
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import add_sage_kabuto as patch_module  # noqa: E402
import fake_flash_server as game  # noqa: E402

CELL, GRID = 256, 4
LIVE = patch_module.LIVE


def synthetic_sheet(path: Path) -> None:
    sheet = Image.new('RGBA', (CELL * GRID, CELL * GRID))
    draw = ImageDraw.Draw(sheet)
    for index in range(GRID * GRID):
        left, top = (index % GRID) * CELL, (index // GRID) * CELL
        draw.rectangle((left + 90, top + 40, left + 170, top + 230), fill=(200, 60 + index * 8, 80, 255))
    sheet.save(path)


class SageKabutoDataTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.folder = tempfile.TemporaryDirectory(prefix='sage-kabuto-sheets-')
        sheets = Path(cls.folder.name)
        for stem in [figure.stem for figure in patch_module.FIGURES] + [skill.stem for skill in patch_module.SKILLS]:
            synthetic_sheet(sheets / f'{stem}.png')
        Image.new('RGB', (1536, 1024), (60, 40, 90)).save(sheets / f'{patch_module.PORTRAIT_STEM}.png')
        manifest = json.loads((LIVE / 'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
        manifest['projectOverlays'] = [m for m in manifest['projectOverlays'] if m != patch_module.MARKER]
        cls.data, cls.manifest, cls.swfs = patch_module.patch((LIVE / 'dat/GameData.dat').read_bytes(), manifest, sheets)
        path = sheets / 'GameData.dat'
        path.write_bytes(cls.data)
        cls.catalog = game.GameDataCatalog(path)

    @classmethod
    def tearDownClass(cls):
        cls.folder.cleanup()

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

    def test_the_art_and_the_panel_picture_are_written(self):
        self.assertTrue({'swf/Effect/Effect_Wang_23.swf', f'swf/Mob/Mob_{patch_module.SAGE_KABUTO.template_id}.swf'} <= set(self.swfs))

    def test_running_it_twice_is_refused(self):
        with self.assertRaises(ValueError):
            patch_module.patch(self.data, self.manifest, Path(self.folder.name))


if __name__ == '__main__':
    unittest.main()
