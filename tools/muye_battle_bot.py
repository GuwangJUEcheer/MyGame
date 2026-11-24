"""System robots for 木叶大战: server-owned players that join the battle when it opens, fight each other and stand in the rosters.

A robot is one of the simulated players (simulated_player_ai.py) with the behaviour `muye_battle`; this is its brain. While the
battle's window is open it joins like a real player (so the teams stay balanced and the rosters, scores and 连杀 titles all work), walks
the floor it stands on, and hits the nearest robot of the other team in range. Real players are never its targets, but a real player
can fight the robots like any other player of the other team: their hits are settled here every tick, and a robot that dies stands
up again at its team's spawn a few seconds later. When the window closes the robot leaves the map.

The hits go through the same code as a real player's (PendingPvpHit and handle_player_damage), so damage, critical hits, elements,
kill credit, fame and the scoreboards need nothing of their own.
"""
from __future__ import annotations

import time
from typing import Any

BATTLE_SECTION = "muye_battle"
BATTLE_MAP_ID = 507_000_000
TEAM_SPAWN_PORTAL = {1: "3", 2: "0"}          # the portals the two teams enter at
ATTACK_RANGE = 160                             # pixels, sideways, on the same floor
ATTACK_SECONDS = (1.3, 2.4)                    # between two swings
REVIVE_SECONDS = 4.0
JOIN_RETRY_SECONDS = 5.0
DASH_AFTER_SECONDS = 10.0                      # with no enemy on its floor for this long a robot crosses to an enemy's floor
DASH_GAP = 120
WALK_SPEED = 125.0
HIT_LIFETIME_SECONDS = 5.0
BASIC_ATTACK = 0                               # skill id of the plain attack
HIT_LIFE_FRACTION = 0.10                       # a robot's swing takes at least this share of the enemy's life: a fight lasts about ten swings


