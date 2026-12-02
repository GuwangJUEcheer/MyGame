#!/usr/bin/env python3
"""Load test of one shared map of the game server: ten live sessions fight, loot and use items at once, and the world lock, the requests and the ticks are timed.

  9 players hit the map's monsters, pick up what drops and go on killing (what the simulated players do: damage settled under the hub lock, a kill with its drops and rewards)
  1 player hits the map's boss over and over, picks up money and loot, uses an experience item and refreshes a Buff

Every session also runs the server's own runtime tick every 50 ms (monster AI, auto pickup, Buff and cooldown upkeep), as its runtime thread does. The hub's lock and every session's
store lock are replaced by timing locks: for each acquisition the time waited and the time held, by the function that took it.

python concurrency_bench.py [--seconds 20] [--players 10] [--scenario real|stress] [--server-ref working|<git ref>] [--what-if-async-saves] [--json out.json]
  --scenario real     the single-player game: one real player fighting, nine simulated players that mostly stand and trade a blow now and then (the default)
  --scenario stress   all ten fight and loot as hard as the real player
  --what-if-async-saves   every store.save() becomes a coalesced background save (request_save): the measurement behind the design proposal, not a server setting
A git ref runs the same load against that commit's fake_flash_server.py (the rest of the tools stay as they are), so before and after can be compared.
Nothing here touches a real save: accounts and characters live in a temporary directory.
"""
from __future__ import annotations

import argparse
import contextlib
import importlib
import copy
import io
import json
import random
import re
import socket
import subprocess
import sys
import tempfile
import threading
import time
import types
from collections import Counter, defaultdict
from pathlib import Path

TOOLS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOLS))

MAP_ID, START_X = 101_030_000, 700                  # a snow field with many monsters
BOSS_ID, BOSS_OBJECT_ID, BOSS_HP = 2_100_072, 9_001, 10 ** 12
EXPERIENCE_ITEM = 15_012_001                         # 修炼灵符（小）, used from the bag
REAL_SAVE = TOOLS.parent / 'save/multiplayer/characters/1015.json'    # the biggest lived-in character (815 KB indented on disk, ~430 KB compact): its bag and card storage give every session a save of a real size
BAG_ITEMS = 150                                      # without that file, a bag of this many stacks of cheap items
TICK_BUDGET_MS = 50.0
PLAYER_HIT_SECONDS = 0.12
# how often a simulated player hits and loots: 'stress' makes all nine fight as hard as the real player does, 'real' is the single-player game (the nine mostly stand, meditate or trade a blow now and then)
BOT_PACE = {'stress': dict(hit=0.28, pickup=1.0), 'real': dict(hit=3.0, pickup=3.0)}
KILL_SHARE = 6                                       # a monster is hit for a sixth of its life, so kills (drops, rewards, respawns) keep coming


def load_module(ref: str, stem: str):
    """A tools module: the working tree's, or the one of a git commit placed where the working tree's file is (so its paths stay the same)."""
    if ref == 'working':
        return importlib.import_module(stem)
    source = subprocess.check_output(['git', '-C', str(TOOLS.parent), 'show', f'{ref}:tools/{stem}.py']).decode('utf-8-sig')
    module = types.ModuleType(stem)
    module.__file__ = str(TOOLS / f'{stem}.py')
    sys.modules[stem] = module
    exec(compile(source, module.__file__, 'exec'), module.__dict__)
    return module


def load_server(ref: str):
    return load_module(ref, 'fake_flash_server')


