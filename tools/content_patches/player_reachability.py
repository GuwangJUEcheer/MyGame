"""Which platforms a player can reach, by the client's own rules (read-only analysis).

A port of com.mxw.map.path.Joint.makeJoints and its helpers (client_decompiled/.../map/path/Joint.as, Physics.as, PathFinder.as): every non-vertical foothold is one node, every
ladder/rope another; vertical footholds are walls (checkBlockedByVLine). Constants from Physics.as: gravity 2000, walk 125 (+60 in the air), jump 555, fall cap 670.
  python player_reachability.py 114040000 [115520000 ...]            report per map
The client path-finder lets a player rise up to JUMP_LENGTH (104 px) when jumping straight up onto an overlapping floor, but only what calcTime allows (about 77 px, v^2/2g)
over a gap; `strict` applies the 77 px to both."""
from __future__ import annotations

import math
import os
import sys
from collections import defaultdict, deque
from dataclasses import dataclass

GRAVITY, WALK, FALL, JUMP = 2000.0, 125.0, 670.0, 555.0
JUMP_LENGTH = 104
MAX_RISE = JUMP * JUMP / (2 * GRAVITY)          # 77.0 px
LADDER, FLAT, SLOPE = 2, 0, 1


@dataclass
class Body:
    index: int
    kind: int
    x1: float
    y1: float
    x2: float
    y2: float
    name: str


def y_at(b: Body, x: float) -> float:
    return b.y1 if b.x2 == b.x1 else b.y1 + (b.y2 - b.y1) * (x - b.x1) / (b.x2 - b.x1)


def calc_time(h: float) -> float:
    v0 = -JUMP
    disc = 2 * h * GRAVITY + v0 * v0
    if disc < 0:
        return -1
    t = -v0 / GRAVITY + math.sqrt(disc) / GRAVITY
    t_cap = (FALL - v0) / GRAVITY
    if t < t_cap:
        return t
    t_up = 2 * -v0 / GRAVITY
    covered = -v0 * (t_cap - t_up) + 0.5 * GRAVITY * (t_cap - t_up) ** 2
    return t_cap + (h - covered) / FALL


def calc_dist_x(h: float) -> float:
    return calc_time(h) * (WALK + 60)


class Map:
    def __init__(self, footholds, ladders):
        self.bodies: list[Body] = []
        self.walls = []
        for f in footholds:
            if f.x1 == f.x2:
                self.walls.append(f)
                continue
            kind = FLAT if f.y1 == f.y2 else SLOPE
            self.bodies.append(Body(len(self.bodies), kind, f.x1, f.y1, f.x2, f.y2, f"fh{f.foothold_id}"))
        for l in ladders:
            self.bodies.append(Body(len(self.bodies), LADDER, l.x, min(l.top, l.bottom), l.x, max(l.top, l.bottom), f"ladder{l.ladder_rope_id}"))

    def blocked(self, skip: Body, x: float, y_from: float, y_to: float) -> bool:
        for b in self.bodies:
            if b.kind == LADDER or b.index == skip.index:
                continue
            if b.x1 <= x <= b.x2:
                y = y_at(b, x)
                if y_from < y < y_to:
                    return True
        return False

    def blocked_by_wall(self, p, q) -> bool:
        (px, py), (qx, qy) = (p[0], p[1] - 10), (q[0], q[1] - 10)
        if px == qx:
            return False
        if px > qx:
            px, py, qx, qy = qx, qy, px, py
        for w in self.walls:
            lo, hi = min(w.y1, w.y2), max(w.y1, w.y2)
            if px <= w.x1 <= qx:
                y = py + (qy - py) * (w.x1 - px) / (qx - px)
                if lo <= y <= hi:
                    return True
        return False

    def joint(self, a: Body, b: Body, rise_limit: float):
        """The method of the client's first joint from a to b, or None."""
        if a.kind == LADDER:
            if b.kind == LADDER or a.x1 < b.x1 or a.x1 > b.x2:
                return None
            y = y_at(b, a.x1)
            if (y <= a.y1 and a.y1 - y <= 20) or (a.y1 < y <= a.y2):
                return "climb_up"
            if y > a.y2 and not self.blocked(b, a.x1, a.y2, y):
                return "climb_down"
            return None
        if b.kind == LADDER:
            if b.x1 < a.x1 or b.x1 > a.x2:
                return None
            y = y_at(a, b.x1)
            if (y <= b.y1 and b.y1 - y <= 20) or (b.y1 < y <= b.y2):
                return "climb_down"
            if y > b.y2 and not self.blocked(b, b.x1, b.y2, y):
                return "climb_up"
            return None
        if a.x1 == b.x2:
            if a.y1 == b.y2:
                return "walk_left"
            if a.y1 < b.y2:
                return "jump_down"
            if a.y1 > b.y2 and a.y1 - b.y2 <= JUMP_LENGTH:
                return "jump_left"
            return None
        if a.x2 == b.x1:
            if a.y2 == b.y1:
                return "walk_right"
            if a.y2 < b.y1:
                return "jump_down"
            if a.y2 > b.y1 and a.y2 - b.y1 <= JUMP_LENGTH:
                return "jump_right"
            return None
        if a.x1 > b.x2:
            reach = calc_dist_x(b.y2 - a.y1)
            if a.x1 - b.x2 <= reach and a.x1 - b.x1 >= reach and abs(a.y1 - b.y2) <= JUMP_LENGTH:
                if not self.blocked_by_wall((a.x1, a.y1), (b.x2, b.y2)):
                    return "jump_left"
            return None
        if a.x2 < b.x1:
            reach = calc_dist_x(a.y1 - b.y2)
            if b.x1 - a.x2 <= reach and b.x2 - a.x2 >= reach and abs(a.y2 - b.y1) <= JUMP_LENGTH:
                if not self.blocked_by_wall((a.x2, a.y2), (b.x1, b.y1)):
                    return "jump_right"
            return None
        lo, hi = max(a.x1, b.x1), min(a.x2, b.x2)
        if lo > hi:
            return None
        ya, yb = y_at(a, lo), y_at(b, lo)
        step = (hi - lo) / 6
        samples = [lo + step * (i + 1) for i in range(5)]
        if ya < yb:
            if any(not self.blocked(b, x, y_at(a, x), y_at(b, x)) for x in samples):
                return "drop"
            return None
        if ya - yb <= rise_limit:
            if any(y_at(a, x) - y_at(b, x) <= rise_limit for x in samples):
                return "jump_up"
        return None

    def graph(self, strict: bool = False):
        limit = MAX_RISE if strict else JUMP_LENGTH
        edges = defaultdict(dict)
        for a in self.bodies:
            for b in self.bodies:
                if a.index != b.index:
                    method = self.joint(a, b, limit)
                    if method:
                        edges[a.index][b.index] = method
        return edges

    def below(self, x: float, y: float) -> Body | None:
        c = [(y_at(b, x) - y, b) for b in self.bodies if b.kind != LADDER and b.x1 <= x <= b.x2 and y_at(b, x) >= y - 20]
        return min(c, key=lambda t: t[0])[1] if c else None


