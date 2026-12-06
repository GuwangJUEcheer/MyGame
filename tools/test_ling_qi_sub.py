"""A second 灵器 place: bag 灵器 go in through the 灵器 page's buttons, both worn ones add their skill levels, and the save keeps it."""
import socket
import struct
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock

import fake_flash_server as game

SWORD, FAN = 20_100_001, 20_200_001      # two of the five 灵器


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
        for name in ('_send_all_stats', '_send_character_notice', '_send_inventory_clear', '_send_inventory_add'):
            setattr(self.session, name, Mock())
        for slot, item_id in ((5, SWORD), (6, FAN)):
            self.store.state.inventory[slot] = game.InventoryItem(item_id=item_id, quantity=1, slot=slot)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def test_equipping_from_the_bag_moves_the_item_to_the_sub_place(self):
        self.session._equip_ling_qi_sub(5)
        self.assertEqual((self.store.state.ling_qi_sub.item_id, 5 in self.store.state.inventory), (SWORD, False))

    def test_equipping_another_swaps_the_old_one_back_into_that_bag_slot(self):
        self.session._equip_ling_qi_sub(5)
        self.session._equip_ling_qi_sub(6)
        self.assertEqual((self.store.state.ling_qi_sub.item_id, self.store.state.inventory[6].item_id), (FAN, SWORD))

    def test_unequipping_returns_the_item_to_the_bag(self):
        self.session._equip_ling_qi_sub(5)
        self.session._unequip_ling_qi_sub()
        back = [slot for slot, item in self.store.state.inventory.items() if item.item_id == SWORD]
        self.assertEqual((self.store.state.ling_qi_sub, len(back), back[0] > 0), (None, 1, True))

    def test_an_item_that_is_not_a_ling_qi_is_refused(self):
        self.store.state.inventory[7] = game.InventoryItem(item_id=1_310_001, quantity=1, slot=7)
        self.session._equip_ling_qi_sub(7)
        self.assertEqual((self.store.state.ling_qi_sub, 7 in self.store.state.inventory), (None, True))

    def test_the_page_lists_an_empty_face_list_the_sub_item_and_the_bag_ling_qi(self):
        self.session._equip_ling_qi_sub(5)
        self.sent.clear()
        self.session._send_ling_qi_sub_page()
        _, body = self.sent[-1]
        self.assertEqual(struct.unpack('<Biiiiii', body), (4, 0, 0, SWORD, 1, 6, FAN))

    def test_the_sub_item_survives_a_save_and_reload(self):
        self.session._equip_ling_qi_sub(5)
        self.store.save()
        self.store.flush_background_writes()
        reloaded = game.SinglePlayerStore(self.path)
        self.assertEqual(reloaded.state.ling_qi_sub.item_id, SWORD)


if __name__ == '__main__':
    unittest.main()
