"""Elites drop like ordinary monsters (never a transform card, at most a 5% money bag); the 终极 transform cards drop from the Boss of
their own character."""
import unittest
from unittest.mock import Mock

import fake_flash_server as game
from test_boss_lifecycle import combat_session

CATALOG = game.GAME_DATA_CATALOG
ELITE_KAGE = 2_000_022          # 【精英】宇智波鼬
ELITE_FIELD = 1_000_075         # 【精英】秽土转生剑士
ULTIMATE_ITAHCI_CARD = 1_210_208
ITACHI_BOSS = 2_100_113


def drops_of(template_id, rows):
    result = combat_session()
    monster = game.MonsterState(object_id=2001, template_id=template_id, max_hp=100, hp=0, base_max_hp=100)
    result.monsters[monster.object_id] = monster
    result._send_drop = Mock()
    result._spawn_monster_drop_overrides(monster, rows, [])
    return [drop.item_id for drop in result.drops.values() if not drop.is_money]


class EliteTests(unittest.TestCase):
    def test_an_elite_drops_no_transform_card_even_from_a_table_that_lists_one(self):
        rows = ({'itemId': ULTIMATE_ITAHCI_CARD, 'count': 1, 'prob10000': 10_000},)
        self.assertEqual((drops_of(ELITE_KAGE, rows), drops_of(ELITE_FIELD, rows)), ([], []))

    def test_the_same_row_does_drop_from_a_boss(self):
        rows = ({'itemId': ULTIMATE_ITAHCI_CARD, 'count': 1, 'prob10000': 10_000},)
        self.assertEqual(drops_of(ITACHI_BOSS, rows), [ULTIMATE_ITAHCI_CARD])

    def test_a_named_elite_has_none_of_the_designed_boss_drop_tables(self):
        result = combat_session()
        self.assertEqual((result._special_monster_drop_rows(ELITE_KAGE), bool(result._special_monster_drop_rows(2_100_008))), ((), True))


class UltimateCardTests(unittest.TestCase):
    def test_every_listed_card_is_a_permanent_transform_card_and_every_listed_monster_a_boss_that_is_not_an_elite(self):
        problems = []
        for template, cards in game.ULTIMATE_TRANSFORM_CARD_DROPS.items():
            definition = CATALOG.get_monster_definition(template)
            if not definition.boss or definition.name.startswith('【精英】'):
                problems.append(('monster', template))
            for card in cards:
                item = CATALOG.get_item_definition(card)
                if item is None or '终极' not in item.name or item.time_limit or not game.FakeFlashSession._is_transform_card(card):
                    problems.append(('card', card))
        self.assertEqual(problems, [])

    def test_a_permanent_ultimate_card_of_a_character_with_a_boss_has_a_source(self):
        listed = {card for cards in game.ULTIMATE_TRANSFORM_CARD_DROPS.values() for card in cards}
        self.assertTrue({1_210_208, 1_210_211, 1_210_242, 1_210_246, 1_210_252, 1_210_330, 1_210_342, 1_210_441, 1_210_442} <= listed)


if __name__ == '__main__':
    unittest.main()
