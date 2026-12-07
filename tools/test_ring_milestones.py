"""日环/周环: the day's 20th ring, and every 20th ring of the week, pay 10 kinds of gift pack and yuanbao; the week's 100th adds 5 ultimate cards."""
from datetime import date
from pathlib import Path
from unittest.mock import Mock
import socket
import tempfile
import unittest

import fake_flash_server as game

CATALOG = game.GAME_DATA_CATALOG
RING_QUEST_ID = 8003
RING_END_NPC = 39


def name_of(item_id):
    return CATALOG.get_item_definition(item_id).name


class RingMilestoneTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='ring-milestones-')
        self.connection = socket.socket()
        self.connection.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'test.json')
        self.session = game.FakeFlashSession(self.connection, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.session.send_text = Mock()
        self.session.send_original_packet = Mock()
        self.session.character.level = 60

    def tearDown(self):
        self.store.flush_background_writes()
        self.connection.close()
        self.temp.cleanup()

    def milestone(self, mode, finished_before):
        state = self.store.state
        state.ring_daily_count, state.ring_weekly_count = (finished_before, 0) if mode == 'daily' else (0, finished_before)
        return self.session._ring_milestone_on_completion(mode)

    def test_the_pools_leave_out_the_growth_packs(self):
        self.assertEqual([i for i in game.ring_gift_pack_ids() if '成长' in name_of(i) or '礼包' not in name_of(i)], [])

    def test_the_card_pool_holds_only_permanent_ultimate_transform_cards(self):
        names = [name_of(i) for i in game.ring_ultimate_card_ids()]
        self.assertTrue(names and all(n.startswith('终极') and n.endswith('变身卡') for n in names))

    def test_the_20th_daily_ring_pays_ten_kinds_of_pack_and_5000_yuanbao(self):
        reward = self.milestone('daily', 19)
        packs = [item for item, _ in reward.items]
        self.assertEqual((len(set(packs)), set(packs) <= set(game.ring_gift_pack_ids()), reward.yuanbao), (10, True, 5_000))

    def test_an_earlier_daily_ring_pays_nothing_extra(self):
        self.assertIsNone(self.milestone('daily', 18))

    def test_every_20th_weekly_ring_pays_ten_kinds_of_pack_and_3000_yuanbao(self):
        rewards = [self.milestone('weekly', before) for before in (19, 39, 59, 79)]
        self.assertEqual([(len(r.items), r.yuanbao) for r in rewards], [(10, 3_000)] * 4)

    def test_the_100th_weekly_ring_adds_five_ultimate_cards(self):
        reward = self.milestone('weekly', 99)
        cards = [item for item, _ in reward.items if item in game.ring_ultimate_card_ids()]
        self.assertEqual((len(reward.items), len(set(cards)), reward.yuanbao), (15, 5, 3_000))

    def test_a_weekly_ring_between_the_milestones_pays_nothing_extra(self):
        self.assertEqual([self.milestone('weekly', before) for before in (0, 18, 20, 98)], [None] * 4)

    def test_completing_the_20th_daily_ring_puts_the_packs_in_the_bag_and_the_yuanbao_in_the_purse(self):
        state = self.store.state
        today = date.today()
        state.ring_daily_day_key, state.ring_week_key = today.isoformat(), f'{today.isocalendar()[0]}-W{today.isocalendar()[1]:02d}'
        state.ring_daily_count = 19
        state.original_quests[RING_QUEST_ID] = game.OriginalQuestProgress(state=int(game.QuestState.READY_TO_COMPLETE), finish_count=19)
        state.ring_quest_modes[RING_QUEST_ID] = 'daily'
        yuanbao_before = state.cash_money
        self.session._complete_original_quest(CATALOG.get_quest_definition(RING_QUEST_ID), RING_END_NPC)
        packs = [item for item in state.inventory.values() if item.item_id in game.ring_gift_pack_ids()]
        self.assertEqual((len(packs), state.cash_money - yuanbao_before, state.ring_daily_count), (10, 5_000, 20))


if __name__ == '__main__':
    unittest.main()
