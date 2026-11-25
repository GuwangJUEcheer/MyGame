"""The 神器战场 runs on Wednesdays and Saturdays from 20:00, or from the moment the operator opens it."""
import tempfile
import time
import unittest
from datetime import datetime
from pathlib import Path
from unittest.mock import patch

import fake_flash_server as game
import gm_state

SESSION = game.FakeFlashSession
WEDNESDAY, THURSDAY = datetime(2026, 11, 25), datetime(2026, 11, 26)


def at(day: datetime, hour: int, minute: int) -> datetime:
    return day.replace(hour=hour, minute=minute)


class ScheduledPhaseTests(unittest.TestCase):
    def test_a_wednesday_evening_runs_key_then_intermission_then_artifact(self):
        phases = [SESSION._artifact_war_phase(at(WEDNESDAY, hour, minute))[0] for hour, minute in ((19, 59), (20, 0), (20, 30), (20, 40), (21, 0))]
        self.assertEqual(phases, ['closed', 'key', 'intermission', 'artifact', 'closed'])

    def test_a_thursday_is_closed(self):
        self.assertEqual(SESSION._artifact_war_phase(at(THURSDAY, 20, 5))[0], 'closed')


class OperatorOpenedTests(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.TemporaryDirectory()
        self.state = gm_state.GmStateStore(Path(self.folder.name) / 'gm-state.json')
        self.patch = patch.object(game, 'GM_STATE', self.state)
        self.patch.start()

    def tearDown(self):
        self.patch.stop()
        self.folder.cleanup()

    def test_opened_by_the_operator_it_starts_with_the_key_contest_at_any_time(self):
        self.state.start_event(game.ARTIFACT_WAR_EVENT_KEY, 7_200)
        phase, remaining, season = SESSION._artifact_war_phase()
        self.assertEqual((phase, remaining > 1_700, season.startswith('gm:')), ('key', True, True))

    def test_it_moves_on_to_the_intermission_and_the_artifact_as_the_time_passes(self):
        self.state.start_event(game.ARTIFACT_WAR_EVENT_KEY, 7_200)
        started = self.state.active_event(game.ARTIFACT_WAR_EVENT_KEY)['startedAt']
        phases = []
        for minutes in (31, 41, 61):
            with patch.object(game.time, 'time', return_value=started + minutes * 60):
                phases.append(SESSION._artifact_war_phase()[0])
        self.assertEqual(phases, ['intermission', 'artifact', 'closed'])

    def test_without_the_operator_a_thursday_stays_closed(self):
        with patch.object(game, 'datetime') as clock:
            clock.now.return_value = at(THURSDAY, 20, 5)
            self.assertEqual(SESSION._artifact_war_phase()[0], 'closed')


if __name__ == '__main__':
    unittest.main()
