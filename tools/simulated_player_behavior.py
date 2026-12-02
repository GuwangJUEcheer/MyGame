"""What a simulated player decides to do: five behaviours and the rules that move it between them.

FARMING     look for monsters, walk to them, fight
MEDITATING  sit and recover HP and chakra
HOSTILE     a real player attacked it: it answers for a while, then calms down
EVENT       a world activity it chose to join is open
IDLE        a short rest

The planner knows nothing of the game's objects: it is told a few facts (`Facts`) and answers with a behaviour. It is cheap, so the world tick may ask it every
turn; it only thinks when a check is due, or when something happened that cannot wait (hit, activity opened or closed). A player that is fighting, in an
activity or answering a hit is not pulled out of it by the timer.
"""
from __future__ import annotations

import random
from dataclasses import dataclass
from enum import Enum

from simulated_player_generator import SimulatedPerson

CHECK_SECONDS = (1.0, 3.0)             # how often the state is looked at (HP, chakra, the end of a rest)
REVIEW_SECONDS = (30.0, 120.0)         # how often the main behaviour is reconsidered
MEDITATE_BELOW = 0.35                  # HP or chakra share that sends it to rest
MEDITATE_UNTIL = 0.90                  # and the share that lets it go on
HOSTILE_SECONDS = 20.0                 # how long it stays angry after a hit
IDLE_SECONDS = (5.0, 20.0)
IDLE_CHANCE_AT_REVIEW = 0.3            # times its restlessness


class Behavior(str, Enum):
    FARMING = "farming"
    MEDITATING = "meditating"
    HOSTILE = "hostile"
    EVENT = "event"
    IDLE = "idle"


@dataclass(frozen=True)
class Facts:
    now: float
    hp_share: float
    chakra_share: float
    in_combat: bool          # it hit or was hit a moment ago
    hit_by_player: bool      # a real player hit it since the last look
    event_open: bool         # an activity it could join is open


class BehaviorPlanner:
    def __init__(self, person: SimulatedPerson, rng: random.Random, now: float):
        self.person = person
        self.rng = rng
        self.behavior = Behavior.FARMING
        self.next_check_at = now + person.decision_offset_seconds
        self.next_review_at = now + person.decision_offset_seconds + rng.uniform(*REVIEW_SECONDS)
        self.until = 0.0                      # when a timed behaviour (hostile, idle) ends
        self.joined_event = False

    def plan(self, facts: Facts) -> Behavior:
        immediate = self._event_driven_change(facts)
        if immediate is not None:
            self._enter(immediate, facts.now)
        elif facts.now >= self.next_check_at:
            self.next_check_at = facts.now + self.rng.uniform(*CHECK_SECONDS)
            self._look_at(facts)
        return self.behavior

    def calm_down(self, now: float) -> None:
        """Whatever it was angry about is over."""
        if self.behavior is Behavior.HOSTILE:
            self._enter(Behavior.FARMING, now)

    def _event_driven_change(self, facts: Facts) -> Behavior | None:
        """What cannot wait for the next check."""
        if facts.hit_by_player and self.rng.random() < self.person.temperament.aggression:
            return Behavior.HOSTILE
        if facts.event_open and not self.joined_event and self.behavior is not Behavior.EVENT:
            self.joined_event = True          # decided once per opening: asking again each turn would make everyone join
            if self.rng.random() < self.person.temperament.activity_willingness:
                return Behavior.EVENT
        if not facts.event_open:
            self.joined_event = False
            if self.behavior is Behavior.EVENT:
                return Behavior.FARMING
        return None

    def _look_at(self, facts: Facts) -> None:
        if self.behavior is Behavior.EVENT:
            return
        if self.behavior is Behavior.HOSTILE:
            if facts.now >= self.until:
                self._enter(Behavior.FARMING, facts.now)
            return
        if self.behavior is Behavior.MEDITATING:
            if min(facts.hp_share, facts.chakra_share) >= MEDITATE_UNTIL:
                self._enter(Behavior.FARMING, facts.now)
            return
        if self.behavior is Behavior.IDLE:
            if facts.now >= self.until:
                self._enter(Behavior.FARMING, facts.now)
            return
        if min(facts.hp_share, facts.chakra_share) < MEDITATE_BELOW:
            self._enter(Behavior.MEDITATING, facts.now)
        elif facts.now >= self.next_review_at and not facts.in_combat:
            self.next_review_at = facts.now + self.rng.uniform(*REVIEW_SECONDS)
            if self.rng.random() < IDLE_CHANCE_AT_REVIEW * self.person.temperament.restlessness:
                self._enter(Behavior.IDLE, facts.now)

    def _enter(self, behavior: Behavior, now: float) -> None:
        self.behavior = behavior
        if behavior is Behavior.HOSTILE:
            self.until = now + HOSTILE_SECONDS
        elif behavior is Behavior.IDLE:
            self.until = now + self.rng.uniform(*IDLE_SECONDS)
