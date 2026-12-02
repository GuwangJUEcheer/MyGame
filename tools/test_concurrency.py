"""Consistency of the shared world under concurrent use: a drop is paid once, a monster dies once, bag counts survive other threads, a failing write keeps the old save,
an older snapshot never replaces a newer one, and the benchmark's load (ten sessions fighting, looting and using items at once) finishes without a single error.

Real accounts, stores and hub in a temporary directory, never a player save.
"""
import contextlib
import io
import json
import sys
import tempfile
import threading
import time
import unittest
from pathlib import Path
from unittest.mock import patch

import fake_flash_server as game

sys.path.insert(0, str(Path(__file__).resolve().parent / 'perf'))
import concurrency_bench as bench  # noqa: E402


class WorldCase(unittest.TestCase):
    PLAYERS = 3

    def setUp(self):
        with contextlib.redirect_stdout(io.StringIO()):
            self.world = bench.Bench(game, self.PLAYERS, 1, 1)
        self.sessions = self.world.sessions

    def tearDown(self):
        self.world.close()

    def run_together(self, work, threads: int, rounds: int) -> list[BaseException]:
        """`work(thread index, round)` from `threads` threads released at once, every round; the exceptions that were raised."""
        errors: list[BaseException] = []

        def runner(index: int) -> None:
            for step in range(rounds):
                try:
                    work(index, step)
                except BaseException as error:    # noqa: BLE001 - every kind of failure is a result here
                    errors.append(error)

        pool = [threading.Thread(target=runner, args=(index,)) for index in range(threads)]
        for thread in pool:
            thread.start()
        for thread in pool:
            thread.join(30)
        return errors

    def money_of_all(self) -> int:
        return sum(session.store.state.money for session in self.sessions)


class PickupTests(WorldCase):
    def test_a_money_drop_taken_by_several_threads_at_once_is_paid_once(self):
        first = self.sessions[0]
        for object_id in range(7_001, 7_101):
            first.drops[object_id] = game.DropState(object_id=object_id, item_id=1_000, x=first.x, y=first.y, is_money=True)
        before = self.money_of_all()
        pickup = lambda index, step: self.sessions[index % self.PLAYERS].handle_item_pickup(f"{game.op(game.ClientOpcode.ITEM_PICKUP)}:{7_001 + step}")  # noqa: E731
        with patch('sys.getswitchinterval', return_value=1e-6):
            sys.setswitchinterval(1e-6)
            try:
                errors = self.run_together(pickup, threads=6, rounds=100)
            finally:
                sys.setswitchinterval(0.005)
        self.assertEqual((errors, self.money_of_all() - before, len(first.drops)), ([], 100 * 1_000, 0))

    def test_an_item_drop_taken_by_several_threads_at_once_lands_in_the_bag_once(self):
        first = self.sessions[0]
        item_id = 15_012_001
        first.drops[7_500] = game.DropState(object_id=7_500, item_id=item_id, x=first.x, y=first.y, quantity=1)
        count = lambda: sum(item.quantity for session in self.sessions for item in session.store.state.inventory.values() if item.item_id == item_id)  # noqa: E731
        before = count()
        self.run_together(lambda index, step: self.sessions[index % self.PLAYERS].handle_item_pickup(f"{game.op(game.ClientOpcode.ITEM_PICKUP)}:7500"), threads=6, rounds=1)
        self.assertEqual(count() - before, 1)


class KillTests(WorldCase):
    def test_a_monster_killed_by_several_threads_at_once_is_settled_once(self):
        first = self.sessions[0]
        target = next(m for m in first.monsters.values() if m.object_id != bench.BOSS_OBJECT_ID and m.hp > 0)
        target.hp = 0
        kills = lambda: sum(session.store.state.progression.total_monster_kills for session in self.sessions)  # noqa: E731
        before = kills()
        errors = self.run_together(lambda index, step: self.sessions[index % self.PLAYERS]._handle_monster_killed(target), threads=6, rounds=1)
        self.assertEqual((errors, kills() - before), ([], 1))


