"""Elites drop like ordinary monsters (never a transform card, at most a 5% money bag); the 终极 transform cards drop from the Boss of
their own character."""
import unittest
from unittest.mock import Mock

import fake_flash_server as game
from test_boss_lifecycle import combat_session
from test_monster_rewards import kill, session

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


def ultimate_cards_of(drops):
    return [drop.item_id for drop in drops if not drop.is_money and drop.item_id in game.ULTIMATE_CHARACTER_CARD_IDS]


class OrochimaruAndWhiteZetsuTests(unittest.TestCase):
    def test_the_ultimate_orochimaru_card_comes_from_the_four_war_orochimaru_and_not_from_the_plain_boss(self):
        table = game.ULTIMATE_TRANSFORM_CARD_DROPS
        self.assertEqual((table.get(2_100_101), 2_100_150 in table), ((1_210_211,), False))

    def test_the_four_war_orochimaru_raises_the_first_four_hokage_when_he_notices_a_player(self):
        rule = game.BOSS_SUMMONS[game.OROCHIMARU_BOSS_ID]
        names = [CATALOG.get_monster_definition(template).name for template in rule.templates]
        self.assertEqual((rule.trigger, names), ('notice', ['【BOSS】秽土转生·初代火影', '【BOSS】秽土转生·二代火影', '【BOSS】三代火影', '【BOSS】波风水门']))

    def test_every_summoned_hokage_drops_a_transform_card(self):
        self.assertTrue(all(game.ULTIMATE_TRANSFORM_CARD_DROPS.get(template) for template in game.EDO_HOKAGE_IDS))

    def test_the_white_zetsu_card_pool_is_made_of_permanent_ultimate_transform_cards(self):
        bad = [card for card in game.ULTIMATE_CHARACTER_CARD_IDS
               if CATALOG.get_item_definition(card).time_limit or not game.FakeFlashSession._is_transform_card(card)]
        self.assertEqual(bad, [])

    def test_a_white_zetsu_leaves_one_to_three_ultimate_cards_about_one_time_in_five(self):
        outcomes = [ultimate_cards_of(kill(session(seed), game.WHITE_ZETSU_ID)) for seed in range(400)]
        dropped = [cards for cards in outcomes if cards]
        self.assertEqual((55 <= len(dropped) <= 110, {len(cards) for cards in dropped}), (True, {1, 2, 3}))

    def test_the_elite_white_zetsu_leaves_none(self):
        self.assertEqual(sum(len(ultimate_cards_of(kill(session(seed), 1_000_070))) for seed in range(100)), 0)


if __name__ == '__main__':
    unittest.main()
