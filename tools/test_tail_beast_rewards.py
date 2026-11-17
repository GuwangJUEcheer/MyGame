"""尾兽来袭 bosses always drop 20 ten-thousand-gold money bags, potential talismans, 融魂 and scrolls."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'


class TailBeastRewardTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='tail-beast-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=store)
        self.store = store

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def rows_for(self, template_id):
        definition = self.catalog.get_monster_definition(template_id)
        monster = game.MonsterState(template_id=template_id, max_hp=definition.max_hp, hp=0)
        return self.session._named_boss_extra_rows(monster, definition)

    def test_both_tail_beast_bosses_drop_twenty_money_bags_of_one_hundred_thousand(self):
        for template_id in (6_000_000, 5_200_047):
            bags = [row for row in self.rows_for(template_id) if row.get('kind') == 'money']
            self.assertEqual([row['count'] for row in bags], [100_000] * 20)

    def test_every_pool_prize_is_a_real_item(self):
        ids = [item_id for item_id, *_ in game.TAIL_BEAST_PRIZE_POOL]
        self.assertEqual([i for i in ids if self.catalog.get_item_definition(i) is None], [])

    def test_each_kill_draws_twenty_five_different_prizes_from_the_pool(self):
        pool = {item_id for item_id, *_ in game.TAIL_BEAST_PRIZE_POOL}
        for template_id in (6_000_000, 5_200_047):
            prizes = [row['itemId'] for row in self.rows_for(template_id) if 'itemId' in row]
            self.assertEqual((len(prizes), len(set(prizes)), set(prizes) <= pool), (25, 25, True))

    def test_the_draw_differs_between_kills(self):
        draws = {frozenset(row['itemId'] for row in self.rows_for(6_000_000) if 'itemId' in row) for _ in range(10)}
        self.assertGreater(len(draws), 1)


if __name__ == '__main__':
    unittest.main()
