"""仙人兜 raises the four Edo Tensei Kage when he notices a player."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import Mock

import fake_flash_server as game

SAGE_KABUTO, EDO_KAGE = game.SAGE_KABUTO_ID, game.EDO_KAGE_IDS


class SageKabutoSummonTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='sage-kabuto-')
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'player.json')
        self.session = game.FakeFlashSession(self.sock, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.session._is_wild_boss = lambda monster, definition: True
        self.session._spawn_second_phase_body = Mock()
        self.session._broadcast_scrolling_announcement = Mock()

    def tearDown(self):
        self.store.flush_background_writes()
        self.session._outbound_stop.set()
        self.session._outbound_queue.put(None)
        self.sock.close()
        self.temp.cleanup()

    def notice(self, monster, noticed=True):
        self.session._update_notice_summon(monster, noticed)

    def test_he_raises_the_four_kage_when_he_notices_a_player(self):
        self.notice(game.MonsterState(template_id=SAGE_KABUTO, max_hp=100, hp=100))
        called = [call.args[0] for call in self.session._spawn_second_phase_body.call_args_list]
        self.assertEqual(called, list(EDO_KAGE))

    def test_the_kage_stand_two_on_each_side_of_him(self):
        self.notice(game.MonsterState(template_id=SAGE_KABUTO, max_hp=100, hp=100))
        offsets = [call.args[2] for call in self.session._spawn_second_phase_body.call_args_list]
        self.assertEqual(offsets, [-540, -270, 270, 540])

    def test_they_do_not_come_again_while_one_of_them_still_stands(self):
        self.session.monsters = {1: game.MonsterState(template_id=EDO_KAGE[0], max_hp=100, hp=100)}
        self.notice(game.MonsterState(template_id=SAGE_KABUTO, max_hp=100, hp=100))
        self.session._spawn_second_phase_body.assert_not_called()

    def test_the_raised_kage_keep_shields_and_pay_like_field_bosses(self):
        self.assertTrue(set(EDO_KAGE) <= set(game.FOUR_WAR_BOSS_IDS) and set(EDO_KAGE) <= set(game.FIELD_BOSS_REWARDS))

    def test_he_pays_like_a_kage(self):
        self.assertIn(SAGE_KABUTO, game.FIVE_KAGE_REWARD_TEMPLATES)


if __name__ == '__main__':
    unittest.main()
