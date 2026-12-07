"""The 26 elemental jutsu (9503-9528) can be learned from a skill book each, and bosses may drop the books."""
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
SKILL_IDS = tuple(game.ELEMENTAL_SKILL_IDS)
FIRST_BOOK = 6_000_401
LEARN_LEVELS = {50, 60, 65, 80}


class ElementalJutsuBookTests(unittest.TestCase):
    def test_every_jutsu_names_its_own_book_and_a_level_to_learn_it_at(self):
        books = [CATALOG.get_skill_definition(skill_id).book_item_id for skill_id in SKILL_IDS]
        levels = {CATALOG.get_skill_definition(skill_id).required_level for skill_id in SKILL_IDS}
        self.assertEqual((books, levels <= LEARN_LEVELS), (list(range(FIRST_BOOK, FIRST_BOOK + len(SKILL_IDS))), True))

    def test_each_book_teaches_its_jutsu_to_every_job_at_the_same_level(self):
        for skill_id, book_id in zip(SKILL_IDS, range(FIRST_BOOK, FIRST_BOOK + len(SKILL_IDS))):
            book = CATALOG.get_item_definition(book_id)
            self.assertEqual((book.section, book.skill_id, book.required_level),
                             ('JiNengShu', skill_id, CATALOG.get_skill_definition(skill_id).required_level), skill_id)

    def test_every_jutsu_costs_chakra_and_has_a_cooldown(self):
        for skill_id in SKILL_IDS:
            definition = CATALOG.get_skill_definition(skill_id)
            self.assertTrue(definition.mp_cost(1) >= 24 and definition.mp_cost(100) > definition.mp_cost(1) and definition.cooldown_ms(1) >= 5_000, skill_id)

    def test_the_damage_stays_what_the_server_sets_for_these_jutsu_at_any_skill_level(self):
        for skill_id in SKILL_IDS:
            definition = CATALOG.get_skill_definition(skill_id)
            self.assertEqual((definition.damage_percent(1), definition.damage_percent(100)),
                             (game.ELEMENTAL_JUTSU_DAMAGE_PERCENT[skill_id],) * 2, skill_id)

    def test_a_boss_may_drop_any_of_the_books(self):
        self.assertEqual(game.elemental_book_pool(), tuple(range(FIRST_BOOK, FIRST_BOOK + len(SKILL_IDS))))


if __name__ == '__main__':
    unittest.main()
