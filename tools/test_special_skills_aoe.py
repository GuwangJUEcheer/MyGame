"""The 特别忍术 page's area skills: only target, multi-target flag and radius change; friendly skills, shields and 9521 stay as they are."""
import dataclasses
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import fake_flash_server as game
import make_special_skills_aoe as aoe

LIVE = aoe.LIVE
FRIENDLY_AND_SHIELDS = (9030, 9031, 9033, 9301, 9302, 9303, 9304, 9305)
SKILL_IDS = (9029, *range(9030, 9034), *range(9301, 9306), *range(9451, 9459), *range(9503, 9529))
SINGLE_TARGET_KEPT = tuple(skill for skill in SKILL_IDS if skill not in aoe.AOE_RADIUS and skill not in FRIENDLY_AND_SHIELDS)


class SpecialSkillAoeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory(prefix='aoe-')
        manifest = json.loads((LIVE / 'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
        data, _ = aoe.patch((LIVE / 'dat/GameData.dat').read_bytes(), manifest)
        patched = Path(cls.temp.name) / 'GameData.dat'
        patched.write_bytes(data)
        cls.before, cls.after = game.GameDataCatalog(LIVE / 'dat/GameData.dat'), game.GameDataCatalog(patched)

    @classmethod
    def tearDownClass(cls):
        cls.temp.cleanup()

    def definitions(self, skill_id):
        return self.before.get_skill_definition(skill_id), self.after.get_skill_definition(skill_id)

    def test_half_of_the_thirty_six_attack_skills_become_area_skills(self):
        self.assertEqual((len(aoe.AOE_RADIUS), len(SINGLE_TARGET_KEPT)), (18, 18))

    def test_every_area_skill_hits_all_enemies_in_its_radius(self):
        for skill_id, radius in aoe.AOE_RADIUS.items():
            _, new = self.definitions(skill_id)
            self.assertEqual((new.target_type, new.multi_target, new.effect_range(1)), (2, True, float(radius)), skill_id)

    def test_only_target_multi_flag_and_range_differ_from_before(self):
        changeable = {'target_type', 'multi_target', 'max_range'}
        for skill_id in aoe.AOE_RADIUS:
            old, new = self.definitions(skill_id)
            differing = {field.name for field in dataclasses.fields(old) if getattr(old, field.name) != getattr(new, field.name)}
            self.assertEqual(differing, changeable, skill_id)

    def test_friendly_skills_shields_and_the_other_attack_skills_are_untouched(self):
        for skill_id in (*FRIENDLY_AND_SHIELDS, *SINGLE_TARGET_KEPT):
            old, new = self.definitions(skill_id)
            self.assertEqual(old, new, skill_id)

    def test_wood_spear_stays_single_target(self):
        self.assertEqual((self.after.get_skill_definition(9521).target_type, self.after.get_skill_definition(9521).multi_target), (1, False))

    def test_the_usual_cap_of_500_stays_for_skills_without_their_own_max_range(self):
        self.assertEqual([self.after.get_skill_definition(skill).effect_range(1) for skill in (4010, 9032, 9454)], [500.0, 500.0, 350.0])


if __name__ == '__main__':
    unittest.main()
