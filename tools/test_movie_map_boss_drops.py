"""The Bosses of the movie dungeons' first maps drop money bags, coupon packs, supplies, one pile of level-1 勾玉 and 精玉灵珠 by level."""
import random
import socket
import tempfile
import unittest
from pathlib import Path

import fake_flash_server as game

JADE, BEAD = game.LEVEL_ONE_JADE_ID, game.SPIRIT_JADE_BEAD_ID


class MovieMapBossDropTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="movie-map-boss-")
        self.conn = socket.socket()
        self.conn.bind(("127.0.0.1", 0))
        store = game.SinglePlayerStore(Path(self.temp.name) / "player.json")
        self.session = game.FakeFlashSession(self.conn, ("127.0.0.1", 0), "127.0.0.1", store=store)
        self.session.random = random.Random(5)
        self.definition = game.GAME_DATA_CATALOG.get_monster_definition(2_100_024)       # a level-140 world Boss stands in for the level

    def tearDown(self):
        self.conn.close()
        self.temp.cleanup()

    def rows(self):
        return self.session._movie_map_boss_rows(self.definition)

    def test_twenty_money_bags_of_level_times_ten_gold(self):
        bags = [row for row in self.rows() if row.get("kind") == "money"]
        self.assertEqual((len(bags), {row["count"] for row in bags}), (20, {self.definition.level * 10}))

    def test_one_pile_of_level_one_jade_between_the_limits(self):
        piles = [row for row in self.rows() if row.get("itemId") == JADE]
        stack = game.GAME_DATA_CATALOG.get_item_definition(JADE).stack_max
        self.assertEqual((len(piles), game.LEVEL_ONE_JADE_MIN <= piles[0]["count"] <= stack), (1, True))

    def test_spirit_jade_beads_grow_with_the_level_between_ten_and_twenty(self):
        counts = [game.FakeFlashSession.spirit_jade_bead_count(level) for level in (50, 100, 140, 190, 200, 400)]
        self.assertEqual(counts, [10, 10, 14, 19, 20, 20])

    def test_every_dropped_item_is_a_real_item(self):
        missing = [row["itemId"] for row in self.rows() if "itemId" in row and game.GAME_DATA_CATALOG.get_item_definition(row["itemId"]) is None]
        self.assertEqual(missing, [])


if __name__ == "__main__":
    unittest.main()
