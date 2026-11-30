"""第一演习场: trainees attack in turn, not all at once, and fewer of them stand on the floor."""
from pathlib import Path
from types import SimpleNamespace
import socket
import tempfile
import unittest

import fake_flash_server as game

SESSION = game.FakeFlashSession


class Copy1AttackThrottleTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='copy1-throttle-')
        self.connection = socket.socket()
        self.connection.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'test.json')
        self.session = SESSION(self.connection, ('127.0.0.1', 0), '127.0.0.1', store=self.store)

    def tearDown(self):
        self.store.flush_background_writes()
        self.connection.close()
        self.temp.cleanup()

    def claim(self, now, *, jutsu=False):
        monster = SimpleNamespace(next_attack_at=0.0)
        return self.session._claim_copy1_attack_slot(monster, now, jutsu=jutsu), monster

    def test_a_second_attack_in_the_same_instant_is_refused_and_put_off_a_moment(self):
        self.claim(10.0)
        allowed, monster = self.claim(10.0)
        self.assertEqual((allowed, 10.1 <= monster.next_attack_at <= 10.3), (False, True))

    def test_the_next_attack_is_allowed_once_the_slot_time_has_passed(self):
        self.claim(10.0)
        self.assertTrue(self.claim(10.0 + SESSION.COPY1_ATTACK_SLOT_SECONDS)[0])

    def test_a_jutsu_waits_longer_than_an_ordinary_attack(self):
        self.claim(10.0, jutsu=True)
        after_slot = 10.0 + SESSION.COPY1_ATTACK_SLOT_SECONDS
        self.assertEqual((self.claim(after_slot, jutsu=True)[0], self.claim(after_slot)[0]), (False, True))

    def test_the_arena_keeps_fewer_trainees_on_the_floor_and_the_skilled_ones_swing_no_faster_than_the_rest(self):
        self.assertEqual((SESSION.COPY1_MOBS_ON_MAP, SESSION.COPY1_SKILLED_ATTACK_INTERVAL_SECONDS),
                         (30, SESSION.MONSTER_ATTACK_INTERVAL_SECONDS))


if __name__ == '__main__':
    unittest.main()
