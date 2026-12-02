"""The simulated players with the real SimulatedPlayerManager: nine of them fight on a real player's world tick, with no thread, no pool and no save of their own.

Real accounts, hub and sessions in a temporary directory (the world of perf/concurrency_bench.py), never a player save.
"""
import contextlib
import io
import json
import sys
import threading
import time
import unittest
from pathlib import Path
from unittest.mock import patch

import fake_flash_server as game
import save_persistence
import simulated_player_ai as simulated

sys.path.insert(0, str(Path(__file__).resolve().parent / 'perf'))
import concurrency_bench as bench  # noqa: E402

PLAYERS = 9


class SimulatedWorldCase(unittest.TestCase):
    def setUp(self):
        with contextlib.redirect_stdout(io.StringIO()):
            self.world = bench.Bench(game, 1, 1, 1)
        self.real_player = self.world.sessions[0]
        self.hub = self.world.hub
        self.config_path = self.hub.accounts.path.with_name('simulated_players.json')
        self.profiles = [self.create_simulated_character(index) for index in range(PLAYERS)]
        self.config_path.write_text(json.dumps({'players': self.profiles}), encoding='utf-8')
        self.manager = simulated.SimulatedPlayerManager(game, self.hub, self.config_path)
        patcher = patch.object(simulated, '_MANAGER', self.manager)       # the one the real player's world tick finds
        patcher.start()
        self.addCleanup(patcher.stop)
        self.addCleanup(self.close_world)

    def close_world(self):
        with contextlib.redirect_stdout(io.StringIO()):
            self.manager.stop()
        self.world.close()

    def create_simulated_character(self, index: int) -> dict:
        accounts = self.hub.accounts
        account = accounts.register(f'sim{index}', 'bench-only-password')
        record = accounts.create_character(accounts.account_by_id(account['id']), f'模拟{index}')
        store = self.hub.character_store(accounts.character_path(record))
        store.state.character.map_id, store.state.character.x, store.state.character.y = bench.MAP_ID, bench.START_X + 60 * index, 400
        store.save_now()
        return {'accountId': account['id'], 'characterId': record['id'], 'username': f'sim{index}', 'behavior': 'farm' if index else 'meditate',
                'route': [], 'skillId': 0, 'line': 1, 'enabled': True}

    def start(self) -> None:
        with contextlib.redirect_stdout(io.StringIO()):
            self.manager.start()

    def run_world_ticks(self, seconds: float) -> None:
        """What the server does: the real player's runtime tick, every 50 ms."""
        deadline = time.monotonic() + seconds
        while time.monotonic() < deadline:
            self.real_player._runtime_tick()
            time.sleep(0.05)


