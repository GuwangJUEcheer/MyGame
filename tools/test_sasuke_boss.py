"""佐助的试炼: three phases that grow, three rounds a day, phase three paying five times phase two."""
from pathlib import Path
import random
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
PHASE_ONE, PHASE_TWO, PHASE_THREE = 5_200_200, 5_200_201, 5_200_202


class SasukeBossTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()
        cls.event = next(event for event in cls.catalog.scheduled_monster_events() if event['phaseTemplates'] == (PHASE_ONE, PHASE_TWO, PHASE_THREE))

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='sasuke-boss-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.session.random = random.Random(5)

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def definition(self, template_id):
        return self.catalog.get_monster_definition(template_id)

    def test_hp_doubles_from_phase_to_phase(self):
        hp = [self.definition(phase).max_hp for phase in (PHASE_ONE, PHASE_TWO, PHASE_THREE)]
        self.assertEqual(hp[1:], [hp[0] * 2, hp[0] * 4])

    def skills_of(self, template_id):
        return {attack.skill_id: attack.probability for attack in self.definition(template_id).attacks}

    def test_phase_two_attack_is_twenty_times_phase_one(self):
        self.assertEqual(self.definition(PHASE_TWO).attack, self.definition(PHASE_ONE).attack * 20)

    def test_phase_three_attack_is_ten_times_phase_two(self):
        self.assertEqual(self.definition(PHASE_THREE).attack, self.definition(PHASE_TWO).attack * 10)

    def test_the_phases_have_their_original_attack_and_defence(self):
        stats = [(self.definition(phase).attack, self.definition(phase).defence) for phase in (PHASE_ONE, PHASE_TWO, PHASE_THREE)]
        self.assertEqual(stats, [(a * game.BOSS_STAT_PERCENT // 100, d * game.BOSS_STAT_PERCENT // 100)
                                 for a, d in [(100_000, 604), (2_000_000, 12_080), (20_000_000, 120_800)]])

    def test_phase_one_uses_fire_and_lightning_class_skills(self):
        self.assertLessEqual({1001001, 1001002, 1001003, 3001001, 3001002, 3001003}, set(self.skills_of(PHASE_ONE)))

    def test_phase_two_uses_both_curse_marks_and_fire_skills(self):
        self.assertLessEqual({3002, 3003, 1001001, 1001002, 1001003}, set(self.skills_of(PHASE_TWO)))

    def test_phase_three_adds_shinra_tensei_to_the_chibaku_tensei(self):
        self.assertLessEqual({4009, 4010}, set(self.skills_of(PHASE_THREE)))

    def test_phase_three_prefers_its_big_skills_to_the_plain_hit(self):
        weights = self.skills_of(PHASE_THREE)
        plain = weights[8000]
        self.assertTrue(all(weights[skill] > plain for skill in (4009, 4010, 3204, 3205)))

    def test_phase_three_is_level_150(self):
        self.assertEqual(self.definition(PHASE_THREE).level, 150)

    def test_the_trial_starts_three_times_a_day(self):
        self.assertEqual(self.event['times'], ((12, 30, 0), (18, 30, 0), (21, 30, 0)))

    def test_phase_three_pays_five_times_phase_two(self):
        def total(template_id):
            rows = self.session._scheduled_phase_reward_rows(self.event, template_id)
            return sum(row['count'] for row in rows if row.get('itemId') == 1_210_362) + sum(
                row['count'] for row in rows if row.get('kind') == 'money')
        self.assertEqual(total(PHASE_THREE), total(PHASE_TWO) * 5)


if __name__ == '__main__':
    unittest.main()
