"""The 大蛇丸 world Boss drops 《亲热天堂》1, 2 and 3, one of each."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
OROCHIMARU = 2_100_007
MAKE_OUT_PARADISE = (15_008_002, 15_008_003, 15_008_004)


class OrochimaruBookDropTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='orochimaru-books-')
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

    def test_the_three_books_are_the_make_out_paradise_items(self):
        names = [self.catalog.get_item_definition(item).name for item in MAKE_OUT_PARADISE]
        self.assertEqual(names, ['《亲热天堂1》', '《亲热天堂2》', '《亲热天堂3》'])

    def test_the_world_boss_drops_one_of_each_book(self):
        definition = self.catalog.get_monster_definition(OROCHIMARU)
        monster = game.MonsterState(template_id=OROCHIMARU, max_hp=definition.max_hp, hp=0)
        rows = self.session._named_boss_extra_rows(monster, definition, as_world_boss=True)
        books = [(row['itemId'], row['count'], row['prob10000']) for row in rows if row.get('itemId') in MAKE_OUT_PARADISE]
        self.assertEqual(books, [(item, 1, 10_000) for item in MAKE_OUT_PARADISE])


if __name__ == '__main__':
    unittest.main()
