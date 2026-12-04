"""一键出售: purple equipment up to +20 sells from the window and from the NPC menu; +21, inlaid and orange stay."""
from pathlib import Path
import contextlib
import io
import os
import socket
import tempfile
import unittest

_environment = tempfile.TemporaryDirectory(prefix="quick-sell-import-")
os.environ["NARUTO_MULTIPLAYER_ROOT"] = str(Path(_environment.name) / "accounts")
os.environ["NARUTO_SAVE_PATH"] = str(Path(_environment.name) / "default.json")

import fake_flash_server as game

PURPLE, ORANGE = 4, 5
WEAPON = 1010071


class QuickSellPurpleTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="quick-sell-")
        self.conn = socket.socket()
        self.conn.bind(("127.0.0.1", 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / "player.json")
        self.session = game.FakeFlashSession(self.conn, ("127.0.0.1", 0), "127.0.0.1", store=self.store)
        self.session.wire_mode = "original"
        self.session.send_text = lambda text: None
        self.session.send_original_packet = lambda opcode, body: None
        self.store.state.inventory.clear()
        self.store.state.money = 0

    def tearDown(self):
        self.store.flush_background_writes()
        self.conn.close()
        self.temp.cleanup()

    def put(self, slot, aptitude, strength, inlays=None):
        definition = game.GAME_DATA_CATALOG.get_equipment_definition(WEAPON)
        item = game.InventoryItem(slot=slot, item_id=WEAPON, aptitude=aptitude, strength_level=strength,
                                  base_attr_type=definition.base_attr_type, base_attr_value=definition.base_attr_value)
        if inlays:
            item.inlays = inlays
        self.store.state.inventory[slot] = item

    def kept(self):
        return sorted(self.store.state.inventory)

    def test_the_window_sells_purple_up_to_plus_twenty_at_any_level(self):
        self.put(1, PURPLE, 0); self.put(2, PURPLE, 20); self.put(3, PURPLE, 21); self.put(4, ORANGE, 0)
        with contextlib.redirect_stdout(io.StringIO()):
            self.session.handle_npc_shop(f"{game.op(game.ClientOpcode.NPC_SHOP)}:5:180:20:4:1")
        self.assertEqual(self.kept(), [3, 4])

    def test_the_menu_sells_purple_up_to_plus_twenty(self):
        self.put(1, PURPLE, 12); self.put(2, PURPLE, 21)
        with contextlib.redirect_stdout(io.StringIO()):
            self.session._sell_matching_equipment(
                maximum_aptitude=4, maximum_strength=self.session.QUICK_SALE_MAX_STRENGTH, announce_in_shop=False)
        self.assertEqual(self.kept(), [2])


if __name__ == "__main__":
    unittest.main()