def process_memory_mb() -> float:
    """Working set of this process, in MB (Windows; 0 where the call is not available)."""
    if sys.platform != 'win32':
        return 0.0
    import ctypes
    from ctypes import wintypes

    class Counters(ctypes.Structure):
        _fields_ = [('cb', wintypes.DWORD), ('PageFaultCount', wintypes.DWORD), ('PeakWorkingSetSize', ctypes.c_size_t), ('WorkingSetSize', ctypes.c_size_t),
                    ('QuotaPeakPagedPoolUsage', ctypes.c_size_t), ('QuotaPagedPoolUsage', ctypes.c_size_t), ('QuotaPeakNonPagedPoolUsage', ctypes.c_size_t),
                    ('QuotaNonPagedPoolUsage', ctypes.c_size_t), ('PagefileUsage', ctypes.c_size_t), ('PeakPagefileUsage', ctypes.c_size_t)]

    counters = Counters()
    counters.cb = ctypes.sizeof(counters)
    kernel32, psapi = ctypes.WinDLL('kernel32'), ctypes.WinDLL('psapi')
    kernel32.GetCurrentProcess.restype = wintypes.HANDLE
    psapi.GetProcessMemoryInfo.argtypes = [wintypes.HANDLE, ctypes.POINTER(Counters), wintypes.DWORD]
    psapi.GetProcessMemoryInfo(kernel32.GetCurrentProcess(), ctypes.byref(counters), counters.cb)
    return round(counters.WorkingSetSize / 2 ** 20, 1)


def percentiles(values: list[float]) -> dict[str, float]:
    if not values:
        return dict(count=0, p50=0, p95=0, p99=0, max=0)
    ordered = sorted(values)
    pick = lambda share: ordered[min(len(ordered) - 1, int(share * len(ordered)))] * 1000     # noqa: E731
    return dict(count=len(ordered), p50=round(pick(0.50), 3), p95=round(pick(0.95), 3), p99=round(pick(0.99), 3), max=round(ordered[-1] * 1000, 3))


class LockStats:
    def __init__(self) -> None:
        self.rows: dict[tuple[str, str], dict[str, list[float]]] = defaultdict(lambda: dict(wait=[], hold=[]))
        self.guard = threading.Lock()

    def record(self, label: str, site: str, waited: float, held: float) -> None:
        with self.guard:
            row = self.rows[(label, site)]
            row['wait'].append(waited)
            row['hold'].append(held)

    def summary(self, top: int = 12) -> dict:
        by_label: dict[str, dict[str, list[float]]] = defaultdict(lambda: dict(wait=[], hold=[]))
        for (label, _), row in self.rows.items():
            by_label[label]['wait'] += row['wait']
            by_label[label]['hold'] += row['hold']
        sites = sorted(self.rows.items(), key=lambda item: -sum(item[1]['hold']))[:top]
        return {
            'locks': {label: dict(wait_ms=percentiles(row['wait']), hold_ms=percentiles(row['hold']), total_hold_s=round(sum(row['hold']), 2))
                      for label, row in by_label.items()},
            'heaviest_sites': [dict(lock=label, site=site, count=len(row['hold']), total_hold_s=round(sum(row['hold']), 3),
                                    hold_p95_ms=percentiles(row['hold'])['p95'], wait_p95_ms=percentiles(row['wait'])['p95'])
                               for (label, site), row in sites],
        }


class TimedLock:
    """A reentrant lock that records, per outermost acquisition, how long the caller waited and held it, and who the caller was."""

    def __init__(self, label: str, stats: LockStats) -> None:
        self._lock = threading.RLock()
        self._label, self._stats = label, stats
        self._mine = threading.local()
        self.owner: int | None = None             # the thread that holds it now (for the sampler)

    def held_by_me(self) -> bool:
        return getattr(self._mine, 'depth', 0) > 0

    def acquire(self, blocking: bool = True, timeout: float = -1, *, _depth: int = 1) -> bool:
        started = time.perf_counter()
        acquired = self._lock.acquire(blocking, timeout)
        if acquired:
            depth = getattr(self._mine, 'depth', 0)
            if depth == 0:
                self.owner = threading.get_ident()
                self._mine.since = time.perf_counter()
                self._mine.waited = self._mine.since - started
                frame = sys._getframe(_depth)
                self._mine.site = f'{frame.f_code.co_name}'
            self._mine.depth = depth + 1
        return acquired

    def release(self) -> None:
        self._mine.depth -= 1
        if self._mine.depth == 0:
            self.owner = None
            self._stats.record(self._label, self._mine.site, self._mine.waited, time.perf_counter() - self._mine.since)
        self._lock.release()

    def __enter__(self) -> 'TimedLock':
        self.acquire(_depth=2)
        return self

    def __exit__(self, *exc) -> None:
        self.release()


