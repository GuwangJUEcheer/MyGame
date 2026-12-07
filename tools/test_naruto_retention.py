"""Test Naruto retention and daily replacement with real GameData and disposable saves."""
import contextlib
import io
from pathlib import Path
import socket
import sys
import tempfile
import time
import unittest

import fake_flash_server as game
sys.path.insert(0, str(Path(__file__).resolve().parent / 'content_patches'))
import build_naruto_retention as patch


def epoch(day, hour, minute=0, second=0):
    return time.mktime((2026, 11, day, hour, minute, second, 0, 0, -1))


class NarutoRetentionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.original_catalog = game.GAME_DATA_CATALOG
        cls.catalog = game.GameDataCatalog(patch.CANDIDATE / 'dat/GameData.dat')
        game.GAME_DATA_CATALOG = cls.catalog

    @classmethod
    def tearDownClass(cls):
        game.GAME_DATA_CATALOG = cls.original_catalog

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='naruto-retention-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'save.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.messages = []
        self.session.send_text = self.messages.append
        self.session.send_original_packet = lambda *args: None
        self.session._trigger_editor_events = lambda *args, **kwargs: None
        self.session.entered_game = True
        self.session.line_id = 3
        self.session.character.map_id = 100010000
        self.session.character.level = 150
        self.store.state.pets.clear()
        self.session.current_map = self.catalog.get_map(100010000)
        self.session.monsters.clear()
        self.session.drops.clear()
        self.session.world_state = game.WorldMapState(self.session.monsters, self.session.drops, self.session.chests)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def sync(self, when):
        self.session._sync_monster_activity_events(when, publish=True)
        ids = self.session.world_state.scheduled_object_ids.get('monster-event:3', set())
        return [self.session.monsters[key] for key in ids if key in self.session.monsters]

    def test_schedule_is_four_daily_rounds_on_line_three(self):
        events = [row for row in self.catalog.scheduled_monster_events() if 5200017 in row['mobs']]
        self.assertEqual(len(events), 1)
        self.assertEqual((events[0]['times'], events[0]['channel'], events[0]['duration']), (((9,0,0),(11,30,0),(13,30,0),(18,30,0)),3,86400))

    def test_surviving_naruto_keeps_identity_and_hp_past_old_timeout_and_midnight(self):
        unit, = self.sync(epoch(15,18,30))
        unit.hp -= 1234
        for when in (epoch(15,20,30), epoch(16,0), epoch(16,8,59,59)):         # the next round is 9:00
            units = self.sync(when)
            self.assertEqual(len(units), 1)
            self.assertIs(units[0], unit)
            self.assertEqual(unit.hp, unit.max_hp - 1234)

    def test_next_round_replaces_old_naruto_once_with_full_health(self):
        old, = self.sync(epoch(15,18,30))
        old.hp -= 1234
        new, = self.sync(epoch(16,18,30))
        self.assertIsNot(new, old)
        self.assertEqual(new.hp, new.max_hp)
        self.assertFalse(self.session._monster_is_active(old))
        same, = self.sync(epoch(16,18,31))
        self.assertIs(same, new)
        self.assertEqual(sum(unit.template_id == 5200017 for unit in self.session.monsters.values()), 1)

    def test_killed_naruto_stays_dead_until_next_round_without_duplicate_rewards(self):
        unit, = self.sync(epoch(15,18,30))
        unit.hp = 0
        with contextlib.redirect_stdout(io.StringIO()):
            self.session._handle_monster_killed(unit)
            count = len(self.session.drops)
            self.session._handle_monster_killed(unit)
        self.assertEqual(len(self.session.drops), count)
        for when in (epoch(15,21), epoch(16,8,59,59)):
            self.sync(when)
            self.assertFalse(any(monster.hp > 0 for monster in self.session.monsters.values() if monster.template_id == 5200017))
        new, = self.sync(epoch(16,9,0))
        self.assertGreater(new.hp, 0)

    def test_first_visit_after_old_timeout_still_finds_naruto_only_on_correct_line(self):
        unit, = self.sync(epoch(15,23))
        self.assertEqual(unit.template_id, 5200017)
        for line in (1,2):
            self.session.line_id = line
            self.session.monsters.clear()
            self.session.world_state = game.WorldMapState(self.session.monsters, self.session.drops, self.session.chests)
            self.assertFalse(self.sync(epoch(15,23)))

    def test_only_naruto_duration_changes_in_game_data(self):
        before = patch.amf.Parser((patch.BASELINE / 'GameData.dat').read_bytes()).value()
        after = patch.amf.Parser((patch.CANDIDATE / 'dat/GameData.dat').read_bytes()).value()
        old_root, new_root = dict(before.dynamic), dict(after.dynamic)
        self.assertEqual(set(old_root), set(new_root))
        for key in old_root.keys() - {'Huodong'}:
            self.assertEqual(patch.amf.write(old_root[key]), patch.amf.write(new_root[key]), key)
        old_events = game.GameDataCatalog(patch.BASELINE / 'GameData.dat').huodong_config('monster')
        new_events = self.catalog.huodong_config('monster')
        for key, value in old_events.items():
            expected = dict(value)
            if key in ('8','9','10'):
                expected['lastTime'] = 86400
            self.assertEqual(new_events[key], expected, key)
        old_h, new_h = dict(old_root['Huodong'].dynamic), dict(new_root['Huodong'].dynamic)
        for key in old_h.keys() - {'monster'}:
            self.assertEqual(patch.amf.write(old_h[key]), patch.amf.write(new_h[key]), key)


if __name__ == '__main__':
    unittest.main()