class ThreadTests(SimulatedWorldCase):
    def test_starting_nine_players_adds_no_thread(self):
        before = {thread.name for thread in threading.enumerate()}
        self.start()
        after = {thread.name for thread in threading.enumerate()}
        self.assertEqual((after - before, len(self.manager.actors)), (set(), PLAYERS))

    def test_the_first_turns_of_the_players_are_spread_out(self):
        self.start()
        due = sorted(runtime.next_due_at for runtime in self.manager.runtimes.values())
        self.assertGreater(len({round(moment, 2) for moment in due}), PLAYERS // 2)
        self.assertLessEqual(due[-1] - due[0], simulated.START_SPREAD_SECONDS)


class SchedulingTests(SimulatedWorldCase):
    def test_a_player_whose_time_has_not_come_does_not_take_a_turn(self):
        self.start()
        for runtime in self.manager.runtimes.values():
            runtime.next_due_at = time.monotonic() + 60
        self.assertEqual(self.manager.tick(), 0)

    def test_players_take_turns_in_the_order_of_their_due_time_within_a_time_budget(self):
        self.start()
        now = time.monotonic()
        for index, runtime in enumerate(self.manager.runtimes.values()):
            runtime.next_due_at = now - 1 + index * 0.01
            runtime.actor.tick = lambda _now, _slow=0.004: time.sleep(_slow)
        with patch.object(simulated, 'ACTOR_BUDGET_SECONDS', 0.006):
            ran = self.manager.tick(now)
        self.assertEqual(ran, 2)

    def test_two_world_ticks_never_run_the_players_at_once(self):
        self.start()
        inside, release = threading.Event(), threading.Event()
        first = next(iter(self.manager.runtimes.values()))
        first.next_due_at = 0.0

        def blocked_turn(_now):
            inside.set()
            release.wait(5)

        first.actor.tick = blocked_turn
        runner = threading.Thread(target=self.manager.tick, daemon=True)
        runner.start()
        self.assertTrue(inside.wait(3))
        second = self.manager.tick()
        release.set()
        runner.join(5)
        self.assertEqual(second, 0)

    def test_stopping_takes_the_players_out_of_the_world(self):
        self.start()
        characters = [actor.session.character.character_id for actor in self.manager.actors]
        with contextlib.redirect_stdout(io.StringIO()):
            self.manager.stop()
        present = [character for character in characters if character in self.hub.sessions_by_character]
        self.assertEqual((present, self.manager.tick()), ([], 0))


class FightTests(SimulatedWorldCase):
    def test_nine_players_fight_on_the_real_players_tick_without_errors_or_saves(self):
        written: list[str] = []
        real_replace = save_persistence.SaveFile._replace_file

        def recording_replace(save_file, text):
            written.append(save_file.path.name)
            return real_replace(save_file, text)

        monsters_before = {id(monster): monster.hp for monster in self.real_player.monsters.values()}
        with patch.object(save_persistence.SaveFile, '_replace_file', recording_replace):
            with contextlib.redirect_stdout(io.StringIO()):
                self.manager.start()
            simulated_files = {self.hub.accounts.character_path(record).name for record in (
                self.hub.accounts.character_owner(profile['characterId'])[1] for profile in self.profiles)}
            self.run_world_ticks(8.0)
            save_persistence.SAVE_SERVICE.flush_all()
        status = self.manager.status()
        damaged = sum(1 for monster in self.real_player.monsters.values() if monster.hp < monsters_before.get(id(monster), monster.hp) or monster.respawn_at)
        self.assertEqual(
            (status['errorCount'], all(row['tickCount'] >= 1 for row in status['actors']), sum(row['tickCount'] for row in status['actors']) >= 40, damaged > 0, simulated_files & set(written)),
            (0, True, True, True, set()),
        )


class AutoPlayerTests(SimulatedWorldCase):
    """A player of behaviour "auto" decides for itself (simulated_player_behavior.py) and carries the decision out with the existing routines."""

    def setUp(self):
        super().setUp()
        for profile in self.profiles:
            profile['behavior'] = 'auto'
        self.config_path.write_text(json.dumps({'players': self.profiles}), encoding='utf-8')
        self.start()
        self.actor = self.manager.actors[0]
        self.battle_open = [False]
        self.actor.muye_battle_brain._window_open = lambda: self.battle_open[0]
        self.actor.planner.next_check_at = 0.0

    def test_it_starts_by_fighting_monsters(self):
        self.assertEqual(self.actor.behavior, 'farm')

    def test_a_hurt_player_sits_down_to_recover(self):
        self.actor.session.character.hp = 5
        self.actor.tick(time.monotonic())
        self.assertEqual(self.actor.behavior, 'meditate')

    def test_a_willing_player_joins_the_battle_when_it_opens_and_leaves_when_it_closes(self):
        from dataclasses import replace
        from simulated_player_generator import Temperament
        self.actor.planner.person = replace(self.actor.planner.person, temperament=Temperament(0.5, 1.0, 0.5))
        self.actor.session._enter_muye_battle = lambda: None
        left = []
        self.actor.session._leave_muye_battle = lambda: left.append(True)
        self.battle_open[0] = True
        self.actor.tick(time.monotonic())
        joined = self.actor.behavior
        self.actor.session.muye_battle_team = 1
        self.battle_open[0] = False
        self.actor.tick(time.monotonic() + 1)
        self.assertEqual((joined, self.actor.behavior, left), ('muye_battle', 'farm', [True]))


if __name__ == '__main__':
    unittest.main()
