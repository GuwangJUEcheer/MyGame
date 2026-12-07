"""升阶灵石 carry a piece from 神 to 超影 to 准六道 to 六道 in the forge, as they do from 100 to 140."""
from pathlib import Path
from unittest.mock import Mock, patch
import random
import socket
import tempfile
import unittest

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')
GOD, SUPER_SHADOW, QUASI, SIX_PATHS = 1_010_091, 1_010_101, 1_010_111, 1_010_121       # one slot's four top tiers
STONE, DIVINE_STONE = 16_000_122, 16_000_123


class DataTests(unittest.TestCase):
    def test_the_top_tiers_are_chained(self):
        self.assertEqual([CATALOG.get_equipment_definition(i).next_item_id for i in (GOD, SUPER_SHADOW, QUASI, SIX_PATHS)],
                         [SUPER_SHADOW, QUASI, SIX_PATHS, 0])

    def test_every_god_super_shadow_and_quasi_piece_has_the_piece_ten_ids_up_as_its_next_tier(self):
        for level, next_level in ((140, 150), (150, 160), (160, 180)):
            for key in CATALOG.raw_item_sections['ZhuangBei']:
                definition = CATALOG.get_equipment_definition(int(key))
                if definition is None or definition.required_level != level:
                    continue
                self.assertEqual(definition.next_item_id, definition.item_id + 10, key)
                self.assertEqual(CATALOG.get_equipment_definition(definition.next_item_id).required_level, next_level)

    def test_the_stages_allowed_to_quick_upgrade_reach_quasi_six_paths_and_stop_below_six_paths(self):
        stages = {CATALOG.get_equipment_definition(i).stage for i in (GOD, SUPER_SHADOW, QUASI, SIX_PATHS)}
        self.assertEqual(stages, {9, 10, 11, 12})
        self.assertTrue({9, 10, 11} <= set(game.QUICK_STAGE_UP_STAGES))
        self.assertNotIn(12, game.QUICK_STAGE_UP_STAGES)


class ForgeTests(unittest.TestCase):
    def setUp(self):
        self.patch = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        self.patch.start()
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        s = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s.entered_game = True
        s.random = random.Random(1)
        for name in ('send_text', 'send_original_packet', '_send_stats', '_send_all_stats', '_send_system_chat', '_send_equipment_slot_update',
                     '_send_inventory_add', '_send_inventory_update', '_send_inventory_clear', '_finish_forge'):
            setattr(s, name, Mock())
        self.store.state.inventory.clear()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()
        self.patch.stop()

    def piece(self, item_id):
        self.store.state.inventory[1] = game.InventoryItem(item_id=item_id, slot=1, quantity=1)
        return self.store.state.inventory[1]

    def stones(self, count, item_id=STONE):
        self.store.state.inventory[2] = game.InventoryItem(item_id=item_id, slot=2, quantity=count)

    def use_stones(self, item, times):
        for _ in range(times):
            self.session._forge_stage_up_120(item, CATALOG.get_equipment_definition(item.item_id), ['', '', '2'])

    def test_eight_stones_make_a_god_piece_a_super_shadow_piece(self):
        item = self.piece(GOD)
        self.stones(8)
        self.use_stones(item, 8)
        self.assertEqual((item.item_id, item.stageup120_percent), (SUPER_SHADOW, 0))

    def test_eight_more_make_it_a_quasi_six_paths_piece_with_ten_extra_attributes(self):
        item = self.piece(SUPER_SHADOW)
        self.stones(8)
        self.use_stones(item, 8)
        self.assertEqual((item.item_id, len(item.plus_attributes)), (QUASI, game.SIX_PATHS_EXTRA_ATTRIBUTE_COUNT))

    def test_the_last_step_takes_twenty_five_stones_and_gives_ten_extra_attributes(self):
        item = self.piece(QUASI)
        self.stones(30)
        self.use_stones(item, 24)
        self.assertEqual((item.item_id, item.stageup120_percent), (QUASI, 96))
        self.use_stones(item, 1)
        self.assertEqual((item.item_id, len(item.plus_attributes), self.store.state.inventory[2].quantity),
                         (SIX_PATHS, game.SIX_PATHS_EXTRA_ATTRIBUTE_COUNT, 5))

    def test_the_divine_stone_fills_eight_percent_of_the_last_step(self):
        item = self.piece(QUASI)
        item.stageup120_percent = 75
        self.stones(1, DIVINE_STONE)
        self.use_stones(item, 1)
        self.assertEqual(item.stageup120_percent, 83)

    def test_a_worn_piece_that_becomes_too_high_a_level_goes_back_to_the_bag(self):
        self.session.character.level = 170
        item = self.piece(QUASI)
        item.slot = -3
        self.store.state.inventory = {-3: item}
        item.stageup120_percent = 99
        self.store.state.inventory[2] = game.InventoryItem(item_id=STONE, slot=2, quantity=1)
        self.session.handle_item_move = Mock()
        self.session._forge_stage_up_120(item, CATALOG.get_equipment_definition(QUASI), ['', '', '2'])
        self.session.handle_item_move.assert_called_once()
        self.assertEqual(item.item_id, SIX_PATHS)

    def test_a_six_paths_piece_cannot_be_pushed_further(self):
        item = self.piece(SIX_PATHS)
        self.stones(8)
        self.use_stones(item, 1)
        self.assertEqual((item.item_id, item.stageup120_percent, self.store.state.inventory[2].quantity), (SIX_PATHS, 0, 8))

    def test_the_divine_stone_works_from_seventy_five_percent_on(self):
        item = self.piece(GOD)
        item.stageup120_percent = 75
        self.stones(1, DIVINE_STONE)
        self.use_stones(item, 1)
        self.assertEqual(item.item_id, SUPER_SHADOW)


if __name__ == '__main__':
    unittest.main()
