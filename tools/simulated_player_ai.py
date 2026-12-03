#!/usr/bin/env python3
"""Server-owned live players used to make the local multiplayer world feel active.

They have no thread, pool or timer of their own: every real player's world tick calls `tick_simulated_players`, and each actor whose
next decision time has come takes its turn (a small time budget per call, so a busy moment never delays the real player). Their
players are entities in memory: generated from a seed (simulated_player_generator.py), with no account, no save file and no network connection.
"""
from __future__ import annotations

import json
import math
import random
import threading
import time
from dataclasses import dataclass
from enum import Enum
from pathlib import Path
from typing import Any

from simulated_player_activities import activities_for
from simulated_player_behavior import Behavior, BehaviorPlanner, Facts
from simulated_player_pvp import FIGHT_MODE, HostileRoutine
from simulated_player_generator import SimulatedPerson, generate_person
from simulated_player_wardrobe import WEALTH_MICE, Wardrobe, build_state


VISIBLE_TICK_SECONDS = (0.18, 0.28)
BACKGROUND_TICK_SECONDS = (9.0, 12.0)
ACTOR_BUDGET_SECONDS = 0.008          # the most one world tick spends on simulated players; the actors still due wait for the next tick
START_SPREAD_SECONDS = 1.0            # the first decisions of the actors are spread over this time
MEDITATION_REPLAY_SECONDS = 1.5
MAX_TEST_PLAYERS = 20
EMPTY_MAP_SECONDS = 20.0               # with no monster to hunt this long a player moves to another map
HOP_SECONDS = 2.5                     # the least time between two jumps to another floor
COMPANY_STAY_SECONDS = 600.0           # how long a player that came to keep company stays on that map, whether it can fight there or not
COMPANY_PER_PLAYER = 3                # how many simulated players come to a real player whose map has none
SIMULATED_CHARACTER_ID_BASE = 700_000_000      # their own id range: nothing a real account can ever be given
SEED_BASE = 20_261_202                         # slot n is always the same person: seed = SEED_BASE + n
TOWN_MAP_ID = 100_000_000
COMBAT_MEMORY_SECONDS = 5.0           # after its last blow a player counts as fighting for this long
AUTO_BEHAVIOR = "auto"                # a player that chooses what to do itself (simulated_player_behavior.py) instead of doing one fixed thing
# the routine (the old fixed behaviours) that carries out each thing an "auto" player may decide to do
ROUTINE_OF = {Behavior.FARMING: "farm", Behavior.MEDITATING: "meditate", Behavior.IDLE: "idle", Behavior.EVENT: "event",
              Behavior.HOSTILE: "hostile"}


class NullSocket:
    """Socket-compatible sink for a server-owned session with no remote client."""

    def __init__(self, port: int):
        self.port = int(port)

    def getsockname(self) -> tuple[str, int]:
        return ("127.0.0.1", self.port)

    def sendall(self, _: bytes) -> None:
        return

    def settimeout(self, _: float) -> None:
        return

    def setsockopt(self, *_: Any) -> None:
        return

    def shutdown(self, *_: Any) -> None:
        return

    def close(self) -> None:
        return


@dataclass(frozen=True)
class SimulatedPlayerProfile:
    """One configured slot: who it is comes from the slot number, what it does from the behaviour."""

    slot: int
    behavior: str
    route: tuple[int, ...]
    line_id: int = 1
    map_id: int = 0                 # 0: the town for a meditating or battle player, a map of its own level for a hunter

    @property
    def character_id(self) -> int:
        return SIMULATED_CHARACTER_ID_BASE + self.slot

    @classmethod
    def from_dict(cls, value: dict[str, Any]) -> "SimulatedPlayerProfile":
        route = tuple(int(map_id) for map_id in value.get("route", ()) if int(map_id) > 0)
        return cls(
            slot=int(value.get("slot") or value["characterId"]),     # an old entry names its slot by its character id
            behavior=str(value.get("behavior") or "travel"),
            route=route,
            line_id=max(1, min(8, int(value.get("line", 1)))),
            map_id=max(0, int(value.get("mapId", 0))),
        )


