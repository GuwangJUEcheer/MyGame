"""The 200-node ChengJiu table (patched in memory by add_achievements_to_200) and the server logic behind its new metrics."""
from pathlib import Path
import json
import socket
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import add_achievements_to_200 as expansion  # noqa: E402
import fake_flash_server as game  # noqa: E402

LIVE = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated'
PURPLE, ORANGE = 4, 5
WEAPON_130 = 1_010_081


class AchievementExpansionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        raw = (LIVE / 'dat/GameData.dat').read_bytes()
        manifest = json.loads((LIVE / 'nya211-gamedata-authority.json').read_text(encoding='utf-8'))
        data = raw if expansion.MARKER in manifest['projectOverlays'] else expansion.patch(raw, manifest)[0]
        cls.directory = tempfile.TemporaryDirectory(prefix='achievement-200-')
        path = Path(cls.directory.name) / 'GameData.dat'
        path.write_bytes(data)
        cls.catalog = game.GameDataCatalog(path)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()
        cls.directory.cleanup()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='achievement-200-save-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.state = self.store.state
        self.state.pets.clear()
        self.state.inventory.clear()
        self.sent = []
        self.session._send_native_server_message = lambda text, kind=0: self.sent.append(text)
        self.session.send_text = lambda text: self.sent.append(text)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def definitions(self):
        return [d for tab in self.catalog.achievement_tab_ids for d in self.catalog.achievement_definitions(tab)]

    def gained(self, condition_type):
        return [d.target_value for d in self.definitions() if d.condition_type == condition_type and self.session._achievement_is_gained(d)]

    def test_table_has_200_contiguous_nodes_and_163_of_them_can_be_completed(self):
        definitions = self.definitions()
        self.assertEqual(len(definitions), 200)
        self.assertEqual({tab: len(self.catalog.achievement_definitions(tab)) for tab in self.catalog.achievement_tab_ids}, {1: 14, 2: 51, 3: 47, 4: 47, 5: 41})
        completable = [d for d in definitions if self.session._achievement_value(d) is not None]
        self.assertEqual(len(completable), 163)

    def test_one_metric_serves_every_threshold_of_a_milestone_family(self):
        self.state.character.level = 150
        self.assertEqual(self.gained('DENG_JI'), [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 110, 120, 130, 140, 150])

    def test_worn_gear_tiers_count_pieces_at_or_above_the_tier(self):
        for slot in range(-1, -13, -1):
            self.state.inventory[slot] = game.InventoryItem(WEAPON_130, slot)
        self.assertEqual(self.gained('EQUIP_LEVEL_MAX'), [120, 130])
        self.assertEqual(self.gained('EQUIP_LEVEL_SET'), [12])      # 全身130 yes, 全身160 no

    def test_purple_quality_includes_orange(self):
        self.state.inventory[-1] = game.InventoryItem(1_010_061, -1, aptitude=ORANGE)
        self.assertEqual(self.gained('WU_QI_PING_ZHI'), [1])
        self.state.inventory[-1].aptitude = 3
        self.session.store.state.progression.notified_achievements.clear()
        self.assertEqual(self.gained('WU_QI_PING_ZHI'), [])

    def test_pk_reputation_counts_the_lifetime_shengwang_total(self):
        self.state.character.shengwang = 120
        self.assertEqual(self.gained('ZHAN_CHANG_SHENG_WANG'), [1, 50, 120])

    def test_login_days_count_once_per_utc8_day(self):
        self.session._record_login_day()
        self.session._record_login_day()
        self.assertEqual(self.state.progression.login_days_total, 1)
        self.state.progression.login_days_last_date = '2000-01-01'
        self.session._record_login_day()
        self.assertEqual(self.state.progression.login_days_total, 2)

    def test_arena_rank_one_is_the_best_score_and_the_default_rank_is_not_in_the_top_100(self):
        self.assertEqual(self.gained('ARENA_RANK_SCORE'), [])
        self.state.progression.arena_rank = 100
        self.assertEqual(self.gained('ARENA_RANK_SCORE'), [901])

    def test_many_completions_at_once_give_one_summary_but_every_record_and_reward(self):
        self.state.character.level = 150
        self.session.entered_game = True
        self.session._refresh_achievement_completion_notices(notify=True)
        recorded = len(self.state.progression.notified_achievements)
        self.assertGreater(recorded, game.ACHIEVEMENT_NOTICE_BATCH_LIMIT)
        self.assertEqual(sum('成就系统更新' in text for text in self.sent), 1)
        self.assertFalse(any(text.startswith(f'{game.op(game.ServerOpcode.CHENG_JIU)}:2:') for text in self.sent))
        rewarded = list(self.state.progression.rewarded_achievements)
        self.session._refresh_achievement_completion_notices(notify=True)
        self.assertEqual(self.state.progression.rewarded_achievements, rewarded)

    def test_a_single_new_completion_is_announced_the_usual_way(self):
        self.state.progression.visited_maps = list(range(10))
        self.session.entered_game = True
        self.session._refresh_achievement_completion_notices(notify=True)
        self.assertTrue(any(f'{game.op(game.ServerOpcode.CHENG_JIU)}:2:' in text for text in self.sent))


if __name__ == '__main__':
    unittest.main()
