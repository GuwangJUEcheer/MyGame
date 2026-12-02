"""A simulated player turning on a real one: the existing PK rules, the player's own attack, and the ways out.

Nothing here decides who may hit whom: `_can_attack_player` of the game does (both sides out of peace mode, level 45 or more, in sight, not in one party), and a
town counts as a safe zone on top of it. The blow is settled by the victim's own PvP code like any player's, with the attacker's own attack, skills and chakra; death penalty
and criminal record are whatever that code does. It walks to the target on its own floor (no teleport), swings at the range of a plain attack, spends the skill's cooldown and chakra,
and lets go when the anger has run out, the target is gone or dead, or it has just been beaten once: a player is not hunted again for HUNT_GRACE_SECONDS.
"""
from __future__ import annotations

from typing import Any

from simulated_player_behavior import HOSTILE_SECONDS
from muye_battle_bot import ATTACK_RANGE, ATTACK_SECONDS, DASH_GAP, HIT_LIFETIME_SECONDS, WALK_SPEED

HUNT_GRACE_SECONDS = 60.0            # after a target fell, or the hunt gave up, it is left alone this long
PEACE_MODE, FIGHT_MODE = 1, 2        # pvp_mode: 1 cannot be attacked and cannot attack
INITIATE_AGGRESSION = 0.5            # only a player at least this aggressive picks a fight by itself, and only with a wanted one (crime above 0)
BASIC_ATTACK = 0


def is_safe_zone(map_definition: Any) -> bool:
    """A town (it has NPCs) or any map without monsters."""
    return map_definition is None or bool(map_definition.npcs) or not map_definition.monsters


class HostileRoutine:
    """The PK behaviour of one actor."""

    def __init__(self, actor: Any):
        self.actor = actor
        self.next_swing_at = 0.0
        self.left_alone_until: dict[int, float] = {}
        self.skill_ready_at: dict[int, float] = {}

    @property
    def session(self) -> Any:
        return self.actor.session

    # ---- who it may fight

    def provoker(self, now: float) -> Any | None:
        """The real player that hit it last, while it is still angry about it and may be fought."""
        hit = self.session.provoked_by
        target = self._real_player(hit[0]) if hit and now - hit[1] <= HOSTILE_SECONDS else None
        return target if target is not None and self.may_fight(target, now) else None

    def would_pick_a_fight_with(self, now: float) -> Any | None:
        """A real player with a criminal record in sight, for a player aggressive enough to go after one."""
        if self.actor.person.temperament.aggression < INITIATE_AGGRESSION:
            return None
        for peer in self.actor.hub.visible_peers(self.session):
            if not getattr(peer, "server_simulated", False) and peer.character.crime > 0 and self.may_fight(peer, now):
                return peer
        return None

    def may_fight(self, target: Any, now: float) -> bool:
        session = self.session
        return (
            not is_safe_zone(session.current_map)
            and self.left_alone_until.get(target.character.character_id, 0.0) <= now
            and not target._is_dead()
            and not session._is_dead()
            and session._can_attack_player(target)
        )

    def _real_player(self, character_id: int) -> Any | None:
        peer = self.actor.hub.sessions_by_character.get(character_id)
        return peer if peer is not None and not getattr(peer, "server_simulated", False) else None

    # ---- the fight

    def tick(self, target: Any, now: float) -> None:
        session = self.session
        if int(target.character.foothold) != int(session.character.foothold):
            return                                           # another floor: it does not climb or teleport after anybody
        side = 1 if target.x >= session.x else -1
        self.actor._walk_toward(target.x - side * DASH_GAP // 2, target.y, WALK_SPEED)
        if abs(target.x - session.x) <= ATTACK_RANGE and now >= self.next_swing_at:
            self.next_swing_at = now + self.actor.random.uniform(*ATTACK_SECONDS)
            self._strike(target, now)
            if target._is_dead():
                self.leave_alone(target, now)

    def leave_alone(self, target: Any, now: float) -> None:
        self.left_alone_until[target.character.character_id] = now + HUNT_GRACE_SECONDS
        self.session.provoked_by = None

    def _strike(self, target: Any, now: float) -> None:
        """One swing: the animation for everyone watching, then the hit settled by the victim's own PvP code."""
        session, server = self.session, self.actor.server
        skill_id, skill_level = self._pick_skill(now)
        attacker_id = session.character.character_id
        direction = 1 if target.x >= session.x else -1
        session.direction = direction
        session._broadcast_player_attack_info(
            character_id=attacker_id, skill_id=skill_id, skill_level=skill_level, x=session.x, y=session.y,
            players=(target.character.character_id,), monsters=(), stance=0, direction=direction, tag={"semantic": "simulated_hostile"},
        )
        hit = server.PendingPvpHit(
            skill_id=skill_id, skill_level=skill_level, created_at=now, expires_at=now + HIT_LIFETIME_SECONDS, server_settle_at=now,
            attacker_x=session.x, attacker_y=session.y, target_x=target.x, target_y=target.y,
            map_id=session.character.map_id, line_id=session.line_id, copy_instance_id=session.copy_instance_id,
        )
        with target.combat_lock:
            target.pending_pvp_hits[attacker_id] = [hit]
        target.handle_player_damage(f"{server.op(server.ClientOpcode.PLAYER_DAMAGE)}:{attacker_id}:0:0:{skill_id}:{skill_level}:true:{direction}")

    def _pick_skill(self, now: float) -> tuple[int, int]:
        """A skill that is off cooldown and that its chakra pays for (and pays it); the plain attack otherwise."""
        session, catalog = self.session, self.actor.server.GAME_DATA_CATALOG
        for skill_id in self.actor.random.sample(self.actor.skill_ids, len(self.actor.skill_ids)):
            definition = catalog.get_skill_definition(skill_id)
            level = session.store.state.skills[skill_id].level
            cost = definition.mp_costs.get(level, 0) if definition is not None else 0
            if definition is None or self.skill_ready_at.get(skill_id, 0.0) > now or session.character.mp < cost:
                continue
            self.skill_ready_at[skill_id] = now + definition.cooldown_ms(level) / 1000.0
            session.character.mp -= cost
            return skill_id, level
        return BASIC_ATTACK, 1