class BagAndTickTests(WorldCase):
    def test_counting_room_in_the_bag_while_it_changes_never_fails(self):
        first = self.sessions[0]
        stop = threading.Event()

        def churn():
            slot = 190
            while not stop.is_set():
                with first.store.lock:
                    first.store.state.inventory[slot] = game.InventoryItem(item_id=15_012_001, slot=slot, quantity=3)
                with first.store.lock:
                    first.store.state.inventory.pop(slot, None)

        worker = threading.Thread(target=churn)
        worker.start()
        try:
            errors = self.run_together(lambda index, step: first._has_inventory_capacity([(15_012_001, 5)]), threads=2, rounds=3_000)
        finally:
            stop.set()
            worker.join(5)
        self.assertEqual(errors, [])

    def test_the_auto_pickup_tick_survives_drops_appearing_and_going(self):
        first = self.sessions[0]
        stop = threading.Event()

        def churn():
            object_id = 8_000
            while not stop.is_set():
                first.drops[object_id] = game.DropState(object_id=object_id, item_id=1_000, x=first.x, y=first.y, is_money=True, spawned_at=0.0)
                first.drops.pop(object_id - 3, None)
                object_id += 1

        worker = threading.Thread(target=churn)
        worker.start()
        try:
            def tick(index, step):
                first._auto_pickup_next_at = 0.0
                first._tick_auto_pickup(time.monotonic())
            errors = self.run_together(tick, threads=1, rounds=2_000)
        finally:
            stop.set()
            worker.join(5)
        self.assertEqual(errors, [])

    def test_buffs_refreshed_while_they_tick_never_fail_and_all_expire(self):
        first = self.sessions[0]
        stop = threading.Event()

        def refresh():
            while not stop.is_set():
                first._apply_timed_skill_buff(buff_type=game.CombatBuffType.ADD_ATK, skill_id=9_100, skill_level=1, value_percent=10.0, duration_ms=50)

        worker = threading.Thread(target=refresh)
        worker.start()
        try:
            errors = self.run_together(lambda index, step: first._tick_player_skill_statuses(int(time.time() * 1_000)), threads=1, rounds=1_500)
        finally:
            stop.set()
            worker.join(5)
        time.sleep(0.1)
        first._tick_player_skill_statuses(int(time.time() * 1_000))
        live = [buff for buff in first.store.state.active_skill_buffs.values() if buff['expires_at'] > time.time() * 1_000]
        self.assertEqual((errors, live), ([], []))


class SaveTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='save-consistency-')
        self.path = Path(self.temp.name) / 'character.json'
        self.store = game.SinglePlayerStore(self.path)

    def tearDown(self):
        self.store.flush_background_writes()
        self.temp.cleanup()

    def test_an_older_snapshot_never_replaces_a_newer_one(self):
        old_payload, old_generation = self.store._snapshot_payload()
        self.store.state.money = 777
        new_payload, new_generation = self.store._snapshot_payload()
        self.store._write_payload(new_payload, new_generation, pretty=False)
        self.store._write_payload(old_payload, old_generation, pretty=False)
        self.assertEqual(json.loads(self.path.read_text(encoding='utf-8'))['money'], 777)

    def test_a_write_that_fails_leaves_the_last_good_save_untouched(self):
        self.store.state.money = 5
        self.store.save()
        good = self.path.read_text(encoding='utf-8')
        self.store.state.money = 6
        with patch('json.dump', side_effect=OSError('disk full')), self.assertRaises(OSError):
            self.store.save()
        self.assertEqual(self.path.read_text(encoding='utf-8'), good)

    def test_a_save_is_never_seen_half_written(self):
        self.store.state.money = 1
        self.store.save()
        torn, stop = [], threading.Event()

        def reader():
            while not stop.is_set():
                try:
                    json.loads(self.path.read_text(encoding='utf-8'))
                except (ValueError, OSError) as error:
                    if not isinstance(error, PermissionError):
                        torn.append(error)

        thread = threading.Thread(target=reader)
        thread.start()
        try:
            for value in range(60):
                self.store.state.money = value
                self.store.save()
        finally:
            stop.set()
            thread.join(5)
        self.assertEqual(torn, [])


class StaticConfigTests(unittest.TestCase):
    def test_a_cached_game_data_section_equals_a_fresh_parse_after_a_busy_world(self):
        with contextlib.redirect_stdout(io.StringIO()):
            world = bench.Bench(game, 3, 3, 2)
            world.run()
            world.close()
        changed = [key for key, parsed in game._SECTIONS.items() if parsed != game.Amf3Reader(__import__('zlib').decompress(key)).read_value()]
        self.assertEqual(changed, [])

    def test_the_editor_file_is_looked_at_once_per_interval_and_a_change_is_seen_after_it(self):
        import editor_runtime_config as editor
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'project.json'
            path.write_text(json.dumps({'revision': 1, 'overrides': {}}), encoding='utf-8')
            config = editor.RuntimeConfig(path)
            with patch.object(editor, 'RELOAD_CHECK_SECONDS', 0.2):
                self.assertEqual(config.revision(), 1)
                path.write_text(json.dumps({'revision': 2, 'overrides': {}, 'pad': 'x'}), encoding='utf-8')
                stale = config.revision()
                time.sleep(0.25)
                fresh = config.revision()
        self.assertEqual((stale, fresh), (1, 2))


class LoadTests(unittest.TestCase):
    def test_ten_sessions_fighting_looting_and_using_items_finish_without_errors(self):
        with contextlib.redirect_stdout(io.StringIO()):
            world = bench.Bench(game, 10, 4, 3)
            report = world.run()
            world.close()
        self.assertEqual((report['error_total'], report['counts'].get('kills', 0) > 0, report['request_latency_ms']['hit']['count'] > 0), (0, True, True))


if __name__ == '__main__':
    unittest.main()