class SimulatedPlayerActor:
    """One persistent character plus a small real-time behavior state machine."""

    def __init__(self, server: Any, hub: Any, profile: SimulatedPlayerProfile, wardrobe: Wardrobe):
        self.server = server
        self.hub = hub
        self.profile = profile
        self.person: SimulatedPerson = generate_person(SEED_BASE + profile.slot)
        self.random = random.Random(self.person.seed)
        self.wardrobe = wardrobe
        self.skill_ids = wardrobe.skills_for(self.random, self.person)
        map_id = profile.map_id or (
            wardrobe.hunting_map_for(self.random, self.person)
            if profile.behavior in ("farm", AUTO_BEHAVIOR) else TOWN_MAP_ID
        )
        state = build_state(server, self.person, profile.character_id, map_id, 1_450, 862, self.skill_ids)
        self.session = server.FakeFlashSession(
            NullSocket(server.SERVER_PORT),
            ("127.0.0.1", 40_000 + profile.slot % 20_000),
            "127.0.0.1",
            server.SinglePlayerStore.in_memory(state),
            hub,
        )
        self.session.simulated_look = wardrobe.outfit(self.random, self.person)
        self.session.pvp_mode = FIGHT_MODE            # out of peace mode: it can be fought like any player, and may fight back
        self.hostile = HostileRoutine(self)
        self.session.account_name = self.person.name
        self.session.selected_character_id = profile.character_id
        self.session.line_id = profile.line_id
        self.session.wire_mode = "text"
        self.session.entered_game = True
        self.session.server_simulated = True
        self.session.simulated_behavior = profile.behavior
        self.session.simulated_primary_behavior = profile.behavior
        self.session._prepare_map_objects()
        self._ground_session_position()
        self.target_object_id = 0
        self.target_x = self.session.x
        self.target_y = self.session.y
        self.next_attack_at = 0.0
        self.next_decision_at = 0.0
        self.next_map_change_at = time.monotonic() + self.random.uniform(50.0, 110.0)
        self.next_hop_at = 0.0
        self.empty_since = 0.0           # since when there has been nothing to fight on this map
        self.stay_until = 0.0            # it came to keep a real player company and stays here, fighting or not
        self.rotations_seen = 0
        self.next_meditation_replay_at = 0.0
        self.meditation_target_x = self.session.x
        self.meditation_target_y = self.session.y
        self.route_index = 0
        self.last_broadcast_action = 1
        # The world tick runs all actors one after another.  Use the real elapsed
        # time between ticks so a busy tick never makes the next absolute
        # position arrive before the velocity tween has finished on remote clients.
        self.last_tick_at = time.monotonic()
        self.motion_interval_seconds = max(VISIBLE_TICK_SECONDS)
        self.closed = False
        self.activities = activities_for(self)
        self.activity = self.activities[0] if profile.behavior == "muye_battle" else None     # the one it is taking part in
        self.last_combat_at = 0.0
        self.planner = (
            BehaviorPlanner(self.person, self.random, time.monotonic())
            if profile.behavior == AUTO_BEHAVIOR
            else None
        )
        self.hub.enter_world(self.session)
        self._enter_behavior(ROUTINE_OF[Behavior.FARMING] if self.planner else profile.behavior, time.monotonic())

    @property
    def behavior(self) -> str:
        return str(self.session.simulated_behavior)

    def _broadcast(self, payload: str) -> None:
        for peer in self.hub.visible_peers(self.session):
            if getattr(peer, "server_simulated", False):
                continue
            peer.send_text(payload)

    def real_observer_count(self) -> int:
        return sum(
            1
            for peer in self.hub.visible_peers(self.session)
            if not getattr(peer, "server_simulated", False)
        )

    def close(self) -> None:
        """Remove this server-owned session from the live world."""
        if self.closed:
            return
        self.closed = True
        self.hub.leave_world(self.session)
        self.session.entered_game = False

    def _ground_session_position(self) -> None:
        """Keep the simulated authority on the same footholds used by clients."""
        current_map = self.session.current_map
        if current_map is None:
            return
        x, y, foothold = current_map.ground_position(
            self.session.x,
            self.session.y,
            self.session.character.foothold,
        )
        self.session.x = int(x)
        self.session.y = int(y)
        self.session.character.x = self.session.x
        self.session.character.y = self.session.y
        self.session.character.foothold = int(foothold)

    def _enter_behavior(self, behavior: str, now: float) -> None:
        if self.session.healing_active:
            self._broadcast(
                f"{self.server.op(self.server.ServerOpcode.HEAL_STATE)}:1:"
                f"{self.server.op(self.server.HealState.STOPPED)}:"
                f"{self.session.character.character_id}:0"
            )
        self.session.healing_active = False
        self.session.healing_partner_id = 0
        self.session.simulated_behavior = behavior
        self.target_object_id = 0
        self.next_decision_at = now
        if behavior == "meditate":
            self._choose_meditation_target()
            self.next_meditation_replay_at = 0.0

    def _choose_meditation_target(self) -> None:
        current_map = self.session.current_map
        points: list[tuple[int, int]] = []
        if current_map is not None:
            points.extend((npc.x, npc.y) for npc in current_map.npcs)
            points.extend((portal.x, portal.y) for portal in current_map.portals.values())
        if not points:
            self.meditation_target_x = self.session.x
            self.meditation_target_y = self.session.y
            return
        point_index = self.profile.character_id % len(points)
        lane = (self.profile.character_id // max(1, len(points))) % 7 - 3
        base_x, base_y = points[point_index]
        target_x, target_y, _ = current_map.ground_position(
            base_x + lane * 42,
            base_y,
            0,
        )
        self.meditation_target_x = target_x
        self.meditation_target_y = target_y

    def _choose_walk_target(self) -> None:
        current_map = self.session.current_map
        points: list[tuple[int, int]] = []
        if current_map is not None:
            points.extend((npc.x, npc.y) for npc in current_map.npcs)
            points.extend((monster.x, monster.y) for monster in self.session.monsters.values())
            points.extend((portal.x, portal.y) for portal in current_map.portals.values())
        if points:
            self.target_x, self.target_y = self.random.choice(points)
            self.target_x += (self.profile.character_id % 7 - 3) * 24
        else:
            self.target_x = self.session.x + self.random.randint(-260, 260)
            self.target_y = self.session.y

    def _broadcast_move(self, next_x: int, next_y: int) -> bool:
        """Publish one grounded walk step and report whether it moved.

        A target on another foothold can be projected back to the current
        foothold at exactly the same coordinates.  Sending a walk animation
        for that no-op makes remote clients show an AI player running in
        place.  Treat that case as a stop instead of emitting another walk
        packet.
        """
        session = self.session
        previous_x = session.x
        previous_y = session.y
        previous_foothold = int(session.character.foothold)
        if session.current_map is not None:
            next_x, next_y, foothold = session.current_map.ground_position(
                int(next_x),
                int(next_y),
                session.character.foothold,
            )
            session.character.foothold = int(foothold)
        moved = (
            int(next_x) != previous_x
            or int(next_y) != previous_y
            or int(session.character.foothold) != previous_foothold
        )
        if not moved:
            # Do not leave a stale walk animation running forever when the
            # target is outside the current floor or was clamped to an edge.
            if self.last_broadcast_action in (6, 7):
                self._broadcast_action(1, force=True)
            return False
        session.x = int(next_x)
        session.y = int(next_y)
        session.character.x = session.x
        session.character.y = session.y
        session.direction = 1 if session.x >= previous_x else -1
        interval = max(0.05, min(1.0, float(self.motion_interval_seconds)))
        velocity_x = round((session.x - previous_x) / interval)
        # The position has already been projected onto a foothold. Sending the
        # slope delta as vertical velocity makes the remote client's gravity
        # solver fight the foothold and produces the familiar ground-scrape.
        velocity_y = 0
        # MovementList.newState is MovementStatus, not MovementAction. A walk
        # is action 3, encoded as 6 (right) or 7 (left); 3 is a standing state.
        movement_state = 6 if session.direction > 0 else 7
        self.last_broadcast_action = movement_state
        duration_ms = round(interval * 1000)
        payload = ":".join(
            str(value)
            for value in (
                self.server.op(self.server.ServerOpcode.MOVE_PLAYER),
                0,
                session.character.character_id,
                0,
                0,
                session.x,
                session.y,
                velocity_x,
                velocity_y,
                2,
                movement_state,
                duration_ms,
                session.character.foothold,
            )
        )
        self._broadcast(payload)
        return True

    def _broadcast_action(self, action: int, *, force: bool = False) -> None:
        """Publish a zero-distance action transition for remote clients."""
        action = int(action)
        movement_status = (action << 1) | (0 if self.session.direction > 0 else 1)
        if not force and movement_status == self.last_broadcast_action:
            return
        session = self.session
        payload = ":".join(
            str(value)
            for value in (
                self.server.op(self.server.ServerOpcode.MOVE_PLAYER),
                0,
                session.character.character_id,
                0,
                0,
                session.x,
                session.y,
                0,
                0,
                2,
                movement_status,
                0,
                session.character.foothold,
            )
        )
        self._broadcast(payload)
        self.last_broadcast_action = movement_status

    def _walk_toward(self, x: int, y: int, speed: float = 115.0) -> bool:
        current_map = self.session.current_map
        if current_map is not None:
            # Walk on the actor's current floor.  The real client changes
            # floors through ladders/portals; feeding a diagonal target into
            # ground_position instead causes repeated zero-distance steps.
            current_floor = current_map.footholds.get(
                int(self.session.character.foothold)
            )
            target_x, target_y, target_foothold = current_map.ground_position(
                int(x), int(y), 0
            )
            if current_floor is not None and current_floor.x1 != current_floor.x2:
                if target_foothold != current_floor.foothold_id:
                    target_x = max(current_floor.left, min(current_floor.right, int(x)))
                    target_y = current_floor.y_at(target_x)
                x, y = target_x, target_y
        dx = float(x - self.session.x)
        dy = float(y - self.session.y)
        distance = math.hypot(dx, dy)
        if distance <= 18.0:
            if self.last_broadcast_action in (6, 7):
                self._broadcast_action(1, force=True)
            return True
        interval = max(0.05, min(1.0, float(self.motion_interval_seconds)))
        step = min(distance, speed * interval)
        next_x = round(self.session.x + dx / distance * step)
        next_y = round(self.session.y + dy / distance * step)
        moved = self._broadcast_move(next_x, next_y)
        # A floor edge or a non-walkable target is a completed route point;
        # let the behavior choose another target rather than retrying forever.
        return distance <= step + 18.0 or not moved

    def _normal_monsters(self) -> list[Any]:
        result = []
        for monster in self.session.monsters.values():
            if monster.hp <= 0 or monster.respawn_at:
                continue
            definition = self.server.GAME_DATA_CATALOG.get_monster_definition(monster.template_id)
            if definition is None or definition.boss or WEALTH_MICE[0] <= monster.template_id <= WEALTH_MICE[1]:
                continue
            result.append(monster)
        return result

    def _refresh_due_monsters_without_player_controller(self, now: float) -> None:
        if self.hub.monster_controller(self.session) is not None:
            return
        for monster in self.session.monsters.values():
            if monster.hp > 0 or not monster.respawn_at or now < monster.respawn_at:
                continue
            definition = self.server.GAME_DATA_CATALOG.get_monster_definition(
                monster.template_id
            )
            monster.x = monster.spawn_x
            monster.y = monster.spawn_y
            monster.foothold = monster.spawn_foothold
            self.session._configure_monster_variant(monster, definition)
            monster.respawn_at = 0.0
            monster.target_character_id = 0
            monster.next_move_at = 0.0
            monster.next_attack_at = 0.0
            monster.client_velocity_x = 0
            monster.client_velocity_y = 0
            monster.client_movement_action = 1
            monster.last_movement_broadcast_at = 0.0
            monster.movement_distance_remainder = 0.0
            monster.patrol_moving = False
            monster.skill_statuses.clear()
            self.session._send_visible(self.session._monster_spawn_payload(monster))

    def _is_on_my_floor(self, monster: Any) -> bool:
        return int(monster.foothold) == int(self.session.character.foothold)

    def _monsters_on_my_floor(self, monsters: list[Any]) -> list[Any]:
        return [monster for monster in monsters if self._is_on_my_floor(monster)]

    def _pick_target(self, monsters: list[Any]) -> Any | None:
        """A monster on the floor the player stands on, else (it walks nowhere else) the nearest one, which it will hop to."""
        pool = self._monsters_on_my_floor(monsters) or sorted(
            monsters, key=lambda monster: abs(monster.x - self.session.x) + abs(monster.y - self.session.y))[:3]
        pool = sorted(pool, key=lambda monster: monster.object_id)
        return pool[self.profile.character_id % len(pool)] if pool else None

    def _hop_to_floor_of(self, target: Any, x: int, now: float) -> None:
        """The simulated player cannot climb, so it jumps to the target's floor now and then (a visible snap to the new spot)."""
        if now < self.next_hop_at:
            return
        self.next_hop_at = now + HOP_SECONDS
        session = self.session
        session.x, session.y = int(x), int(target.y)
        session.character.foothold = int(target.foothold)
        self._ground_session_position()
        self._broadcast_action(1, force=True)

    def _move_to_another_hunting_map(self, now: float) -> None:
        """Where there is nothing to fight it goes to a map with monsters its level can take on."""
        for _ in range(8):
            map_id = self.wardrobe.hunting_map_for(self.random, self.person, spread=6)
            if map_id and map_id != self.session.character.map_id:
                break
        else:
            return
        self.session._warp_to_map(map_id)
        self._ground_session_position()
        self._broadcast_action(1, force=True)
        self.target_object_id = 0
        self.empty_since = 0.0
        self.next_map_change_at = now + self.random.uniform(50.0, 110.0)

    def _leave_a_map_with_nothing_to_fight(self, monsters: list[Any], now: float) -> bool:
        """True when it is leaving: the map has no monster to hunt for EMPTY_MAP_SECONDS (a town, a boss-only map, all of them killed and not back yet)."""
        if monsters or now < self.stay_until:
            self.empty_since = 0.0
            return False
        self.empty_since = self.empty_since or now
        if now - self.empty_since < EMPTY_MAP_SECONDS:
            return False
        self._move_to_another_hunting_map(now)
        return True

    def _tick_farm(self, now: float) -> None:
        self._refresh_due_monsters_without_player_controller(now)
        monsters = self._normal_monsters()
        if self._leave_a_map_with_nothing_to_fight(monsters, now):
            return
        target = self.session.monsters.get(self.target_object_id)
        if target not in monsters or not self._is_on_my_floor(target) and self._monsters_on_my_floor(monsters):
            target = self._pick_target(monsters)
            self.target_object_id = target.object_id if target is not None else 0
        if target is None:
            if now >= self.next_decision_at:
                self._choose_walk_target()
                self.next_decision_at = now + self.random.uniform(4.0, 9.0)
            self._walk_toward(self.target_x, self.target_y, 95.0)
            return
        approach_x = target.x + (self.profile.character_id % 5 - 2) * 24
        if not self._is_on_my_floor(target):
            self._hop_to_floor_of(target, approach_x, now)
            return
        if not self._walk_toward(approach_x, target.y, 130.0):
            return
        if now < self.next_attack_at:
            return
        self.next_attack_at = now + self.random.uniform(1.1, 2.2)
        self.last_combat_at = now
        skill_id = self.random.choice(self.skill_ids) if self.skill_ids else 0
        self.session._broadcast_player_attack_info(
            character_id=self.session.character.character_id,
            skill_id=skill_id,
            skill_level=max(1, min(20, self.session.character.level // 8)),
            x=self.session.x,
            y=self.session.y,
            monsters=(target.object_id,),
            stance=0,
            direction=self.session.direction,
            tag={"semantic": "simulated_farm"},
        )
        with self.hub.lock:
            if target.hp <= 0 or target.respawn_at:
                return
            requested = max(1, round(target.max_hp * self.random.uniform(0.035, 0.075)))
            damage = self.session._monster_damage_amount(target, requested)
            target.hp -= damage
            self.session._send_visible(
                f"{self.server.op(self.server.ServerOpcode.DAMAGE_MONSTER)}:"
                f"{target.object_id}:{damage}"
            )
            self.session._send_visible(
                f"{self.server.op(self.server.ServerOpcode.SHOW_MONSTER_HP)}:"
                f"{target.object_id}:{round(target.hp * 100 / target.max_hp)}"
            )
            if target.hp == 0:
                self.session._handle_monster_killed(target, critical=False)
                self.target_object_id = 0

    def _tick_meditate(self, now: float) -> None:
        if not self._walk_toward(
            self.meditation_target_x,
            self.meditation_target_y,
            90.0,
        ):
            return
        # The original client renders the sitting body only after receiving
        # the explicit sit action. Sending HEAL_STATE alone creates the aura
        # but leaves a prior/invalid movement state on remote players.
        if not self.session.healing_active:
            self.session.healing_active = True
            self.next_meditation_replay_at = 0.0
        if now < self.next_meditation_replay_at:
            return
        self.next_meditation_replay_at = now + MEDITATION_REPLAY_SECONDS
        self._broadcast_action(7, force=True)
        self._broadcast(
            f"{self.server.op(self.server.ServerOpcode.HEAL_STATE)}:1:"
            f"{self.server.op(self.server.HealState.SINGLE)}:"
            f"{self.session.character.character_id}:0"
        )
        progression = self.session.store.state.progression
        progression.meditation_experience_remainder += max(1, self.session.character.level // 4)
        progression.meditation_chakra_remainder += max(1, self.session.character.level // 12)

    def _tick_walk_behavior(self, now: float, *, speed: float) -> None:
        if now >= self.next_decision_at:
            self._choose_walk_target()
            self.next_decision_at = now + self.random.uniform(7.0, 15.0)
        if self._walk_toward(self.target_x, self.target_y, speed):
            self.next_decision_at = min(self.next_decision_at, now + self.random.uniform(1.5, 4.0))

    def _change_route_map(self, now: float) -> None:
        if not self.profile.route or now < self.next_map_change_at:
            return
        self.route_index = (self.route_index + 1) % len(self.profile.route)
        target_map_id = self.profile.route[self.route_index]
        if target_map_id != self.session.character.map_id:
            self.session._warp_to_map(target_map_id)
            self._ground_session_position()
            self._broadcast_action(1, force=True)
        self.next_map_change_at = now + self.random.uniform(55.0, 125.0)
        self.next_decision_at = now + self.random.uniform(2.0, 6.0)

    def _open_activity(self) -> Any | None:
        return next((activity for activity in self.activities if activity.is_open()), None)

    def _follow_planner(self, now: float) -> None:
        """An "auto" player asks its planner what to do and, when that changed, switches to the routine that does it."""
        session = self.session
        facts = Facts(
            now=now,
            hp_share=session.character.hp / max(1, session._current_max_hp()),
            chakra_share=session.character.mp / max(1, session._current_max_mp()),
            in_combat=now - self.last_combat_at < COMBAT_MEMORY_SECONDS,
            hit_by_player=self._pk_target(now) is not None,
            event_open=self._open_activity() is not None,
        )
        routine = ROUTINE_OF[self.planner.plan(facts)]
        if self.planner.rotations != self.rotations_seen:
            self.rotations_seen = self.planner.rotations
            if routine == "farm" and now >= self.stay_until:
                self._move_to_another_hunting_map(now)
        if routine == self.behavior:
            return
        if self.activity is not None and routine != "event":
            self.activity.leave()
            self.activity = None
        if routine == "event":
            self.activity = self._open_activity()
        self._enter_behavior(routine, now)

    def _pk_target(self, now: float) -> Any | None:
        """The real player it is angry with or goes after; None when it has no one it may fight."""
        return self.hostile.provoker(now) or self.hostile.would_pick_a_fight_with(now)

    def _tick_hostile(self, now: float) -> None:
        target = self._pk_target(now)
        if target is None:
            self.planner.calm_down(now)
            self._tick_farm(now)
            return
        self.hostile.tick(target, now)

    def tick(self, now: float) -> None:
        elapsed = max(0.05, min(1.0, now - self.last_tick_at))
        self.last_tick_at = now
        self.motion_interval_seconds = elapsed
        if self.planner is not None:
            self._follow_planner(now)
        behavior = self.behavior
        if behavior == "farm":
            self._tick_farm(now)
        elif behavior == "meditate":
            self._tick_meditate(now)
        elif behavior in ("muye_battle", "event") and self.activity is not None:
            self.activity.step(now)
        elif behavior == "hostile":
            self._tick_hostile(now)
        elif behavior == "idle":
            self._tick_walk_behavior(now, speed=90.0)                # strolls
        elif behavior == "quest":
            self._tick_walk_behavior(now, speed=105.0)
            self._change_route_map(now)
        else:
            self._tick_walk_behavior(now, speed=120.0)
            self._change_route_map(now)


class ManagerState(str, Enum):
    DISABLED = "disabled"
    STARTING = "starting"
    RUNNING = "running"
    STOPPING = "stopping"
    STOPPED = "stopped"
    ERROR = "error"


@dataclass
class ActorRuntime:
    actor: SimulatedPlayerActor
    next_due_at: float
    state: str = "idle"
    tick_count: int = 0
    error_count: int = 0
    visible_observers: int = 0
    last_tick_at: float = 0.0
    last_delay_ms: float = 0.0
    max_delay_ms: float = 0.0
    last_error: str = ""


class SimulatedPlayerManager:
    def __init__(self, server: Any, hub: Any, config_path: Path):
        self.server = server
        self.hub = hub
        self.config_path = config_path
        self.actors: list[SimulatedPlayerActor] = []
        self.runtimes: dict[int, ActorRuntime] = {}
        self.lock = threading.RLock()                   # the actor list and the status counters
        self._ticking = threading.Lock()                # one world tick at a time runs the actors
        self.state = ManagerState.DISABLED
        self.started_at = 0.0
        self.stopped_at = 0.0
        self.tick_count = 0
        self.error_count = 0
        self.delay_total_ms = 0.0
        self.max_delay_ms = 0.0
        self.last_error = ""

    def _load_profiles(self) -> list[SimulatedPlayerProfile]:
        if not self.config_path.is_file():
            raise ValueError("模拟玩家配置不存在；不会自动创建或恢复旧人机")
        payload = json.loads(self.config_path.read_text(encoding="utf-8"))
        raw_players = payload.get("players", ())
        if not isinstance(raw_players, list):
            raise ValueError("模拟玩家配置 players 必须是数组")
        profiles = [
            SimulatedPlayerProfile.from_dict(value)
            for value in raw_players
            if isinstance(value, dict) and bool(value.get("enabled", True))
        ]
        if not profiles:
            raise ValueError("模拟玩家配置中没有已启用的测试角色")
        if len(profiles) > MAX_TEST_PLAYERS:
            raise ValueError(
                f"第一阶段最多启用 {MAX_TEST_PLAYERS} 个测试角色，当前配置为 {len(profiles)} 个"
            )
        slots = [profile.slot for profile in profiles]
        if len(slots) != len(set(slots)):
            raise ValueError("模拟玩家配置包含重复的编号")
        return profiles

    def start(self) -> int:
        with self.lock:
            if self.state in {ManagerState.STARTING, ManagerState.RUNNING}:
                return len(self.actors)
            self.state = ManagerState.STARTING
            self.last_error = ""
        created: list[SimulatedPlayerActor] = []
        try:
            profiles = self._load_profiles()
            wardrobe = Wardrobe.from_game_data(self.server.GAME_DATA_CATALOG, Path(self.server.GAME_DATA_PATH).parent.parent / "swf")
            now = time.monotonic()
            for profile in profiles:
                created.append(SimulatedPlayerActor(self.server, self.hub, profile, wardrobe))
            with self.lock:
                self.actors = created
                self.runtimes = {
                    actor.profile.character_id: ActorRuntime(
                        actor=actor,
                        next_due_at=now + actor.random.uniform(0.0, START_SPREAD_SECONDS),
                    )
                    for actor in created
                }
                self.started_at = time.time()
                self.stopped_at = 0.0
                self.tick_count = 0
                self.error_count = 0
                self.delay_total_ms = 0.0
                self.max_delay_ms = 0.0
                self.state = ManagerState.RUNNING
            print(
                f"[simulated-player-ai] started {len(created)} live players",
                flush=True,
            )
            return len(created)
        except Exception as exc:
            for actor in reversed(created):
                try:
                    actor.close()
                except Exception:
                    pass
            with self.lock:
                self.actors = []
                self.runtimes = {}
                self.last_error = str(exc)
                self.error_count += 1
                self.state = ManagerState.ERROR
            raise

    def stop(self) -> int:
        with self.lock:
            if self.state in {ManagerState.DISABLED, ManagerState.STOPPED}:
                self.state = ManagerState.STOPPED
                return 0
            self.state = ManagerState.STOPPING
            actors = tuple(self.actors)
        close_errors: list[str] = []
        with self._ticking:                             # a tick in progress finishes before the actors leave
            for actor in actors:
                try:
                    actor.close()
                except Exception as exc:
                    close_errors.append(str(exc))
        with self.lock:
            self.actors = []
            self.runtimes = {}
            self.stopped_at = time.time()
            if close_errors:
                self.error_count += len(close_errors)
                self.last_error = close_errors[-1]
                self.state = ManagerState.ERROR
            else:
                self.state = ManagerState.STOPPED
        print(f"[simulated-player-ai] stopped {len(actors)} live players", flush=True)
        return len(actors)

    def reload(self) -> int:
        self.stop()
        return self.start()

    def _next_interval(self, visible: bool) -> float:
        low, high = VISIBLE_TICK_SECONDS if visible else BACKGROUND_TICK_SECONDS
        return random.uniform(low, high)

    def tick(self, now: float | None = None) -> int:
        """Let the actors whose time has come take their turn (called from a real player's world tick); returns how many did.

        Two world ticks never run the actors at once: the second one returns at once. The turns of one call share a small time budget."""
        if self.state is not ManagerState.RUNNING or not self._ticking.acquire(blocking=False):
            return 0
        try:
            now = time.monotonic() if now is None else now
            started = time.perf_counter()
            ran = 0
            for runtime in sorted(self.runtimes.values(), key=lambda value: value.next_due_at):
                if runtime.next_due_at > now:
                    break
                self._run_actor(runtime, now)
                ran += 1
                if time.perf_counter() - started > ACTOR_BUDGET_SECONDS:
                    break
            return ran
        finally:
            self._ticking.release()

    def _run_actor(self, runtime: ActorRuntime, now: float) -> None:
        delay_ms = max(0.0, (now - runtime.next_due_at) * 1000.0)
        runtime.state = "running"
        error_message = ""
        try:
            runtime.visible_observers = runtime.actor.real_observer_count()
            runtime.actor.tick(now)
            runtime.tick_count += 1
            runtime.last_tick_at = time.time()
            runtime.last_delay_ms = delay_ms
            runtime.max_delay_ms = max(runtime.max_delay_ms, delay_ms)
            runtime.state = "idle"
        except Exception as exc:
            runtime.error_count += 1
            runtime.last_error = str(exc)
            runtime.state = "error"
            error_message = str(exc)
            print(
                f"[simulated-player-ai] character={runtime.actor.profile.character_id}: {exc}",
                flush=True,
            )
        finally:
            with self.lock:
                self.tick_count += 1
                self.delay_total_ms += delay_ms
                self.max_delay_ms = max(self.max_delay_ms, delay_ms)
                if error_message:
                    self.error_count += 1
                    self.last_error = error_message
            runtime.next_due_at = time.monotonic() + self._next_interval(runtime.visible_observers > 0)

    def wake_for_observer(self, session: Any) -> int:
        if getattr(session, "server_simulated", False) or not getattr(
            session, "entered_game", False
        ):
            return 0
        now = time.monotonic()
        woken = 0
        with self.lock:
            if self.state is not ManagerState.RUNNING:
                return 0
            for runtime in self.runtimes.values():
                actor_session = runtime.actor.session
                if (
                    actor_session.line_id == session.line_id
                    and actor_session.character.map_id == session.character.map_id
                    and actor_session.copy_instance_id == session.copy_instance_id
                ):
                    runtime.next_due_at = min(runtime.next_due_at, now)
                    woken += 1
        return woken or self._bring_company_to(session)

    def _bring_company_to(self, session: Any) -> int:
        """A real player on an ordinary map nobody simulated is on gets a few of its line's players to keep it company (they stay and play there)."""
        if getattr(session, "active_copy_id", None) is not None:
            return 0
        with self.lock:
            company = [
                runtime.actor for runtime in self.runtimes.values()
                if runtime.actor.session.line_id == session.line_id and runtime.actor.profile.behavior == AUTO_BEHAVIOR
            ][:COMPANY_PER_PLAYER]
        for actor in company:
            actor.stay_until = time.monotonic() + COMPANY_STAY_SECONDS
            actor.session._warp_to_map(session.character.map_id)
            actor._ground_session_position()
            actor._broadcast_action(1, force=True)
        return len(company)

    def status(self) -> dict[str, Any]:
        configured_count = 0
        config_error = ""
        if self.config_path.is_file():
            try:
                configured_count = len(self._load_profiles())
            except Exception as exc:
                config_error = str(exc)
        now = time.time()
        monotonic_now = time.monotonic()
        with self.lock:
            actor_rows = [
                {
                    "characterId": runtime.actor.profile.character_id,
                    "name": runtime.actor.session.character.name,
                    "behavior": runtime.actor.behavior,
                    "line": runtime.actor.session.line_id,
                    "mapId": runtime.actor.session.character.map_id,
                    "state": runtime.state,
                    "visibleObservers": runtime.visible_observers,
                    "tickCount": runtime.tick_count,
                    "errorCount": runtime.error_count,
                    "lastDelayMs": round(runtime.last_delay_ms, 2),
                    "maxDelayMs": round(runtime.max_delay_ms, 2),
                    "nextTickInMs": round(max(0.0, runtime.next_due_at - monotonic_now) * 1000),
                    "lastError": runtime.last_error,
                }
                for runtime in self.runtimes.values()
            ]
            return {
                "state": self.state.value,
                "configured": self.config_path.is_file() and not config_error,
                "configPath": str(self.config_path),
                "configuredPlayerCount": configured_count,
                "maxTestPlayers": MAX_TEST_PLAYERS,
                "runningPlayerCount": len(self.actors),
                "visiblePlayerCount": sum(
                    1 for runtime in self.runtimes.values() if runtime.visible_observers > 0
                ),
                "tickCount": self.tick_count,
                "errorCount": self.error_count,
                "averageDelayMs": round(
                    self.delay_total_ms / self.tick_count if self.tick_count else 0.0,
                    2,
                ),
                "maxDelayMs": round(self.max_delay_ms, 2),
                "uptimeSeconds": round(now - self.started_at) if self.started_at else 0,
                "lastError": config_error or self.last_error,
                "actors": actor_rows,
            }


_MANAGER: SimulatedPlayerManager | None = None


def get_simulated_player_manager(server: Any, hub: Any) -> SimulatedPlayerManager:
    global _MANAGER
    if _MANAGER is None:
        config_path = hub.accounts.path.with_name("simulated_players.json")
        _MANAGER = SimulatedPlayerManager(server, hub, config_path)
    return _MANAGER


def start_simulated_players(server: Any, hub: Any) -> SimulatedPlayerManager | None:
    """Start configured actors once after protocol patches have been installed."""
    manager = get_simulated_player_manager(server, hub)
    if not manager.config_path.is_file():
        return None
    manager.start()
    return manager


def tick_simulated_players(now: float) -> int:
    """The simulated players' turn on a real player's world tick."""
    manager = _MANAGER
    return manager.tick(now) if manager is not None else 0


def notify_real_session_visibility(session: Any) -> int:
    manager = _MANAGER
    return manager.wake_for_observer(session) if manager is not None else 0
