"""A public world Boss drops one 元宝袋 that holds its level x 20 yuanbao."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game
import test_monster_rewards as rewards

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
BAG = game.YUANBAO_BAG_ID


def own_amount_bags(drops):
    return [drop for drop in drops if not drop.is_money and drop.item_id == BAG and drop.yuanbao_amount > 0]


class WorldBossBagTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def test_every_world_boss_drops_one_bag_of_its_level_times_twenty(self):
        for entry in self.catalog.wang_boss_entries():
            template = int(entry['mobId'])
            bags = own_amount_bags(rewards.kill(rewards.session(1), template, extras=True))
            level = self.catalog.get_monster_definition(template).level
            self.assertEqual([bag.yuanbao_amount for bag in bags], [level * 20], template)

    def test_the_ten_eye_items_are_the_nine_blessing_pills_and_the_lucky_charm(self):
        names = [self.catalog.get_item_definition(item).name for item in game.WORLD_BOSS_EYE_ITEM_IDS]
        self.assertEqual((len(names), names[0], all(name.startswith('写轮眼祝福丹') for name in names[1:])), (10, '写轮眼幸运符', True))

    def test_every_world_boss_kill_drops_exactly_one_unbound_eye_item(self):
        for entry in self.catalog.wang_boss_entries():
            template = int(entry['mobId'])
            drops = rewards.kill(rewards.session(1), template, extras=True)
            eye_drops = [d for d in drops if d.item_id in game.WORLD_BOSS_EYE_ITEM_IDS]
            self.assertEqual([(d.quantity, d.can_trade) for d in eye_drops], [(game.WORLD_BOSS_EYE_ITEM_COUNT, True)], template)

    def test_each_of_the_ten_eye_items_comes_up_ten_percent_of_the_time(self):
        result = rewards.session(1)
        definition = self.catalog.get_monster_definition(2_100_009)
        draws = [result._world_boss_eye_rows(definition)[0]['itemId'] for _ in range(10_000)]
        shares = {item: draws.count(item) / len(draws) for item in game.WORLD_BOSS_EYE_ITEM_IDS}
        self.assertTrue(all(0.09 <= share <= 0.11 for share in shares.values()), shares)

    def test_a_copy_boss_does_not_drop_the_world_boss_bag(self):
        result = rewards.session(9)
        result.active_copy_id = game.MICE_BOSS_COPY_ID
        self.assertEqual(own_amount_bags(rewards.kill(result, 4_400_015, extras=True)), [])


class PickingUpTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='world-boss-yuanbao-')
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

    def pick_up(self, **drop_fields):
        drop = game.DropState(object_id=7, item_id=BAG, x=self.session.x, y=self.session.y, **drop_fields)
        self.session.drops[7] = drop
        self.session.handle_item_pickup(f'{game.op(game.ClientOpcode.ITEM_PICKUP)}:7')

    def test_a_bag_with_its_own_amount_adds_that_amount(self):
        self.store.state.cash_money = 500
        self.pick_up(yuanbao_amount=3_600)
        self.assertEqual(self.store.state.cash_money, 4_100)

    def test_an_ordinary_bag_still_adds_ten_thousand(self):
        self.pick_up()
        self.assertEqual(self.store.state.cash_money, 10_000)


if __name__ == '__main__':
    unittest.main()
