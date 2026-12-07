"""Skills drawn by an image model: the new 超大玉螺旋丸 and 尾兽玉 pictures, and the four new boss skills."""
from pathlib import Path
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
SKILL_DIR = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/swf/Skill'
CLONE, MAITO_GAI, SASUKE_CURSE_MARK, SASUKE_WANDERER = 2_100_170, 2_100_103, 2_100_119, 2_100_120


def skills_of(template_id):
    return [attack.skill_id for attack in CATALOG.get_monster_definition(template_id).attacks]


class AiSkillArtTests(unittest.TestCase):
    def test_the_four_new_skills_have_their_names(self):
        self.assertEqual([CATALOG.skill_names.get(skill) for skill in (9471, 9472, 9473, 9474)],
                         ['仙法·螺旋手里剑', '火遁·豪火球之术', '昼虎', '雷遁·麒麟'])

    def test_every_painted_skill_has_its_picture_file(self):
        missing = [skill for skill in (9435, 9470, 9471, 9472, 9473, 9474) if not (SKILL_DIR / f'Skill_000_skill_{skill:07d}_hit_0.swf').exists()]
        self.assertEqual(missing, [])

    def test_the_clone_throws_the_螺旋手里剑_instead_of_the_vacuum_orb(self):
        skills = skills_of(CLONE)
        self.assertEqual((9471 in skills, 4_001_002 in skills), (True, False))

    def test_迈特凯_uses_昼虎_and_both_佐助_use_the_fireball_and_麒麟(self):
        self.assertEqual((9473 in skills_of(MAITO_GAI), {9472, 9474} <= set(skills_of(SASUKE_CURSE_MARK)),
                          {9472, 9474} <= set(skills_of(SASUKE_WANDERER))), (True, True, True))

    def test_both_我爱罗_bosses_use_沙漠送葬(self):
        self.assertEqual((CATALOG.skill_names.get(9475), 9475 in skills_of(2_100_073), 9475 in skills_of(2_100_081),
                          (SKILL_DIR / 'Skill_000_skill_0009475_hit_0.swf').exists()), ('沙漠送葬', True, True, True))

    def test_only_日向宁次_uses_回天(self):
        users = [template for template in (2_100_124, 2_100_135, 5_400_099) if 9478 in skills_of(template)]
        self.assertEqual((CATALOG.skill_names.get(9478), users, (SKILL_DIR / 'Skill_000_skill_0009478_effect.swf').exists()),
                         ('回天', [2_100_124], True))

    def test_日向宁次_stands_in_the_忍者学校试炼场_and_in_no_story_arc_map(self):
        standing = {map_id: [spawn.template_id for spawn in CATALOG.get_map(map_id).monsters].count(2_100_124)
                    for map_id in (100_010_000, 115_360_000, 115_390_000)}
        self.assertEqual(standing, {100_010_000: 1, 115_360_000: 0, 115_390_000: 0})

    def test_加具土命_is_a_forbidden_jutsu_with_its_book_and_both_pictures(self):
        skill, book = CATALOG.get_skill_definition(3206), CATALOG.get_item_definition(6_000_135)
        world, family, forbidden = game.boss_book_pools()
        self.assertEqual((skill.book_item_id, book.section, 6_000_135 in forbidden, 6_000_135 in family,
                          (SKILL_DIR / 'Skill_000_skill_0003206_effect.swf').exists(), (SKILL_DIR / 'Skill_000_skill_0003206_hit_0.swf').exists()),
                         (6_000_135, 'JiNengShu', True, False, True, True))

    def test_the_server_keeps_its_special_rules_for_the_tailed_beast_bomb_skill_id(self):
        self.assertEqual(game.TAIL_BEAST_BOMB_SKILL, 9_435)


if __name__ == '__main__':
    unittest.main()
