"""真一尾 .. 真十尾徽章: each stage doubles the 十尾徽章's attributes and costs N of every 尾兽徽章打造石."""
import contextlib
import io
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import Mock, patch

import fake_flash_server as game

WWW = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
TEN_TAILS = game.TEN_TAIL_BADGE_ID
TRUE_BADGES = [TEN_TAILS + stage for stage in range(1, 11)]
STONES = game.TAIL_BADGE_STONE_IDS
CATALOG = game.GameDataCatalog(WWW / 'dat/GameData.dat')


def attributes(item_id):
    return dict(CATALOG.get_equipment_definition(item_id).additional_attributes)


class TrueTailBadgeDataTests(unittest.TestCase):
    def test_there_are_ten_named_badges_in_the_badge_slot(self):
        names = [CATALOG.get_item_definition(item_id).name for item_id in TRUE_BADGES]
        positions = {CATALOG.get_equipment_definition(item_id).position for item_id in TRUE_BADGES}
        self.assertEqual((names, positions), ([f'真{n}尾徽章' for n in '一二三四五六七八九十'], {game.EquipmentPosition.BADGE}))

    def test_the_ten_tails_badge_leads_into_the_first_and_the_chain_ends_at_the_tenth(self):
        chain = [CATALOG.get_equipment_definition(item_id).next_item_id for item_id in (TEN_TAILS, *TRUE_BADGES)]
        self.assertEqual(chain, [*TRUE_BADGES, 0])

    def test_every_stage_has_twice_the_attributes_of_the_one_before(self):
        before = attributes(TEN_TAILS)
        for item_id in TRUE_BADGES:
            now = attributes(item_id)
            self.assertEqual(now, {kind: value * 2 for kind, value in before.items()}, item_id)
            before = now

    def test_the_first_is_twice_the_ten_tails_and_the_last_is_1024_times(self):
        ten = attributes(TEN_TAILS)
        self.assertEqual((attributes(TRUE_BADGES[0]), attributes(TRUE_BADGES[-1])),
                         ({kind: value * 2 for kind, value in ten.items()}, {kind: value * 1024 for kind, value in ten.items()}))

    def test_the_window_offers_each_stage_with_the_stage_number_as_the_count(self):
        rows = CATALOG.get_equipment_system_config('huiZhangStageUp')
        shown = [(rows[str(TEN_TAILS + index)]['needItemId'], rows[str(TEN_TAILS + index)]['needItemCnt']) for index in range(10)]
        self.assertEqual(shown, [(STONES[-1], count) for count in range(1, 11)])
        self.assertNotIn(str(TRUE_BADGES[-1]), rows)

    def test_the_icons_exist_and_the_text_says_what_the_next_stage_needs(self):
        missing = [i for i in TRUE_BADGES if not (WWW / f'swf/ZhuangBei/ZhuangBei_0{i}_info.swf').exists()]
        self.assertEqual(missing, [])
        self.assertIn('各3个', CATALOG.get_item_definition(TRUE_BADGES[1]).description)


class TrueTailBadgeUpgradeTests(unittest.TestCase):
    def setUp(self):
        self.patch = patch.object(game, 'GAME_DATA_CATALOG', CATALOG)
        self.patch.start()
        self.temp = tempfile.TemporaryDirectory()
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        session = self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        session.entered_game = True
        for name in ('send_text', 'send_original_packet', '_send_stats', '_send_all_stats', '_send_system_chat', '_send_character_notice',
                     '_send_inventory_add', '_send_inventory_update', '_send_inventory_clear', '_broadcast_rare_event'):
            setattr(session, name, Mock())
        self.store.state.inventory.clear()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()
        self.patch.stop()

    def give(self, item_id, quantity=1, slot=None):
        slot = slot or max([0, *self.store.state.inventory]) + 1
        self.store.state.inventory[slot] = game.InventoryItem(item_id=item_id, slot=slot, quantity=quantity)
        return self.store.state.inventory[slot]

    def stones(self, each):
        for stone in STONES:
            self.give(stone, each)

    def left(self, stone):
        return sum(i.quantity for i in self.store.state.inventory.values() if i.item_id == stone)

    def upgrade(self, badge):
        with contextlib.redirect_stdout(io.StringIO()):
            self.session._stage_up_badge(badge.slot)

    def test_the_ten_tails_badge_becomes_the_first_true_badge_for_one_of_each_stone(self):
        badge = self.give(TEN_TAILS, slot=1)
        self.stones(3)
        self.upgrade(badge)
        self.assertEqual((badge.item_id, [self.left(stone) for stone in STONES]), (TRUE_BADGES[0], [2] * 10))

    def test_the_stage_n_costs_n_of_each_stone(self):
        for stage in (2, 5, 9, 10):
            self.store.state.inventory.clear()
            badge = self.give(TEN_TAILS + stage - 1, slot=1)
            self.stones(stage + 1)
            self.upgrade(badge)
            self.assertEqual((badge.item_id, [self.left(stone) for stone in STONES]), (TEN_TAILS + stage, [1] * 10), stage)

    def test_missing_even_one_kind_changes_nothing(self):
        badge = self.give(TEN_TAILS + 8, slot=1)               # 真八尾 -> 真九尾 needs nine of each
        self.stones(9)
        self.store.state.inventory = {slot: item for slot, item in self.store.state.inventory.items() if item.item_id != STONES[3]}
        self.give(STONES[3], 8)
        self.upgrade(badge)
        self.assertEqual((badge.item_id, [self.left(stone) for stone in STONES]), (TEN_TAILS + 8, [9, 9, 9, 8, 9, 9, 9, 9, 9, 9]))

    def test_the_last_true_badge_cannot_go_further(self):
        badge = self.give(TRUE_BADGES[-1], slot=1)
        self.stones(20)
        self.upgrade(badge)
        self.assertEqual((badge.item_id, self.left(STONES[0])), (TRUE_BADGES[-1], 20))

    def test_the_old_stages_still_cost_the_single_stone_of_the_data(self):
        badge = self.give(1_410_010, slot=1)                   # 九尾徽章 -> 十尾徽章 takes one 十尾徽章打造石
        self.give(STONES[9], 2)
        self.give(STONES[0], 5)
        self.upgrade(badge)
        self.assertEqual((badge.item_id, self.left(STONES[9]), self.left(STONES[0])), (TEN_TAILS, 1, 5))


if __name__ == '__main__':
    unittest.main()