class HolderSampler(threading.Thread):
    """Every few milliseconds, which functions the thread that holds the hub lock is inside (inclusive counts over the server's own code)."""

    def __init__(self, lock: TimedLock, server_file: str, interval: float = 0.002) -> None:
        super().__init__(daemon=True)
        self.lock, self.server_file, self.interval = lock, server_file, interval
        self.samples, self.counts = 0, defaultdict(int)
        self.halt = threading.Event()

    def run(self) -> None:
        while not self.halt.wait(self.interval):
            owner = self.lock.owner
            frame = sys._current_frames().get(owner) if owner else None
            if frame is None:
                continue
            self.samples += 1
            seen = set()
            while frame is not None:
                name = f'{Path(frame.f_code.co_filename).name}:{frame.f_code.co_name}'
                if name not in seen:
                    seen.add(name)
                    self.counts[name] += 1
                frame = frame.f_back

    def top(self, count: int = 25) -> list[dict]:
        return [dict(function=name, share_of_lock_time=round(hits / max(1, self.samples), 3)) for name, hits in sorted(self.counts.items(), key=lambda item: -item[1])[:count]
                if not name.startswith(('threading.py', 'concurrency_bench.py'))]


class Bench:
    def __init__(self, game, players: int, seconds: float, seed: int, scenario: str = 'real', simulated_ref: str | None = None, burst_every: float = 0.0) -> None:
        self.game, self.seconds, self.random, self.pace = game, seconds, random.Random(seed), BOT_PACE[scenario]
        self.manager, self.burst_every = None, burst_every
        self.stats, self.stop = LockStats(), threading.Event()
        self.latencies: dict[str, list[float]] = defaultdict(list)
        self.ticks: list[float] = []
        self.errors: dict[str, int] = defaultdict(int)
        self.counts: dict[str, int] = defaultdict(int)
        self.guard = threading.Lock()
        self.temp = tempfile.TemporaryDirectory(prefix='concurrency-bench-', ignore_cleanup_errors=True)
        root = Path(self.temp.name)
        self.accounts = game.AccountService(root / 'accounts.json', root / 'characters', root / 'absent-legacy.json')
        self.hub = game.MultiplayerHub(self.accounts)
        self.hub.lock = TimedLock('hub', self.stats)
        self.io = dict(writes=0, seconds=0.0, under_lock=0, under_lock_seconds=0.0)
        self.work = dict(state_snapshots=0, game_data_parses=0)
        self.count_work()
        self.track_saves()
        self.sessions = [self.make_session(root, index) for index in range(players)]
        self.add_boss()
        if simulated_ref:
            self.start_simulated_players(simulated_ref)
        self.sampler = HolderSampler(self.hub.lock, str(TOOLS / 'fake_flash_server.py'))

    def count_work(self) -> None:
        """Count the state snapshots (a full state -> dict) and the GameData sections parsed from their bytes."""
        store_class, bench = self.game.SinglePlayerStore, self
        snapshot, parse = store_class._snapshot_payload, self.game.Amf3Reader.read_value

        def counted_snapshot(store):
            bench.work['state_snapshots'] += 1
            return snapshot(store)

        def counted_parse(reader, *arguments, **keywords):
            bench.work['game_data_parses'] += 1
            return parse(reader, *arguments, **keywords)

        store_class._snapshot_payload = counted_snapshot
        self.game.Amf3Reader.read_value = counted_parse

    def track_saves(self) -> None:
        """Time every write of a character save, and note the ones made while the writer holds the hub or a store lock.

        Before the save writer a write was `SinglePlayerStore._write_payload`; since then it is `SaveFile.write_if_changed` (counted when it wrote)."""
        bench = self
        if hasattr(self.game.SinglePlayerStore, '_write_payload'):
            owner, name = self.game.SinglePlayerStore, '_write_payload'
            store_of, wrote = (lambda target: target), (lambda target, before: True)
        else:
            import save_persistence
            owner, name = save_persistence.SaveFile, 'write_if_changed'
            store_of, wrote = (lambda target: target._take_snapshot.__self__), (lambda target, before: target._written_version != before)
        original = getattr(owner, name)

        def timed_write(target, *arguments, **keywords):
            before = getattr(target, '_written_version', 0)
            started = time.perf_counter()
            try:
                return original(target, *arguments, **keywords)
            finally:
                elapsed = time.perf_counter() - started
                store = store_of(target)
                if wrote(target, before):
                    locked = bench.hub.lock.held_by_me() or (hasattr(store.lock, 'held_by_me') and store.lock.held_by_me())
                    with bench.guard:
                        bench.io['writes'] += 1
                        bench.io['seconds'] += elapsed
                        if locked:
                            bench.io['under_lock'] += 1
                            bench.io['under_lock_seconds'] += elapsed

        setattr(owner, name, timed_write)

    # --- the world ---------------------------------------------------------------------------

    def make_session(self, root: Path, index: int):
        game = self.game
        account = self.accounts.register(f'bench{index}', 'bench-only-password')
        record = self.accounts.create_character(self.accounts.account_by_id(account['id']), f'压测{index}')
        connection, _ = socket.socketpair()
        store = game.SinglePlayerStore(root / f'session-{index}.json')
        store.lock = TimedLock('store', self.stats)
        session = game.FakeFlashSession(connection, ('127.0.0.1', 0), '127.0.0.1', store=store, hub=self.hub)
        session.account_id, session.account_name = account['id'], f'bench{index}'
        session._bind_character(record)
        session.character.level = 100
        session.wire_mode = 'text'
        session.outgoing = 0
        session.send_text = lambda text, _s=session: setattr(_s, 'outgoing', _s.outgoing + 1)
        session.send_original_packet = lambda opcode, body=b'': None
        session._warp_to_map(MAP_ID, exact_position=(START_X + 40 * index, 400))
        session.entered_game = True
        self.hub.enter_world(session)
        self.fill_bag(session)
        return session

    def start_simulated_players(self, ref: str, count: int = 9) -> None:
        """The real SimulatedPlayerManager with nine actors (one meditating, eight fighting) on generated persons in memory; the real player's world tick runs them."""
        import json as json_module
        module = load_module(ref, 'simulated_player_ai')
        profiles = [{'slot': index + 1, 'behavior': 'meditate' if index == 0 else 'auto', 'route': [], 'line': 1, 'mapId': MAP_ID, 'enabled': True} for index in range(count)]
        config = self.accounts.path.with_name('simulated_players.json')
        config.write_text(json_module.dumps({'players': profiles}), encoding='utf-8')
        self.manager = module.get_simulated_player_manager(self.game, self.hub)
        self.manager.start()

    def fill_bag(self, session) -> None:
        template = self.real_state_template()
        if template is not None:
            state = session.store.state
            state.bag_capacity = template.bag_capacity
            state.inventory = copy.deepcopy(template.inventory)
            state.transform_card_storage = copy.deepcopy(template.transform_card_storage)
            session._add_inventory_item(EXPERIENCE_ITEM, 99_999)
            return
        item_ids = sorted(self.game.GAME_DATA_CATALOG.shop_item_ids_by_section().get('XiaoHao', ()))[:BAG_ITEMS]
        for item_id in item_ids:
            session._add_inventory_item(item_id, 5)
        session._add_inventory_item(EXPERIENCE_ITEM, 99_999)

    def real_state_template(self):
        """The state of a real character save (read only), or None when the file is not there."""
        if not hasattr(self, '_template'):
            try:
                self._template = self.game.SinglePlayerState.from_dict(json.loads(REAL_SAVE.read_text(encoding='utf-8')))
            except (OSError, ValueError):
                self._template = None
        return self._template

    def add_boss(self) -> None:
        game, first = self.game, self.sessions[0]
        definition = game.GAME_DATA_CATALOG.get_monster_definition(BOSS_ID)
        boss = game.MonsterState(object_id=BOSS_OBJECT_ID, template_id=BOSS_ID, x=first.x + 200, y=first.y, foothold=first.character.foothold,
                                 first_attack=1, max_hp=BOSS_HP, hp=BOSS_HP, experience=definition.experience, spawn_x=first.x + 200, spawn_y=first.y)
        first.monsters[BOSS_OBJECT_ID] = boss

    # --- what the sessions do ------------------------------------------------------------------

    def timed(self, name: str, action) -> None:
        started = time.perf_counter()
        try:
            action()
        except Exception as error:                      # an exception under load is a result, not a crash of the bench
            with self.guard:
                self.errors[f'{name}: {type(error).__name__}: {str(error)[:80]}'] += 1
        finally:
            elapsed = time.perf_counter() - started
            with self.guard:
                self.latencies[name].append(elapsed)

    def hit(self, session, boss_share: float) -> None:
        live = [m for m in tuple(session.monsters.values()) if m.hp > 0 and not m.respawn_at and m.object_id != BOSS_OBJECT_ID]
        boss = session.monsters.get(BOSS_OBJECT_ID)
        target = boss if (boss is not None and self.random.random() < boss_share) or not live else self.random.choice(live)
        game = self.game
        with self.hub.lock:
            if target.hp <= 0 or target.respawn_at:
                return
            damage, _ = session._calculate_player_damage(target, 100)
            damage = session._monster_damage_amount(target, max(damage, target.max_hp // KILL_SHARE if target.object_id != BOSS_OBJECT_ID else 1))
            damage = session._apply_copy_damage_rules(target, damage)
            target.hp -= damage
            session._send_visible(f"{game.op(game.ServerOpcode.DAMAGE_MONSTER)}:{target.object_id}:{damage}")
            session._send_visible(f"{game.op(game.ServerOpcode.SHOW_MONSTER_HP)}:{target.object_id}:{session._monster_hp_percent(target.hp, target.max_hp)}")
            if target.hp <= 0:
                session._handle_monster_killed(target)
                with self.guard:
                    self.counts['kills'] += 1

    def pickup(self, session) -> None:
        game = self.game
        nearest = sorted(tuple(session.drops.values()), key=lambda drop: abs(drop.x - session.x))[:1]
        for drop in nearest:
            session.handle_item_pickup(f"{game.op(game.ClientOpcode.ITEM_PICKUP)}:{drop.object_id}")
            with self.guard:
                self.counts['pickups'] += 1

    def use_item(self, session) -> None:
        game = self.game
        slot = next((slot for slot, item in tuple(session.store.state.inventory.items()) if item.item_id == EXPERIENCE_ITEM), None)
        if slot is not None:
            session.handle_use_item(f"{game.op(game.ClientOpcode.USE_ITEM)}:{slot}:{EXPERIENCE_ITEM}")

    def buff(self, session) -> None:
        game = self.game
        session._apply_timed_skill_buff(buff_type=game.CombatBuffType.ADD_ATK, skill_id=9100, skill_level=1, value_percent=10.0, duration_ms=5_000)

    def mass_kill(self, session) -> None:
        """Every ordinary monster of the map dies at once: kills, rewards and drops in one go (they come back by themselves)."""
        with self.hub.lock:
            for monster in [m for m in session.monsters.values() if m.object_id != BOSS_OBJECT_ID and m.hp > 0 and not m.respawn_at]:
                monster.hp = 0
                session._handle_monster_killed(monster)
                with self.guard:
                    self.counts['mass_kills'] += 1

    def provoke(self) -> None:
        """A real player hits a simulated one that is out of peace mode: it may turn on the player (the player's life only ever goes down by its blows)."""
        human = self.sessions[0]
        human.pvp_mode = 2
        human.character.level = max(human.character.level, 60)
        actors = [actor for actor in (self.manager.actors if self.manager else ()) if actor.planner is not None]
        if actors:
            actor = self.random.choice(actors)
            actor.session.provoked_by = (human.character.character_id, time.monotonic())
            with self.guard:
                self.counts['provocations'] += 1

    def keep_alive(self, session) -> None:
        with session.store.lock:
            session.character.hp = session._current_max_hp()

    def worker(self, session, name: str, action, interval: float) -> None:
        while not self.stop.is_set():
            self.timed(name, action)
            self.stop.wait(interval * self.random.uniform(0.7, 1.3))

    def runtime(self, session) -> None:
        interval = self.game.FakeFlashSession.SOCKET_TICK_SECONDS
        while not self.stop.wait(interval):
            started = time.perf_counter()
            try:
                session._runtime_tick()
            except Exception as error:
                with self.guard:
                    self.errors[f'tick: {type(error).__name__}: {str(error)[:80]}'] += 1
            finally:
                with self.guard:
                    self.ticks.append(time.perf_counter() - started)

    def run(self) -> dict:
        threads = []
        for index, session in enumerate(self.sessions):
            human = index == 0
            jobs = [(self.runtime, ()), (self.worker, (session, 'hit', lambda s=session, h=human: self.hit(s, 0.8 if h else 0.0), PLAYER_HIT_SECONDS if human else self.pace['hit'])),
                    (self.worker, (session, 'pickup', lambda s=session: self.pickup(s), 0.4 if human else self.pace['pickup'])),
                    (self.worker, (session, 'keep_alive', lambda s=session: self.keep_alive(s), 0.5))]
            if human and self.burst_every:
                jobs += [(self.worker, (session, 'mass_kill', lambda s=session: self.mass_kill(s), self.burst_every))]
            if human and self.manager is not None:
                jobs += [(self.worker, (session, 'provoke', lambda: self.provoke(), 20.0))]
            if human:
                jobs += [(self.worker, (session, 'use_item', lambda s=session: self.use_item(s), 1.5)),
                         (self.worker, (session, 'buff', lambda s=session: self.buff(s), 2.0))]
            for function, arguments in jobs:
                threads.append(threading.Thread(target=function, args=(session, *arguments[1:]) if function == self.runtime else arguments, daemon=True))
        started = time.perf_counter()
        cpu_started, blocks_started, memory_started = time.process_time(), sys.getallocatedblocks(), process_memory_mb()
        self.work.update(state_snapshots=0, game_data_parses=0)
        self.sampler.start()
        for thread in threads:
            thread.start()
        self.sample_while_running()
        self.stop.set()
        self.sampler.halt.set()
        for thread in threads:
            thread.join(10)
        elapsed = time.perf_counter() - started
        self.cpu_percent = round(100 * (time.process_time() - cpu_started) / elapsed, 1)
        self.blocks_growth = sys.getallocatedblocks() - blocks_started
        self.memory_mb, self.memory_growth_mb = process_memory_mb(), round(process_memory_mb() - memory_started, 1)
        self.threads = dict(Counter(re.sub(r'[-_ ]?\d+.*$', '', thread.name) or thread.name for thread in threading.enumerate()))
        for session in self.sessions:
            session.store.flush_background_writes()
        return self.report(elapsed)

    def sample_while_running(self, every: float = 30.0) -> None:
        """Wait for the run to end, noting every `every` seconds what must not grow in a long run: memory, threads, entities, pending saves."""
        self.samples = []
        begun, first = time.monotonic(), self.sessions[0]
        while True:
            left = self.seconds - (time.monotonic() - begun)
            if left <= 0:
                return
            time.sleep(min(every, left))
            service = getattr(sys.modules.get('save_persistence'), 'SAVE_SERVICE', None)
            self.samples.append(dict(at=round(time.monotonic() - begun), memory_mb=process_memory_mb(), threads=threading.active_count(),
                                     blocks=sys.getallocatedblocks(), drops=len(first.drops), monsters=len(first.monsters),
                                     sessions=len(self.hub.sessions_by_character), pending_saves=len(service._pending) if service else 0, oldest_unsaved_s=round(service.oldest_unsaved_seconds(), 2) if service else 0.0,
                                     player_hp=first.character.hp,
                                     simulated_ticks=self.manager.tick_count if self.manager is not None else 0, errors=sum(self.errors.values())))

    def report(self, elapsed: float) -> dict:
        outgoing = sum(session.outgoing for session in self.sessions)
        overruns = sum(1 for tick in self.ticks if tick * 1000 > TICK_BUDGET_MS)
        scheduled = round(elapsed / self.game.FakeFlashSession.SOCKET_TICK_SECONDS) * len(self.sessions)
        return dict(seconds=round(elapsed, 1), players=len(self.sessions), counts=dict(self.counts), packets_sent=outgoing,
                    cpu_percent=self.cpu_percent, allocated_blocks_growth=self.blocks_growth, tick_overruns=overruns, memory_mb=self.memory_mb, memory_growth_mb=self.memory_growth_mb,
                    samples=getattr(self, 'samples', []), threads=self.threads, thread_total=sum(self.threads.values()), simulated=self.manager.status() if self.manager is not None else None, ticks=dict(scheduled=scheduled, executed=len(self.ticks), overrun_share=round(overruns / max(1, len(self.ticks)), 4), per_session_ticks=True),
                    per_second=dict(save_writes=round(self.io['writes'] / elapsed, 1), state_snapshots=round(self.work['state_snapshots'] / elapsed, 1),
                                    game_data_parses=round(self.work['game_data_parses'] / elapsed, 1)),
                    saves_per_minute=round(self.io['writes'] / elapsed * 60), state_kb=round(len(json.dumps(self.sessions[0].store.state.to_dict(), ensure_ascii=False)) / 1024),
                    request_latency_ms={name: percentiles(values) for name, values in sorted(self.latencies.items())},
                    tick_ms=percentiles(self.ticks), locks=self.stats.summary(), errors=dict(self.errors), error_total=sum(self.errors.values()),
                    save_writes=dict(self.io, seconds=round(self.io['seconds'], 3), under_lock_seconds=round(self.io['under_lock_seconds'], 3)),
                    inside_the_hub_lock=self.sampler.top())

    def close(self) -> None:
        if self.manager is not None:
            self.manager.stop()
        for session in self.sessions:
            session.store.flush_background_writes()
        self.temp.cleanup()


def main() -> None:
    global REAL_SAVE
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--seconds', type=float, default=20)
    parser.add_argument('--players', type=int, default=10)
    parser.add_argument('--seed', type=int, default=7)
    parser.add_argument('--server-ref', default='working')
    parser.add_argument('--scenario', choices=sorted(BOT_PACE), default='real')
    parser.add_argument('--what-if-async-saves', action='store_true', help='before the save writer only: every save() becomes the old coalesced request_save')
    parser.add_argument('--save-interval', type=float, help="the save writer's merge interval in seconds (default: the server's)")
    parser.add_argument('--simulated', metavar='REF', help='run the real SimulatedPlayerManager of this ref (working or a commit) with nine actors, driven by the real player world tick; use with --players 1')
    parser.add_argument('--burst-every', type=float, default=0.0, help='every this many seconds all the ordinary monsters of the map die at once')
    parser.add_argument('--real-save', type=Path, default=REAL_SAVE, help='the character save whose bag and card storage every session gets')
    parser.add_argument('--json', type=Path)
    arguments = parser.parse_args()
    REAL_SAVE = arguments.real_save
    game = load_server(arguments.server_ref)
    if arguments.what_if_async_saves:
        game.SinglePlayerStore.save = game.SinglePlayerStore.request_save
    if arguments.save_interval is not None:
        import save_persistence
        save_persistence.SAVE_SERVICE.interval_seconds = arguments.save_interval
    output = io.StringIO()
    with contextlib.redirect_stdout(output):
        bench = Bench(game, arguments.players, arguments.seconds, arguments.seed, arguments.scenario, arguments.simulated, arguments.burst_every)
        report = bench.run()
        bench.close()
    report['server_ref'] = arguments.server_ref + (' + async saves' if arguments.what_if_async_saves else '')
    report['save_interval'] = arguments.save_interval
    report['simulated_ref'] = arguments.simulated
    report['real_save'] = arguments.real_save.name
    report['scenario'] = arguments.scenario
    report['logged_failures'] = sum(1 for line in output.getvalue().splitlines() if any(word in line for word in ('failed', 'dropped maintenance', 'Traceback')))
    text = json.dumps(report, ensure_ascii=False, indent=2)
    if arguments.json:
        arguments.json.write_text(text, encoding='utf-8')
    print(text)


if __name__ == '__main__':
    main()