def reach(edges, start: int, reverse: bool = False) -> set[int]:
    adj = defaultdict(list)
    for a, targets in edges.items():
        for b in targets:
            (adj[b] if reverse else adj[a]).append(a if reverse else b)
    seen, queue = {start}, deque([start])
    while queue:
        for n in adj[queue.popleft()]:
            if n not in seen:
                seen.add(n)
                queue.append(n)
    return seen


def analyse(map_id: int, strict: bool = False) -> dict:
    sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
    import fake_flash_server as server
    game = server.GAME_DATA_CATALOG.get_map(map_id)
    m = Map(game.footholds.values(), game.ladder_ropes)
    edges = m.graph(strict)
    spawn = game.spawn_portal()
    start = m.below(spawn.x, spawn.y)
    forward = reach(edges, start.index)
    back = reach(edges, start.index, reverse=True)
    floors = [b for b in m.bodies if b.kind != LADDER]
    portals = {}
    for name, p in game.portals.items():
        floor = m.below(p.x, p.y)
        portals[name] = (p.x, p.y, floor.name if floor else None, bool(floor and floor.index in forward), bool(floor and floor.index in back))
    return {"map": map_id, "name": game.name, "floors": len(floors), "ladders": len(m.bodies) - len(floors), "walls": len(m.walls), "start": start.name, "spawn": (spawn.x, spawn.y),
            "reachable": sorted(b.name for b in floors if b.index in forward), "unreachable": [(b.name, b.x1, b.y1, b.x2, b.y2) for b in floors if b.index not in forward],
            "cannot_return": [(b.name, b.x1, b.y1, b.x2, b.y2) for b in floors if b.index in forward and b.index not in back], "portals": portals, "game": game, "edges": edges, "map_obj": m}


if __name__ == "__main__":
    for strict in (False, True):
        print("=== strict (77 px rise everywhere)" if strict else "=== client path-finder rules (104 px rise over an overlap)")
        for arg in sys.argv[1:]:
            r = analyse(int(arg), strict)
            print(f"{r['map']} {r['name']}: floors {r['floors']} ladders {r['ladders']} walls {r['walls']} | from {r['start']}: reachable {len(r['reachable'])}, NOT reachable {len(r['unreachable'])}, reachable but cannot get back {len(r['cannot_return'])}")
            print("   portals (x, y, floor, reachable from the entrance, can get back to the entrance):", {k: v for k, v in r["portals"].items()})
            if r["unreachable"]:
                print("   unreachable floors:", r["unreachable"][:10])
            if r["cannot_return"]:
                print("   cannot return:", r["cannot_return"][:10])
