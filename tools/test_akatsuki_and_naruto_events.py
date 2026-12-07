"""晓组织出没: the member attacks by himself, only his defeat is announced; 漩涡鸣人: schedule and 尾兽徽章 drop."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import Mock, patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
BADGE = 1_410_001


class AkatsukiAndNarutoEventTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def event(self, event_id):
        return next(e for e in self.catalog.scheduled_monster_events() if e['id'] == event_id)

    def test_the_akatsuki_member_attacks_players_and_has_no_appearance_notice(self):
        akatsuki = self.event(game.AKATSUKI_EVENT_ID)
        self.assertEqual((akatsuki['firstAttack'], akatsuki['beginNotice']), (1, ''))

    def test_the_appearance_of_the_akatsuki_member_is_not_announced(self):
        session = game.FakeFlashSession.__new__(game.FakeFlashSession)
        session.world_state = Mock(scheduled_rounds={})
        session._broadcast_scrolling_announcement = Mock()
        session._announce_random_boss_round(game.AKATSUKI_EVENT_KEY, 'round', (2_100_148,), (100_000_000,))
        session._broadcast_scrolling_announcement.assert_not_called()

    def test_the_naruto_trial_comes_four_times_a_day(self):
        self.assertEqual(self.event(game.NARUTO_TRIAL_EVENT_ID)['times'],
                         ((9, 0, 0), (11, 30, 0), (13, 30, 0), (18, 30, 0)))

    def test_only_the_naruto_trial_boss_can_drop_the_tail_beast_badge(self):
        self.assertEqual(game.TAIL_BEAST_BADGE_DROPS, {game.NARUTO_TRIAL_BOSS_ID: (BADGE, 1_000)})
        self.assertEqual(self.catalog.get_item_definition(BADGE).name, '尾兽徽章')


if __name__ == '__main__':
    unittest.main()
