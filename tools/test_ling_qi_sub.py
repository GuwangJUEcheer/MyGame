"""The 灵器 tab has five places (the character page's plus four): bag 灵器 go in by a click, one of each kind at a time, and the save keeps them."""
import socket
import struct
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock

import fake_flash_server as game

SWORD, FAN, RING = 20_100_001, 20_200_001, 20_300_001      # three of the five 灵器


class LingQiSubTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.path = Path(self.temp.name) / 'player.json'
        self.store = game.SinglePlayerStore(self.path)
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.session.character.level = 180
        self.sent = []
        self.session.send_text = self.sent.append
        self.session.send_original_packet = lambda opcode, body: self.sent.append((opcode, bytes(body)))
        for name in ('_send_all_stats', '_send_character_notice', '_send_inventory_clear', '_send_inventory_add', '_send_character_look'):
            setattr(self.session, name, Mock())
        for slot, item_id in ((5, SWORD), (6, FAN), (8, RING)):
            self.store.state.inventory[slot] = game.InventoryItem(item_id=item_id, quantity=1, slot=slot)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def worn(self):
        return self.session._worn_ling_qi_ids()

    def test_the_first_ling_qi_goes_to_the_character_pages_place(self):
        self.session._equip_ling_qi_from_bag(5)
        self.assertEqual((self.worn(), 5 in self.store.state.inventory), ([SWORD, 0, 0, 0, 0], False))

    def test_the_next_ones_fill_the_tabs_places_in_order(self):
        for slot in (5, 6, 8):
            self.session._equip_ling_qi_from_bag(slot)
        self.assertEqual(self.worn(), [SWORD, FAN, RING, 0, 0])

    def test_all_five_kinds_can_be_worn_at_once(self):
        for slot, item_id in ((9, 20_400_001), (10, 20_500_001)):
            self.store.state.inventory[slot] = game.InventoryItem(item_id=item_id, quantity=1, slot=slot)
        for slot in (5, 6, 8, 9, 10):
            self.session._equip_ling_qi_from_bag(slot)
        self.assertEqual(self.worn(), [SWORD, FAN, RING, 20_400_001, 20_500_001])

    def test_a_second_ling_qi_of_the_same_kind_is_refused(self):
        self.session._equip_ling_qi_from_bag(5)
        self.store.state.inventory[11] = game.InventoryItem(item_id=SWORD, quantity=1, slot=11)
        self.session._equip_ling_qi_from_bag(11)
        self.assertEqual((self.worn(), 11 in self.store.state.inventory), ([SWORD, 0, 0, 0, 0], True))

    def test_dropping_on_a_chosen_place_swaps_with_what_is_worn_there(self):
        self.session._equip_ling_qi_from_bag(5)
        self.session._equip_ling_qi_from_bag(6, 3)
        self.session._equip_ling_qi_from_bag(8, 3)
        self.assertEqual((self.worn(), self.store.state.inventory[8].item_id), ([SWORD, 0, 0, RING, 0], FAN))

    def test_a_worn_mirror_comes_off_into_the_bag(self):
        mirror = 65_000_001
        self.store.state.inventory[game.op(game.EquipmentPosition.REN_JU)] = game.InventoryItem(item_id=mirror, quantity=1, slot=game.op(game.EquipmentPosition.REN_JU))
        self.session._unequip_ling_qi_place(game.LING_QI_SUB_PLACES + 1)
        self.assertEqual((game.op(game.EquipmentPosition.REN_JU) in self.store.state.inventory, any(item.item_id == mirror for item in self.store.state.inventory.values())), (False, True))

    def test_unequipping_a_tab_place_returns_the_item_to_the_bag(self):
        for slot in (5, 6):
            self.session._equip_ling_qi_from_bag(slot)
        self.session._unequip_ling_qi_place(1)
        back = [slot for slot, item in self.store.state.inventory.items() if item.item_id == FAN]
        self.assertEqual((self.worn(), len(back), back[0] > 0), ([SWORD, 0, 0, 0, 0], 1, True))

    def test_unequipping_the_character_pages_place_empties_it(self):
        self.session._equip_ling_qi_from_bag(5)
        self.session._unequip_ling_qi_place(0)
        self.assertEqual(self.worn()[0], 0)

    def test_an_item_that_is_not_a_ling_qi_is_refused(self):
        self.store.state.inventory[7] = game.InventoryItem(item_id=1_310_001, quantity=1, slot=7)
        self.session._equip_ling_qi_from_bag(7)
        self.assertEqual((self.worn(), 7 in self.store.state.inventory), ([0] * 5, True))

    def test_the_page_lists_an_empty_face_list_the_mirror_the_five_worn_and_the_bag_ling_qi(self):
        for slot in (5, 6):
            self.session._equip_ling_qi_from_bag(slot)
        self.sent.clear()
        self.session._send_ling_qi_sub_page()
        _, body = self.sent[-1]
        self.assertEqual(struct.unpack('<Biiiiiiiiiii', body), (4, 0, 0, 0, SWORD, FAN, 0, 0, 0, 1, 8, RING))

    def test_every_worn_place_survives_a_save_and_reload(self):
        for slot in (5, 6):
            self.session._equip_ling_qi_from_bag(slot)
        self.store.save()
        self.store.flush_background_writes()
        reloaded = game.SinglePlayerStore(self.path)
        self.assertEqual([item.item_id if item else 0 for item in reloaded.state.ling_qi_subs], [FAN, 0, 0, 0])


if __name__ == '__main__':
    unittest.main()
