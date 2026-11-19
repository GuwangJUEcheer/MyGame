"""The merchant's 一键清除礼包 menu (open every openable pack, or destroy them all) and the sell window's any-level option."""
import contextlib
import io
from pathlib import Path
import random
import socket
import tempfile
import unittest
from unittest.mock import Mock, patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
FIXED_PACK, RANDOM_PACK, CHOOSE_PACK = 11_000_003, 11_010_025, 11_020_012     # 15级成长礼包, 百变礼包, 5级宝石可选礼包
NOT_A_PACK = 16_000_053                                                       # 宝箱钥匙
MERCHANT = 2


class GiftClearTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='gift-clear-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        s = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s.entered_game = True
        s.store.state.inventory.clear()
        s.store.state.bag_capacity = 270
        s.send_text = lambda *args: None
        s.send_original_packet = lambda *args: None
        s._send_all_stats = lambda *args, **kwargs: None
        s._send_system_chat = Mock()
        s._send_character_notice = Mock()
        s._send_npc_dialog = Mock()
        s.random = random.Random(3)
        self.npc = game.NpcState(1, MERCHANT, 0, 0, 0, 0, 0, 0, 'merchant', '')

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def put(self, slot, item_id, quantity=1):
        self.store.state.inventory[slot] = game.InventoryItem(item_id=item_id, slot=slot, quantity=quantity)

    def slots_of(self, item_id):
        return [slot for slot, item in self.store.state.inventory.items() if item.item_id == item_id]

    def dialog_rows(self):
        return self.session._send_npc_dialog.call_args.args[2]

    def test_the_merchant_offers_the_option(self):
        self.assertEqual(game.NpcMenuAction.CLEAR_GIFT_PACKS, 44)
        self.assertTrue(self.session._is_merchant_npc(MERCHANT))

    def test_the_menu_counts_openable_and_choose_one_packs(self):
        self.put(1, FIXED_PACK)
        self.put(2, RANDOM_PACK, 3)
        self.put(3, CHOOSE_PACK, 2)
        self.session._send_clear_gifts_menu(self.npc)
        message = self.session._send_npc_dialog.call_args.args[0]
        self.assertIn('4 个', self.dialog_rows())            # 1 fixed + 3 random can be opened
        self.assertIn('共 6 个', self.dialog_rows())         # every pack can be destroyed
        self.assertIn('2 个自选礼包', message)

    def test_with_no_packs_the_menu_says_so(self):
        self.put(1, NOT_A_PACK, 5)
        self.session._send_clear_gifts_menu(self.npc)
        self.assertEqual(self.session._send_npc_dialog.call_args.args[0], '背包里没有礼包。')

    def test_opening_all_consumes_every_openable_pack_and_leaves_the_others(self):
        self.put(1, FIXED_PACK)
        self.put(2, RANDOM_PACK, 3)
        self.put(3, CHOOSE_PACK, 2)
        self.put(4, NOT_A_PACK, 5)
        with contextlib.redirect_stdout(io.StringIO()):
            self.session._open_all_gift_packs(self.npc)
        inventory = self.store.state.inventory
        self.assertEqual((self.slots_of(FIXED_PACK), self.slots_of(RANDOM_PACK), inventory[3].quantity, inventory[4].quantity),
                         ([], [], 2, 5))

    def test_opening_gives_the_contents(self):
        self.put(1, RANDOM_PACK, 3)
        with contextlib.redirect_stdout(io.StringIO()):
            self.session._open_all_gift_packs(self.npc)
        self.assertTrue(any(item.item_id != RANDOM_PACK for item in self.store.state.inventory.values()))

    def test_a_pack_the_bag_has_no_room_for_stays_unopened(self):
        self.store.state.bag_capacity = 1
        self.put(1, RANDOM_PACK, 3)
        with contextlib.redirect_stdout(io.StringIO()):
            self.session._open_all_gift_packs(self.npc)
        self.assertEqual(self.store.state.inventory[1].quantity, 3)

    def test_destroying_removes_every_pack_but_nothing_else(self):
        self.put(1, FIXED_PACK)
        self.put(2, RANDOM_PACK, 3)
        self.put(3, CHOOSE_PACK, 2)
        self.put(4, NOT_A_PACK, 5)
        self.session._destroy_all_gift_packs(self.npc)
        self.assertEqual({item.item_id: item.quantity for item in self.store.state.inventory.values()}, {NOT_A_PACK: 5})

    def test_destroying_asks_for_confirmation_first(self):
        self.put(1, FIXED_PACK)
        self.session._clear_gift_packs_from_menu(self.npc, game.FakeFlashSession.GIFTS_DESTROY_ASK_ACTION)
        self.assertIn('确认销毁', self.dialog_rows())
        self.assertEqual(self.slots_of(FIXED_PACK), [1])

    def test_the_sell_windows_last_level_option_means_any_level(self):
        self.session._sell_matching_equipment = Mock()
        fetch = lambda level: self.session.handle_npc_shop(f'{game.op(game.ClientOpcode.NPC_SHOP)}:5:{level}:6:4:1')
        with contextlib.redirect_stdout(io.StringIO()):
            fetch(60)
            fetch(120)
        levels = [call.kwargs['maximum_required_level'] for call in self.session._sell_matching_equipment.call_args_list]
        self.assertEqual(levels, [60, None])


if __name__ == '__main__':
    unittest.main()
