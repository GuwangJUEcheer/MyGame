"""洞窟寻宝: the cave has an exit beside the entrance, usable before the cave is cleared."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
KONOHA = 100_000_000


class TreasureCaveExitTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='cave-exit-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.session.character.level = 50
        self.sent = []
        self.session.send_text = self.sent.append

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def enter_cave(self):
        self.session._enter_copy_instance(10_001, 1, 1)
        self.assertEqual(self.session.active_copy_id, 10_001)

    def test_entering_the_cave_spawns_an_exit_portal_near_the_entrance(self):
        self.enter_cave()
        spawned = [text for text in self.sent if f':{game.TREASURE_CAVE_EXIT_PORTAL_ID}:' in text]
        self.assertTrue(spawned)

    def test_using_the_exit_asks_to_leave_and_returns_to_konoha(self):
        self.enter_cave()
        self.session.x, self.session.y = self.session._treasure_cave_exit_position
        self.session._leave_treasure_cave_by_exit()
        self.session.pending_map_confirmation.on_accept()
        self.assertEqual((self.session.active_copy_id, self.session.character.map_id), (None, KONOHA))


if __name__ == '__main__':
    unittest.main()