class MuyeBattleBrain:
    """What one `muye_battle` robot does each tick; `actor` is its SimulatedPlayerActor."""

    def __init__(self, actor: Any):
        self.actor = actor
        self.next_attack_at = 0.0
        self.next_join_at = 0.0
        self.died_at = 0.0
        self.lonely_since = 0.0

    @property
    def session(self) -> Any:
        return self.actor.session

    def tick(self, now: float) -> None:
        session = self.session
        if not self._window_open():
            self._stand_down()
            return
        if session.muye_battle_team not in (1, 2):
            self._join(now)
            return
        session._settle_due_pvp_hits(now)
        if session._is_dead():
            self._revive_when_due(now)
            return
        self.died_at = 0.0
        enemies = self.enemies()
        same_floor = [enemy for enemy in enemies if self._on_my_floor(enemy)]
        if same_floor:
            self.lonely_since = 0.0
            self._fight(min(same_floor, key=lambda enemy: abs(enemy.x - session.x)), now)
        elif enemies:
            self._cross_to_an_enemy(enemies, now)
        else:
            self.lonely_since = 0.0
            self.actor._walk_toward(session.x, session.y)      # stand still

    # --- the window and the rosters ------------------------------------------------------------------------
    def _window_open(self) -> bool:
        raw = self.actor.server.GAME_DATA_CATALOG.huodong_config(BATTLE_SECTION)
        config = raw.get("0") if isinstance(raw.get("0"), dict) else {}
        active, _ = self.session._activity_window_state(config)
        return bool(active)

    def _join(self, now: float) -> None:
        if now < self.next_join_at:
            return
        self.next_join_at = now + JOIN_RETRY_SECONDS
        self.session._enter_muye_battle()
        self.actor._ground_session_position()

    def _stand_down(self) -> None:
        if self.session.muye_battle_team in (1, 2):
            self.session._leave_muye_battle()
            self.actor._ground_session_position()

    def enemies(self) -> list[Any]:
        """The living robots of the other team that are in the battle."""
        mine = self.session.muye_battle_team
        return [
            peer for peer in self.actor.hub.muye_battle_sessions()
            if peer.muye_battle_team in (1, 2) and peer.muye_battle_team != mine
            and getattr(peer, "server_simulated", False) and not peer._is_dead()
        ]

    def _on_my_floor(self, enemy: Any) -> bool:
        return int(enemy.character.foothold) == int(self.session.character.foothold)

    # --- moving and fighting -----------------------------------------------------------------------------------
    def _fight(self, enemy: Any, now: float) -> None:
        session = self.session
        side = 1 if enemy.x >= session.x else -1
        self.actor._walk_toward(enemy.x - side * DASH_GAP // 2, enemy.y, WALK_SPEED)
        if abs(enemy.x - session.x) <= ATTACK_RANGE and now >= self.next_attack_at:
            self.next_attack_at = now + self.actor.random.uniform(*ATTACK_SECONDS)
            self._attack(enemy, now)

    def _cross_to_an_enemy(self, enemies: list[Any], now: float) -> None:
        """No enemy shares the floor: after a while step over to the floor of the nearest one."""
        session = self.session
        if not self.lonely_since:
            self.lonely_since = now
        if now - self.lonely_since < DASH_AFTER_SECONDS:
            self.actor._walk_toward(session.x, session.y)
            return
        self.lonely_since = 0.0
        enemy = min(enemies, key=lambda peer: abs(peer.x - session.x) + abs(peer.y - session.y))
        side = 1 if session.muye_battle_team == 1 else -1
        x, y, foothold = session.current_map.ground_position(enemy.x - side * DASH_GAP, enemy.y, int(enemy.character.foothold))
        session.x, session.y = int(x), int(y)
        session.character.x, session.character.y = session.x, session.y
        session.character.foothold = int(foothold)
        self.actor._broadcast_action(1, force=True)

    def _attack(self, enemy: Any, now: float) -> None:
        """One plain swing: the animation for everyone watching, then the hit settled by the victim's own PvP code."""
        session = self.session
        server = self.actor.server
        attacker_id = session.character.character_id
        direction = 1 if enemy.x >= session.x else -1
        session.direction = direction
        session._broadcast_player_attack_info(
            character_id=attacker_id, skill_id=BASIC_ATTACK, skill_level=1, x=session.x, y=session.y,
            players=(enemy.character.character_id,), monsters=(), stance=0, direction=direction,
            tag={"semantic": "muye_battle_robot"},
        )
        hit = server.PendingPvpHit(
            skill_id=BASIC_ATTACK, skill_level=1, created_at=now, expires_at=now + HIT_LIFETIME_SECONDS, server_settle_at=now,
            attacker_x=session.x, attacker_y=session.y, target_x=enemy.x, target_y=enemy.y,
            map_id=session.character.map_id, line_id=session.line_id, copy_instance_id=session.copy_instance_id,
        )
        with enemy.combat_lock:
            enemy.pending_pvp_hits[attacker_id] = [hit]
        own_attack = session._current_attack
        session._current_attack = lambda: self._swing_strength(enemy, own_attack())
        try:
            enemy.handle_player_damage(
                f"{server.op(server.ClientOpcode.PLAYER_DAMAGE)}:{attacker_id}:0:0:{BASIC_ATTACK}:1:true:{direction}"
            )
        finally:
            session._current_attack = own_attack

    def _swing_strength(self, enemy: Any, own_attack: int) -> int:
        """The attack of one swing: the robot's own, or what it takes to cost the enemy HIT_LIFE_FRACTION of its life after defence."""
        base = self.session.MONSTER_DAMAGE_REDUCTION_BASE
        wanted = enemy._current_max_hp() * HIT_LIFE_FRACTION
        return max(own_attack, round(wanted * (base + max(0, enemy._current_defence())) / base))

    # --- dying -----------------------------------------------------------------------------------------------------------
    def _revive_when_due(self, now: float) -> None:
        """A fallen robot stands up at its team's spawn REVIVE_SECONDS later with full life."""
        session = self.session
        if not self.died_at:
            self.died_at = now
        if now - self.died_at < REVIVE_SECONDS:
            return
        with session.store.lock:
            session.character.hp = session._current_max_hp()
            session.character.mp = session._current_max_mp()
            session.store.save()
        session._clear_revive_state()
        session._warp_to_map(BATTLE_MAP_ID, TEAM_SPAWN_PORTAL[session.muye_battle_team])
        self.actor._ground_session_position()
        self.died_at = 0.0
