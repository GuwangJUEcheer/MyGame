"""The 大蛇丸分身 shows in six maps per line, and the 火之寺 and 土之国大门 are always two of them."""
from pathlib import Path
import socket
import tempfile
import unittest
from unittest.mock import patch

import fake_flash_server as game

LIVE_DATA = Path(__file__).resolve().parents[1] / 'www/act_web_nya_208_isolated/dat/GameData.dat'
EVENT_KEY = 'monster-event:1'
FIRE_TEMPLE, EARTH_COUNTRY_GATE = 114_040_000, 113_010_000


class OrochimaruCloneMapTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = game.GameDataCatalog(LIVE_DATA)
        cls.catalog_patch = patch.object(game, 'GAME_DATA_CATALOG', cls.catalog)
        cls.catalog_patch.start()
        cls.event = cls.catalog.scheduled_monster_events()[0]

    @classmethod
    def tearDownClass(cls):
        cls.catalog_patch.stop()

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='orochimaru-maps-')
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

    def rounds(self):
        return [self.session._event_round_maps(EVENT_KEY, self.event['maps'], f'round-{n}', self.event['id'])
                for n in range(200)]

    def test_the_event_lists_the_two_new_maps_as_candidates(self):
        self.assertLessEqual({FIRE_TEMPLE, EARTH_COUNTRY_GATE}, set(self.event['maps']))

    def test_every_round_has_six_different_maps(self):
        self.assertTrue(all(len(set(maps)) == 6 for maps in self.rounds()))

    def test_the_fire_temple_and_the_earth_country_gate_are_in_every_round(self):
        self.assertTrue(all({FIRE_TEMPLE, EARTH_COUNTRY_GATE} <= set(maps) for maps in self.rounds()))

    def test_the_other_four_maps_vary_between_rounds(self):
        others = {frozenset(maps) - {FIRE_TEMPLE, EARTH_COUNTRY_GATE} for maps in self.rounds()}
        self.assertGreater(len(others), 1)


if __name__ == '__main__':
    unittest.main()
