"""一键开启: the points of a gate open in order, each attempt paying its 查克拉精华 and rolling its own rate."""
from pathlib import Path
from unittest.mock import Mock
import socket
import tempfile
import unittest

import fake_flash_server as game

POINT_COST = 500            # every list-0 point costs this
POINTS_PER_GATE = 24
GATE = 0


class OpenAllMaiPointsTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='open-all-mai-')
        self.connection = socket.socket()
        self.connection.bind(('127.0.0.1', 0))
        self.store = game.SinglePlayerStore(Path(self.temp.name) / 'test.json')
        self.session = game.FakeFlashSession(self.connection, ('127.0.0.1', 0), '127.0.0.1', store=self.store)
        self.session.send_text = Mock()
        self.session._send_all_stats = Mock()
        self.session._grant_experience = Mock()
        self.session.random = Mock(randrange=Mock(return_value=0))      # every attempt succeeds

    def tearDown(self):
        self.store.flush_background_writes()
        self.connection.close()
        self.temp.cleanup()

    def opened(self, gate=GATE):
        return self.store.state.progression.stage_progress.get(f'八门:0:{gate}', 0)

    def test_the_points_open_in_order_and_each_is_paid(self):
        self.session.character.zq = POINT_COST * 5
        self.session._open_all_mai_points(GATE)
        self.assertEqual((self.opened(), self.session.character.zq), (5, 0))

    def test_a_full_purse_opens_the_whole_gate(self):
        self.session.character.zq = POINT_COST * POINTS_PER_GATE * 2
        self.session._open_all_mai_points(GATE)
        self.assertEqual((self.opened(), self.opened(1)), (POINTS_PER_GATE, 0))

    def test_the_overview_opens_gate_after_gate(self):
        self.session.character.zq = POINT_COST * (POINTS_PER_GATE + 3)
        self.session._open_all_mai_points(-1)
        self.assertEqual((self.opened(0), self.opened(1)), (POINTS_PER_GATE, 3))

    def test_a_failed_attempt_is_paid_for_and_tried_again(self):
        self.session.character.zq = POINT_COST * 4
        self.session.random.randrange.side_effect = [99, 99, 0, 0]      # two failures, then two successes
        self.session._open_all_mai_points(GATE)
        self.assertEqual((self.opened(), self.session.character.zq), (2, 0))

    def test_the_request_with_point_id_minus_one_is_read_as_open_all(self):
        self.session.character.zq = POINT_COST
        self.session._attempt_mai_point(['2', str(GATE), '-1', '0'])
        self.assertEqual(self.opened(), 1)


if __name__ == '__main__':
    unittest.main()
