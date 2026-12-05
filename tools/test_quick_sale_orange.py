"""The quick-sale menu offers orange and below, and passes aptitude 5 to the sale."""
import socket
import tempfile
import unittest
from pathlib import Path

import fake_flash_server as game


class QuickSaleOrangeTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="quick-sale-")
        self.conn = socket.socket()
        self.conn.bind(("127.0.0.1", 0))
        store = game.SinglePlayerStore(Path(self.temp.name) / "player.json")
        self.session = game.FakeFlashSession(self.conn, ("127.0.0.1", 0), "127.0.0.1", store=store)
        self.sales = []
        self.session._sell_matching_equipment = lambda **arguments: self.sales.append(arguments) or (0, 0)
        self.session._send_quick_sale_menu = lambda npc: None
        self.session._send_system_chat = lambda text: None

    def tearDown(self):
        self.conn.close()
        self.temp.cleanup()

    def test_menu_choice_five_sells_orange_and_below_equipment(self):
        self.session._quick_sell_from_menu(None, 5)
        self.assertEqual([sale["maximum_aptitude"] for sale in self.sales], [game.ORANGE_APTITUDE])

    def test_the_jade_chain_choice_no_longer_collides_with_orange(self):
        self.assertNotEqual(game.FakeFlashSession.QUICK_SELL_MENU_JADE, game.ORANGE_APTITUDE)


if __name__ == "__main__":
    unittest.main()
