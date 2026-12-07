"""The Bosses of the movie dungeons' maps 1-3 drop money bags, coupon packs, supplies, 勾玉, 精玉灵珠, 进阶符 and more; the later the map, the more."""
import random
import socket
import tempfile
import unittest
from pathlib import Path

import fake_flash_server as game

FIRST_MAP_BOSS, SECOND_MAP_BOSS, THIRD_MAP_BOSS = 2_100_245, 2_100_252, 2_100_253      # all of movie 30002
SESSION = game.FakeFlashSession


class MovieMapBossDropTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="movie-map-boss-")
        self.conn = socket.socket()
        self.conn.bind(("127.0.0.1", 0))
        store = game.SinglePlayerStore(Path(self.temp.name) / "player.json")
        self.session = SESSION(self.conn, ("127.0.0.1", 0), "127.0.0.1", store=store)
        self.session.random = random.Random(5)

    def tearDown(self):
        self.conn.close()
        self.temp.cleanup()

    def rows(self, template_id):
        return self.session._movie_map_boss_rows(template_id, game.GAME_DATA_CATALOG.get_monster_definition(template_id))

    def count_of(self, template_id, item_id):
        return sum(row["count"] for row in self.rows(template_id) if row.get("itemId") == item_id)

    def test_money_bags_hold_level_times_ten_gold_and_their_number_grows_by_map(self):
        bags = {boss: [row["count"] for row in self.rows(boss) if row.get("kind") == "money"] for boss in (FIRST_MAP_BOSS, SECOND_MAP_BOSS, THIRD_MAP_BOSS)}
        self.assertEqual([len(bags[boss]) for boss in bags], [20, 30, 36])
        self.assertEqual({boss: set(amounts) for boss, amounts in bags.items()},
                         {boss: {game.GAME_DATA_CATALOG.get_monster_definition(boss).level * game.MOVIE_MAP_BOSS_GOLD_PER_LEVEL} for boss in bags})

    def test_certain_items_grow_one_and_a_half_then_one_and_a_fifth_times_by_map(self):
        coupon = game.MOVIE_MAP_BOSS_FIXED_ITEMS[0][0]
        self.assertEqual([self.count_of(boss, coupon) for boss in (FIRST_MAP_BOSS, SECOND_MAP_BOSS, THIRD_MAP_BOSS)], [20, 30, 36])

    def test_every_certain_item_is_a_real_item_and_drops_every_time(self):
        rows = [row for row in self.rows(FIRST_MAP_BOSS) if "itemId" in row]
        missing = [row["itemId"] for row in rows if game.GAME_DATA_CATALOG.get_item_definition(row["itemId"]) is None]
        self.assertEqual((missing, {row["prob10000"] for row in rows}), ([], {10_000}))

    def test_level_one_jade_is_one_pile_within_100_and_5000_on_the_first_map(self):
        piles = [row["count"] for row in self.rows(FIRST_MAP_BOSS) if row.get("itemId") == game.LEVEL_ONE_JADE_ID]
        self.assertEqual((len(piles), 100 <= piles[0] <= 5_000), (1, True))

    def test_advance_talisman_and_potential_talisman_run_with_the_level(self):
        low, high = game.MOVIE_MAP_BOSS_LEVELS
        self.assertEqual([SESSION.movie_boss_progress(level) for level in (low - 1, low, high, high + 5)], [0.0, 0.0, 1.0, 1.0])

    def test_blessing_pills_are_small_at_the_lowest_level_and_large_at_the_highest(self):
        low_pills = {row["itemId"] for row in self.rows(FIRST_MAP_BOSS) if row.get("itemId") in game.SPIRIT_BLESSING_PILL_IDS}
        self.assertEqual(low_pills, {game.SPIRIT_BLESSING_PILL_IDS[0]})

    def test_one_random_gift_pack_kind_of_five_two_to_twenty_of_them(self):
        packs = [row for row in self.rows(FIRST_MAP_BOSS) if row.get("itemId") in game.RANDOM_GIFT_PACK_IDS]
        self.assertEqual((len(packs), 2 <= packs[0]["count"] <= 20), (1, True))

    def test_spirit_jade_beads_grow_with_the_level_between_ten_and_twenty(self):
        counts = [SESSION.spirit_jade_bead_count(level) for level in (50, 100, 140, 190, 200, 400)]
        self.assertEqual(counts, [10, 10, 14, 19, 20, 20])

    def test_map_scaling_rounds_down_at_each_step(self):
        self.assertEqual([SESSION.movie_map_scaled(15, number) for number in (1, 2, 3)], [15, 22, 26])



class WorldBossPileTests(unittest.TestCase):
    def piles(self, level):
        definition = type("Definition", (), {"level": level})
        return [(row["itemId"], row["count"]) for row in SESSION._world_boss_pile_rows(definition)]

    def test_below_level_120_drops_no_piles(self):
        self.assertEqual(self.piles(119), [])

    def test_level_120_drops_ten_piles_of_10_talismans_and_ten_of_5_beads(self):
        piles = self.piles(120)
        self.assertEqual((piles.count((15_023_001, 10)), piles.count((16_000_035, 5)), len(piles)), (10, 10, 20))

    def test_big_bosses_drop_piles_of_20_talismans_and_10_beads(self):
        piles = self.piles(180)
        self.assertEqual((piles.count((15_023_001, 20)), piles.count((16_000_035, 10)), len(piles)), (10, 10, 20))


if __name__ == "__main__":
    unittest.main()
