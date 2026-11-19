"""The essence dews give more essence and the essence cap is 20 million; 初代火影 is the strongest field boss."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
AMOUNTS = {15_009_006: 10_000, 15_009_003: 20_000, 15_009_005: 100_000}      # 小精华露, 精华露, 终极精华露
FIELD_BOSSES = range(2_100_095, 2_100_103)


class EssenceValueTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(WWW / 'dat/GameData.dat')
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='essence-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def test_each_dew_gives_its_amount(self):
        found = {item: int(self.catalog.get_item_definition(item).parameters['capacity']) for item in AMOUNTS}
        self.assertEqual(found, AMOUNTS)

    def test_each_description_states_its_amount(self):
        for item, amount in AMOUNTS.items():
            self.assertTrue(self.catalog.get_item_definition(item).description.endswith(f'内含精华{amount}'), item)

    def test_the_large_dew_is_unchanged(self):
        self.assertEqual(int(self.catalog.get_item_definition(15_009_004).parameters['capacity']), 1000)

    def test_the_essence_cap_is_twenty_million(self):
        self.session.character.zq = 0
        self.assertEqual((game.MAX_ZQ, self.session._add_zq(25_000_000)), (20_000_000, 20_000_000))

    def test_the_client_shows_the_same_cap(self):
        import patch_zq_max_client as client_patch
        data = (WWW / 'asset/MainLib.swf').read_bytes()
        with self.assertRaises(ValueError):
            client_patch.patch_swf(data)     # no 500000 entry is left to patch

    def test_the_first_hokage_is_the_strongest_field_boss(self):
        first = self.catalog.get_monster_definition(2_100_098)
        for template in FIELD_BOSSES:
            if template == 2_100_098:
                continue
            other = self.catalog.get_monster_definition(template)
            self.assertTrue(first.max_hp > other.max_hp and first.attack > other.attack and first.defence > other.defence
                            and first.level > other.level, template)


if __name__ == '__main__':
    unittest.main()
