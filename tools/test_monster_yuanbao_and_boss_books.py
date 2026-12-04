"""Ordinary monsters sometimes pay yuanbao (shown as a yellow +N); world and elite-copy Bosses drop skill books."""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock
import socket
import tempfile
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG


class MonsterYuanbaoAndBossBookTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='yuanbao-books-')
        self.connection = socket.socket()
        self.connection.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'test.json')
        self.session = game.FakeFlashSession(self.connection, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.session.send_text = Mock()
        self.session.random = Mock(randrange=Mock(return_value=0), randint=Mock(side_effect=lambda low, high: (low, high)))

    def tearDown(self):
        self.store.flush_background_writes()
        self.connection.close()
        self.temp.cleanup()

    def roll(self, level, *, boss=False, mutant=False, chance_roll=0):
        self.session.random.randrange.return_value = chance_roll
        monster = SimpleNamespace(elite_affixes=(object(),) if mutant else ())
        return self.session._roll_monster_yuanbao(monster, SimpleNamespace(level=level, boss=boss))

    def test_the_payout_range_rises_by_five_every_fifteen_levels(self):
        self.session.random.randint.side_effect = lambda low, high: low * 1000 + high
        self.assertEqual([self.roll(level) for level in (1, 15, 16, 30, 31, 45, 46)],
                         [1_005, 1_005, 5_010, 5_010, 10_015, 10_015, 15_020])

    def test_a_mutant_pays_five_times(self):
        self.session.random.randint.side_effect = lambda low, high: high
        self.assertEqual((self.roll(10), self.roll(10, mutant=True)), (5, 25))

    def test_most_kills_pay_nothing(self):
        self.assertEqual(self.roll(10, chance_roll=game.MONSTER_YUANBAO_CHANCE_PER_10K), 0)

    def test_a_boss_pays_no_kill_yuanbao(self):
        self.assertEqual(self.roll(10, boss=True), 0)

    def test_the_yuanbao_goes_to_the_purse(self):
        self.session.random.randint.side_effect = lambda low, high: high
        before = self.store.state.cash_money
        self.session._grant_monster_yuanbao(SimpleNamespace(elite_affixes=()), SimpleNamespace(level=10, boss=False))
        self.assertEqual(self.store.state.cash_money - before, 5)

    def test_the_book_pools_keep_the_forbidden_books_apart(self):
        world, family, forbidden = game.boss_book_pools()
        self.assertEqual((len(world), len(family), len(forbidden), set(forbidden) & (set(world) | set(family))), (18, 11, 14, set()))

    def test_a_boss_rolls_one_shared_ten_percent_book_and_a_separate_eight_percent_elemental_book(self):
        self.session.random.choice = Mock(side_effect=lambda books: books[0])
        rows = self.session._boss_skill_book_rows()
        self.assertEqual([row['prob10000'] for row in rows], [1_000, 800])

    def test_the_shared_book_is_drawn_from_six_kinds_pet_to_reincarnation(self):
        self.session.random.choice = Mock(side_effect=lambda options: options[0])
        first = self.session._boss_skill_book_rows()[0]['itemId']
        self.session.random.choice = Mock(side_effect=lambda options: options[-1])
        last = self.session._boss_skill_book_rows()[0]['itemId']
        self.assertEqual((first in game.pet_book_pool(), last in game.reincarnation_book_pool()), (True, True))

    def test_reincarnation_and_special_books_are_not_also_in_the_forbidden_kind(self):
        self.session.random.choice = Mock(side_effect=lambda options: options[3] if options and isinstance(options[0], tuple) else options[-1])
        forbidden_pick = self.session._boss_skill_book_rows()[0]['itemId']
        self.assertEqual({forbidden_pick} & (set(game.special_book_pool()) | set(game.reincarnation_book_pool())), set())

    def test_the_consecration_hammer_costs_9000_in_the_summoning_tab_of_the_mall(self):
        hammer = game.CONSECRATION_HAMMER_ID
        listed = CATALOG.cash_shop_item_ids_by_category()[int(game.CashShopCategory.SUMMONING)]
        price = game.cash_shop_default_price(CATALOG.get_item_definition(hammer), int(game.CashShopCategory.SUMMONING))
        self.assertEqual((hammer in listed, price), (True, 9_000))

    def test_pet_books_cost_3000_in_the_summoning_tab_of_the_mall(self):
        book = game.pet_book_pool()[0]
        listed = CATALOG.cash_shop_item_ids_by_category()[int(game.CashShopCategory.SUMMONING)]
        price = game.cash_shop_default_price(CATALOG.get_item_definition(book), int(game.CashShopCategory.SUMMONING))
        self.assertEqual((book in listed, price), (True, 3_000))

    def test_every_pooled_book_is_a_skill_book(self):
        books = [book for pool in game.boss_book_pools() for book in pool]
        self.assertEqual({CATALOG.get_item_definition(book).section for book in books}, {'JiNengShu'})


if __name__ == '__main__':
    unittest.main()
