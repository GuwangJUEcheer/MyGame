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
        self.profiles = [self.slot(index) for index in range(PLAYERS)]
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

    @staticmethod
    def slot(index: int) -> dict:
        return {'slot': index + 1, 'behavior': 'farm' if index else 'meditate', 'route': [], 'line': 1, 'mapId': bench.MAP_ID, 'enabled': True}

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

    def test_a_busy_world_tick_does_not_starve_anybody(self):
        self.start()
        turns = {id(runtime): 0 for runtime in self.manager.runtimes.values()}
        for runtime in self.manager.runtimes.values():
            runtime.next_due_at = 0.0
            runtime.actor.tick = lambda _now, _slow=0.005: time.sleep(_slow)
        with patch.object(simulated, 'ACTOR_BUDGET_SECONDS', 0.006), patch.object(simulated, 'VISIBLE_TICK_SECONDS', (0.0, 0.0)),                 patch.object(simulated, 'BACKGROUND_TICK_SECONDS', (0.0, 0.0)):
            for _ in range(40):                                  # every player is due again at once, and the budget fits one or two turns
                before = {key: runtime.tick_count for key, runtime in ((id(r), r) for r in self.manager.runtimes.values())}
                self.manager.tick(time.monotonic() + 1)
                for runtime in self.manager.runtimes.values():
                    turns[id(runtime)] += runtime.tick_count - before[id(runtime)]
        self.assertEqual(min(turns.values()) >= 3, True, turns)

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
            self.run_world_ticks(8.0)
            save_persistence.SAVE_SERVICE.flush_all()
        status = self.manager.status()
        damaged = sum(1 for monster in self.real_player.monsters.values() if monster.hp < monsters_before.get(id(monster), monster.hp) or monster.respawn_at)
        self.assertEqual(
            (status['errorCount'], all(row['tickCount'] >= 1 for row in status['actors']), sum(row['tickCount'] for row in status['actors']) >= 40, damaged > 0, [name for name in written if name.startswith('memory-character')]),
            (0, True, True, True, []),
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
        self.actor.activities[0].brain._window_open = lambda: self.battle_open[0]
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
        self.assertEqual((joined, self.actor.behavior, left), ('event', 'farm', [True]))


class HostileTests(SimulatedWorldCase):
    """A simulated player and the real player: the existing PK rules, its own attack, and the ways out."""

    def setUp(self):
        super().setUp()
        for profile in self.profiles:
            profile['behavior'] = 'auto'
        self.config_path.write_text(json.dumps({'players': self.profiles}), encoding='utf-8')
        self.start()
        self.actor = self.manager.actors[0]
        self.actor.activities[0].brain._window_open = lambda: False
        self.actor.session.character.level = 60
        self.player = self.real_player
        self.player.pvp_mode = 2
        self.player.character.hp = self.player.character.max_hp = 10 ** 9
        session = self.actor.session
        session.x, session.y, session.character.foothold = self.player.x - 100, self.player.y, self.player.character.foothold
        self.now = time.monotonic()

    def fight(self, seconds: float = 12.0) -> None:
        end = self.now + seconds
        while self.now < end:
            self.actor.planner.next_check_at = 0.0
            self.actor.tick(self.now)
            self.now += 0.3

    def provoke(self) -> None:
        self.actor.session.provoked_by = (self.player.character.character_id, self.now)

    def test_a_player_that_was_hit_hits_back_with_its_own_attack(self):
        self.actor.planner.person = replace_temperament(self.actor.planner.person, aggression=1.0)
        before = self.player.character.hp
        self.provoke()
        self.fight()
        self.assertEqual((self.player.character.hp < before, self.actor.behavior), (True, 'hostile'))

    def test_a_real_player_in_peace_mode_is_left_alone(self):
        self.actor.planner.person = replace_temperament(self.actor.planner.person, aggression=1.0)
        self.player.pvp_mode = 1
        before = self.player.character.hp
        self.provoke()
        self.fight()
        self.assertEqual(self.player.character.hp, before)

    def test_nobody_is_attacked_in_a_safe_zone(self):
        self.actor.planner.person = replace_temperament(self.actor.planner.person, aggression=1.0)
        before = self.player.character.hp
        self.provoke()
        with patch('simulated_player_pvp.is_safe_zone', return_value=True):
            self.fight()
        self.assertEqual(self.player.character.hp, before)

    def test_it_does_not_start_a_fight_with_a_player_that_has_no_criminal_record(self):
        self.actor.planner.person = replace_temperament(self.actor.planner.person, aggression=1.0)
        self.player.character.crime = 0
        before = self.player.character.hp
        self.fight()
        self.assertEqual(self.player.character.hp, before)

    def test_an_aggressive_player_goes_after_a_wanted_one(self):
        self.actor.planner.person = replace_temperament(self.actor.planner.person, aggression=1.0)
        self.player.character.crime = 5
        before = self.player.character.hp
        self.fight()
        self.assertLess(self.player.character.hp, before)

    def test_after_a_kill_the_player_is_not_hunted_again_for_a_while(self):
        self.actor.planner.person = replace_temperament(self.actor.planner.person, aggression=1.0)
        self.player.character.hp = 1
        self.provoke()
        self.fight(3.0)
        fell = self.player.character.hp <= 0
        self.player.character.hp = self.player.character.max_hp = 10 ** 9      # it stood up again
        self.provoke()
        self.fight(6.0)
        self.assertEqual((fell, self.player.character.hp), (True, 10 ** 9))

    def test_it_does_not_leave_its_floor_to_chase(self):
        self.actor.planner.person = replace_temperament(self.actor.planner.person, aggression=1.0)
        self.actor.session.character.foothold = self.player.character.foothold + 1
        before = self.player.character.hp
        self.provoke()
        self.fight()
        self.assertEqual(self.player.character.hp, before)


def replace_temperament(person, **changes):
    from dataclasses import replace
    return replace(person, temperament=replace(person.temperament, **changes))


if __name__ == '__main__':
    unittest.main()


class CompanyTests(SimulatedWorldCase):
    def test_a_real_player_on_a_map_with_no_simulated_player_gets_company(self):
        self.profiles = [dict(profile, behavior='auto', mapId=0) for profile in self.profiles]
        self.config_path.write_text(json.dumps({'players': self.profiles}), encoding='utf-8')
        self.start()
        self.real_player.line_id = 1
        self.real_player.character.map_id = 100_030_000
        self.assertEqual(self.manager.wake_for_observer(self.real_player), simulated.COMPANY_PER_PLAYER)
        company = [runtime.actor for runtime in self.manager.runtimes.values() if runtime.actor.session.character.map_id == 100_030_000]
        self.assertEqual(len(company), simulated.COMPANY_PER_PLAYER)


class FloorTests(SimulatedWorldCase):
    def test_a_farming_player_picks_a_monster_on_its_own_floor_before_one_it_cannot_walk_to(self):
        self.start()
        actor = self.manager.actors[1]
        floor = int(actor.session.character.foothold)
        near = type('Monster', (), {'object_id': 2, 'foothold': floor, 'x': 0, 'y': 0})()
        far = type('Monster', (), {'object_id': 1, 'foothold': floor + 99, 'x': 0, 'y': 0})()
        self.assertIs(actor._pick_target([far, near]), near)


class EmptyMapTests(SimulatedWorldCase):
    def start_in_the_town(self):
        self.profiles = [dict(profile, behavior='farm', mapId=100_000_000) for profile in self.profiles]
        self.config_path.write_text(json.dumps({'players': self.profiles}), encoding='utf-8')
        self.start()
        return self.manager.actors[1]

    def test_a_player_in_a_town_with_nothing_to_fight_moves_to_a_map_with_monsters(self):
        actor = self.start_in_the_town()
        actor._tick_farm(1000.0)
        self.assertEqual(actor.session.character.map_id, 100_000_000)
        actor._tick_farm(1000.0 + simulated.EMPTY_MAP_SECONDS + 1)
        self.assertNotEqual(actor.session.character.map_id, 100_000_000)

    def test_a_player_that_came_for_company_stays_where_it_is(self):
        actor = self.start_in_the_town()
        actor.stay_until = 5000.0
        actor._tick_farm(1000.0)
        actor._tick_farm(1000.0 + simulated.EMPTY_MAP_SECONDS + 1)
        self.assertEqual(actor.session.character.map_id, 100_000_000)

    def test_wealth_mice_are_nobodys_to_hunt(self):
        actor = self.start_in_the_town()
        mouse = type('Monster', (), {'template_id': 4_100_000, 'hp': 10, 'respawn_at': 0})()
        actor.session.monsters = {1: mouse}
        self.assertEqual(actor._normal_monsters(), [])
