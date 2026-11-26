"""The ten 修炼灵符 can be used all at once and a stack of 精魄 or 写轮眼祝福丹 holds what the wire format carries."""
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
TALISMANS, SPIRITS, BLESSING_PILLS = range(15_012_001, 15_012_011), range(15_022_001, 15_022_015), range(15_025_002, 15_025_011)


class StackTests(unittest.TestCase):
    def test_every_talisman_can_be_used_all_at_once(self):
        self.assertEqual([item_id for item_id in TALISMANS if not CATALOG.get_item_definition(item_id).use_all], [])

    def test_every_spirit_stacks_as_far_as_the_wire_allows(self):
        self.assertEqual({game._item_stack_limit(item_id) for item_id in SPIRITS}, {game.NATIVE_ITEM_QUANTITY_MAX})

    def test_every_blessing_pill_stacks_as_far_as_the_wire_allows(self):
        self.assertEqual({game._item_stack_limit(item_id) for item_id in BLESSING_PILLS}, {game.NATIVE_ITEM_QUANTITY_MAX})

    def test_no_stack_can_exceed_what_the_client_reads_as_a_positive_short(self):
        self.assertEqual(game.NATIVE_ITEM_QUANTITY_MAX, 0x7FFF)


if __name__ == '__main__':
    unittest.main()
