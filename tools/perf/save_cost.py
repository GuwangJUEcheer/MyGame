#!/usr/bin/env python3
"""What one character save costs: the snapshot (state -> dict), the JSON text (indented and compact) and the file write, for a bag of the benchmark's size and a bigger one.

python save_cost.py [--rounds 200]
"""
from __future__ import annotations

import argparse
import contextlib
import io
import json
import statistics
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import concurrency_bench as bench


def timed(action, rounds: int) -> float:
    samples = []
    for _ in range(rounds):
        started = time.perf_counter()
        action()
        samples.append(time.perf_counter() - started)
    return round(statistics.median(samples) * 1000, 3)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--rounds', type=int, default=200)
    rounds = parser.parse_args().rounds
    game = bench.load_server('working')
    with contextlib.redirect_stdout(io.StringIO()):
        world = bench.Bench(game, 1, 1, 1)
    session = world.sessions[0]
    for extra in (0, 300):
        for index in range(extra):
            session._add_inventory_item(10_000_000 + index if False else 15_012_001, 1, can_trade=bool(index % 2))
        store = session.store
        payload = store._snapshot_payload()
        indented, compact = json.dumps(payload, ensure_ascii=False, indent=2), json.dumps(payload, ensure_ascii=False, separators=(',', ':'))
        print(f"bag items {len(store.state.inventory)}: state {len(compact) / 1024:.0f} KB compact, {len(indented) / 1024:.0f} KB indented")
        print('  snapshot (state.to_dict)               ', timed(store._snapshot_payload, rounds), 'ms')
        print('  json.dumps indented / compact          ', timed(lambda: json.dumps(payload, ensure_ascii=False, indent=2), rounds), '/', timed(lambda: json.dumps(payload, ensure_ascii=False, separators=(',', ':')), rounds), 'ms')
        print('  json.dump (the old writer) compact     ', timed(lambda: json.dump(payload, io.StringIO(), ensure_ascii=False, separators=(',', ':')), rounds), 'ms')
        print('  one background write (snapshot..fsync..replace)', timed(store.save_now, rounds), 'ms')
        print('  store.save() as the game calls it      ', timed(store.save, rounds * 50), 'ms')
        store.flush_background_writes()
    world.close()


if __name__ == '__main__':
    main()
