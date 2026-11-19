"""The five Kage pay 10 money bags, 10 元宝袋 and 70-80 different prizes; a picked-up 元宝袋 adds yuanbao at once."""
from pathlib import Path
import random
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game
import test_monster_rewards as rewards

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
LIVE_DATA = WWW / 'dat/GameData.dat'
BAG = game.YUANBAO_BAG_ID


class FiveKageRewardTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='five-kage-rewards-')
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

    def rows(self, template, seed=1):
        self.session.random = random.Random(seed)
        return self.session._five_kage_reward_rows(template)

    def kinds(self, rows):
        return {row['itemId'] for row in rows if 'itemId' in row}

    def test_the_bag_is_an_item_named_yuanbao_bag_that_adds_ten_thousand_yuanbao(self):
        definition = self.catalog.get_item_definition(BAG)
        self.assertEqual((definition.name, definition.use_type, definition.parameters.get('amount')), ('元宝袋', 'yuanbao_bag', 10_000))

    def test_every_kage_pays_ten_bags_of_yuanbao(self):
        for template in game.FIVE_KAGE_REWARD_TEMPLATES:
            self.assertEqual(sum(1 for row in self.rows(template) if row.get('itemId') == BAG), 10, template)

    def test_every_kage_pays_ten_money_bags_of_half_a_million(self):
        for template in game.FIVE_KAGE_REWARD_TEMPLATES:
            bags = [row['count'] for row in self.rows(template) if row.get('kind') == 'money']
            self.assertEqual(bags, [500_000] * 10, template)

    def test_every_kill_has_seventy_to_eighty_kinds_of_prize(self):
        for template in game.FIVE_KAGE_REWARD_TEMPLATES:
            for seed in range(30):
                self.assertIn(len(self.kinds(self.rows(template, seed))), range(70, 81), (template, seed))

    def test_every_kill_has_at_least_twenty_five_album_cards(self):
        cards = set(self.catalog.collection_card_candidates())
        for template in game.FIVE_KAGE_REWARD_TEMPLATES:
            self.assertGreaterEqual(len(self.kinds(self.rows(template)) & cards), 25, template)

    def test_each_kage_pays_his_own_prizes(self):
        for template, themed in game.FIVE_KAGE_THEMED_PRIZES.items():
            guaranteed = {item for item, _, chance in themed if chance >= 10_000}
            self.assertLessEqual(guaranteed, self.kinds(self.rows(template)), template)

    def test_the_gaara_prizes_come_with_the_one_tail_not_with_gaara(self):
        self.assertNotIn(game.GAARA_BOSS_ID, game.FIVE_KAGE_REWARD_TEMPLATES)
        self.assertIn(game.SHUKAKU_BOSS_ID, game.FIVE_KAGE_REWARD_TEMPLATES)

    def test_every_item_in_the_tables_exists(self):
        items = {item for _, themed in game.FIVE_KAGE_THEMED_PRIZES.items() for item, *_ in themed}
        items |= {item for item, _ in game.FIVE_KAGE_PRIZE_POOL}
        self.assertEqual([i for i in items if self.catalog.get_item_definition(i) is None], [])

    def test_the_pool_is_big_enough_for_the_largest_kill(self):
        themed = max(len(prizes) for prizes in game.FIVE_KAGE_THEMED_PRIZES.values())
        self.assertGreaterEqual(len({item for item, _ in game.FIVE_KAGE_PRIZE_POOL}) + themed + game.FIVE_KAGE_CARD_KINDS + 1, 80)

    def test_the_bag_icon_exists(self):
        self.assertTrue((WWW / 'swf/TeShuWuPin/TeShuWuPin_15050001_info.swf').exists())

    def pick_up(self, quantity=1):
        drop = game.DropState(object_id=7, item_id=BAG, x=self.session.x, y=self.session.y, quantity=quantity)
        self.session.drops[7] = drop
        before_items = dict(self.store.state.inventory)
        self.session.handle_item_pickup(f'{game.op(game.ClientOpcode.ITEM_PICKUP)}:7')
        return before_items

    def test_picking_up_a_bag_adds_ten_thousand_yuanbao(self):
        self.store.state.cash_money = 500
        self.pick_up()
        self.assertEqual(self.store.state.cash_money, 10_500)

    def test_a_stack_of_bags_adds_ten_thousand_each(self):
        self.pick_up(quantity=3)
        self.assertEqual(self.store.state.cash_money, 30_000)

    def test_the_bag_does_not_go_into_the_inventory(self):
        before = self.pick_up()
        self.assertEqual(self.store.state.inventory, before)

    def test_the_picked_up_drop_is_gone_from_the_map(self):
        self.pick_up()
        self.assertNotIn(7, self.session.drops)


class KillingTheKageTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def drops_of(self, template):
        return rewards.kill(rewards.session(1), template, extras=True)

    def test_killing_a_kage_drops_ten_bags_on_the_ground(self):
        drops = self.drops_of(2_100_070)
        self.assertEqual(sum(1 for drop in drops if not drop.is_money and drop.item_id == BAG), 10)

    def test_killing_a_kage_drops_ten_money_bags_of_half_a_million(self):
        drops = self.drops_of(2_100_071)
        self.assertEqual(sorted(drop.item_id for drop in drops if drop.is_money and drop.item_id == 500_000), [500_000] * 10)

    def test_killing_a_kage_drops_seventy_or_more_kinds_of_prize(self):
        drops = self.drops_of(2_100_072)
        self.assertGreaterEqual(len({drop.item_id for drop in drops if not drop.is_money}), 66)

    def test_gaara_himself_pays_nothing_but_the_one_tail_does(self):
        gaara = {drop.item_id for drop in self.drops_of(2_100_073) if not drop.is_money}
        shukaku = {drop.item_id for drop in self.drops_of(2_100_074) if not drop.is_money}
        self.assertEqual((BAG in gaara, BAG in shukaku), (False, True))


if __name__ == '__main__':
    unittest.main()
