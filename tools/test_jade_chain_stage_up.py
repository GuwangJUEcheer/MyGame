"""玉链 (jade chain) advancement: the advanced chain carries every attribute line of its new stage."""
from pathlib import Path
from unittest.mock import Mock
import socket
import tempfile
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
HIGH_HEAVEN, EIGHT_SPAN = 1_200_050, 1_200_060          # 高天原玉链 (stage 5) and 八尺琼玉链 (stage 6)
ATK, DEF, AVD, BSK, MAXHP = (int(game.EquipmentAttribute[name]) for name in ('ATTACK', 'DEFENCE', 'EVASION', 'CRITICAL', 'MAX_HP'))


class JadeChainTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        session = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        session.entered_game = True
        for name in ('send_text', '_send_stats', '_send_all_stats', '_send_system_chat', '_send_inventory_clear', '_send_inventory_add'):
            setattr(session, name, Mock())
        session._roll_forge = lambda *args, **kwargs: True
        self.store.state.money = 10 ** 9
        self.store.state.inventory.clear()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def test_the_advanced_chain_has_the_new_stages_five_lines_not_none(self):
        chain = game.InventoryItem(item_id=HIGH_HEAVEN, slot=-20, quantity=1, plus_attributes=[])
        self.store.state.inventory[-20] = chain
        self.session._special_stage_up(-20)
        self.assertEqual((chain.item_id, sorted(chain.plus_attributes)),
                         (EIGHT_SPAN, sorted([[ATK, 100], [DEF, 100], [AVD, 100], [BSK, 100], [MAXHP, 1000]])))


if __name__ == '__main__':
    unittest.main()
