"""The bag has pages of 100 cells and holds at most 900 items; the client's bag window is laid out for it."""
from pathlib import Path
import contextlib
import io
import socket
import tempfile
import unittest
from unittest.mock import Mock, patch
import zlib

import fake_flash_server as game
import patch_bag_pages_client as client_patch

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
BAG_METHODS = ('setSingleData', 'onItemClick', 'onEventFrame', 'createTabBtn', 'updateSlotData', 'setItemCellData', 'onItemUp',
               'clearSlot')


class BagCapacityTests(unittest.TestCase):
    def test_a_page_holds_100_cells_and_the_bag_holds_nine_pages(self):
        self.assertEqual((game.BAG_PAGE_SIZE, game.DEFAULT_BAG_CAPACITY, game.MAX_BAG_CAPACITY), (100, 100, 900))

    def test_a_save_from_before_counted_its_pages_of_thirty(self):
        convert = game.SinglePlayerState._bag_capacity_in_pages_of_100
        self.assertEqual([convert({'bag_capacity': old}) for old in (None, 30, 60, 210, 270)], [100, 100, 200, 700, 900])

    def test_a_save_in_pages_of_100_is_kept_as_it_is(self):
        convert = game.SinglePlayerState._bag_capacity_in_pages_of_100
        self.assertEqual([convert({'bag_capacity': size, 'bag_page_size': 100}) for size in (100, 200, 600, 900)], [100, 200, 600, 900])

    def test_a_loaded_state_keeps_every_item_and_is_marked_as_converted(self):
        state = game.SinglePlayerState.from_dict({**game.SinglePlayerState.default().to_dict(), 'bag_capacity': 270,
                                                  'bag_page_size': None})
        self.assertEqual((state.bag_capacity, state.to_dict()['bag_page_size']), (900, 100))


class BagExpansionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(WWW / 'dat/GameData.dat')
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='bag-pages-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        s = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        s.entered_game = True
        s.store.state.inventory.clear()
        s.send_text = Mock()
        s._send_system_chat = Mock()
        s._send_inventory_update = Mock()
        s._send_inventory_clear = Mock()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def give_scrolls(self, quantity):
        item_id, _ = self.catalog.capacity_expansion_config(storage=False)
        self.store.state.inventory[1] = game.InventoryItem(item_id=item_id, slot=1, quantity=quantity)

    def test_an_expansion_adds_one_page_of_100(self):
        self.store.state.bag_capacity = 100
        self.give_scrolls(9_999)
        with contextlib.redirect_stdout(io.StringIO()):
            self.session.handle_bag_capacity_extend('')
        self.assertEqual(self.store.state.bag_capacity, 200)

    def test_the_bag_cannot_grow_past_nine_hundred(self):
        self.store.state.bag_capacity = 900
        self.give_scrolls(9_999)
        with contextlib.redirect_stdout(io.StringIO()):
            self.session.handle_bag_capacity_extend('')
        self.assertEqual(self.store.state.bag_capacity, 900)

    def test_a_new_character_starts_with_one_page(self):
        self.assertEqual(game.SinglePlayerState.default().bag_capacity, 100)


class ClientBagWindowTests(unittest.TestCase):
    """The patched MainLib.swf: decode the bag window's methods and check what the patch edited."""

    @classmethod
    def setUpClass(cls):
        data = (WWW / 'asset/MainLib.swf').read_bytes()
        raw = zlib.decompress(data[8:]) if data[:3] == b'CWS' else data[8:]
        cls.abc = None
        import struct
        pos = (5 + (raw[0] >> 3) * 4 + 7) // 8 + 4
        while pos < len(raw):
            header = struct.unpack_from('<H', raw, pos)[0]
            pos += 2
            tag, length = header >> 6, header & 63
            if length == 63:
                length = struct.unpack_from('<I', raw, pos)[0]
                pos += 4
            payload = raw[pos:pos + length]
            if tag in (72, 82) and b'createInitItems' in payload:
                cls.abc = client_patch.Abc(payload[client_patch.abc_start(payload, tag):])
            pos += length

    def instructions(self, class_name, method_name, static=False):
        method = self.abc.method_index(class_name, method_name, static)
        return client_patch.decode(self.abc.code(method))

    def operands(self, class_name, method_name, opcode, static=False):
        return [i.operands[0] for i in self.instructions(class_name, method_name, static) if i.opcode == opcode]

    def test_no_bag_method_still_pages_by_thirty(self):
        for method in BAG_METHODS:
            self.assertNotIn(30, self.operands('ItemWindow2', method, client_patch.PUSHBYTE), method)
            self.assertIn(100, self.operands('ItemWindow2', method, client_patch.PUSHBYTE), method)
        self.assertEqual(self.operands('ItemFactory', 'createInitItems', client_patch.PUSHBYTE, static=True).count(100), 2)

    def test_the_window_is_644_by_476_and_builds_100_cells(self):
        constructor = self.instructions('ItemWindow2', None)
        shorts = [i.operands[0] for i in constructor if i.opcode == client_patch.PUSHSHORT]
        calls = [i.operands for i in constructor if i.opcode == client_patch.CALLPROPVOID and self.abc.name(i.operands[0]) == 'initCellCount']
        self.assertEqual((shorts, [call[1] for call in calls]), ([644, 476], [1]))

    def test_the_cells_are_laid_out_fifteen_to_a_row(self):
        code = self.instructions('ItemWindow2', 'initCellCount')
        reads = [i for i in code if i.opcode == client_patch.GETLEX and self.abc.name(i.operands[0]) == 'rowCount']
        columns = [i.operands[0] for i in code if i.opcode == client_patch.PUSHBYTE and i.operands[0] == 15]
        self.assertEqual((reads, len(columns)), ([], 8))

    def test_the_rows_under_the_grid_moved_down_by_82(self):
        shorts = self.operands('ItemWindow2', 'init', client_patch.PUSHSHORT)
        self.assertTrue({632, 431, 622, 294, 389, 396, 420, 444, 398, 424, 448, 395} <= set(shorts))
        self.assertFalse({263, 349, 253, 212, 307, 314, 338, 362} & set(shorts))

    def test_the_warehouse_still_pages_by_thirty(self):
        method = self.abc.method_index('StorageWindow2', 'createTabBtn')
        pushed = [i.operands[0] for i in client_patch.decode(self.abc.code(method)) if i.opcode == client_patch.PUSHBYTE]
        self.assertIn(30, pushed)


if __name__ == '__main__':
    unittest.main()
