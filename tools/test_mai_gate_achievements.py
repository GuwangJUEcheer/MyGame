"""表·八门 achievements (Tab3 nodes 18-25) count fully opened gates of list 0, one per gate."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
GATE_TIERS = range(18, 26)


class MaiGateAchievementTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='mai-achievement-')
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

    def open_gates(self, count: int, *, stage: int = 0) -> None:
        gates = self.catalog.get_mai_list(0)['mai']
        progression = self.store.state.progression
        progression.stages['八门'] = stage
        for raw_id, gate in list(gates.items())[:count]:
            progression.stage_progress[f'八门:0:{raw_id}'] = len(gate['pts'])

    def earned_tiers(self) -> list[int]:
        definitions = self.catalog.achievement_definitions(3)
        return [d.index for d in definitions if d.index in GATE_TIERS and self.session._achievement_is_gained(d)]

    def test_three_open_gates_earn_the_first_three_tiers_whatever_the_stage(self):
        self.open_gates(3, stage=0)
        self.assertEqual(self.earned_tiers(), [18, 19, 20])

    def test_all_eight_gates_earn_every_tier_even_before_a_breakthrough(self):
        self.open_gates(8, stage=0)
        self.assertEqual(self.earned_tiers(), list(GATE_TIERS))

    def test_a_partly_opened_gate_does_not_count(self):
        gates = self.catalog.get_mai_list(0)['mai']
        raw_id, gate = next(iter(gates.items()))
        self.store.state.progression.stage_progress[f'八门:0:{raw_id}'] = len(gate['pts']) - 1
        self.assertEqual(self.earned_tiers(), [])


if __name__ == '__main__':
    unittest.main()
