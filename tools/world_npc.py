"""Wandering ninja NPCs: they walk about, swing at the air now and then, say something from a preset list, and can be killed.

They are not players: each is a plain monster (a copy of a 叛忍's art, weak, never attacking first) placed in the open-world maps by
content_patches/add_world_npcs.py. This module holds what the server needs to know about them: which monsters they are, what they drop, how
often they act and what they say (the lines are in world_npc_lines.json: edit that file to change what they say, then restart the server).
"""
from __future__ import annotations

import json
import random
from dataclasses import dataclass
from pathlib import Path

LINES_FILE = Path(__file__).with_name('world_npc_lines.json')


@dataclass(frozen=True)
class NpcKind:
    template_id: int
    name: str
    source_mob: int        # the monster whose picture and moves this NPC copies
    level: int


KINDS = (
    NpcKind(2_100_190, '游历忍者', 1_000_004, 8),
    NpcKind(2_100_191, '修行忍者', 1_000_011, 26),
    NpcKind(2_100_192, '巡逻忍者', 1_000_012, 28),
    NpcKind(2_100_193, '流浪忍者', 1_000_029, 72),
    NpcKind(2_100_194, '老练的忍者', 1_000_046, 114),
)
TEMPLATE_IDS = frozenset(kind.template_id for kind in KINDS)

# what a killed NPC may drop: (item, count, chance per 10,000): 拉面 small to large often, the better ones and the 生命灵药 rarely
PRIZES = (
    (3_000_001, 2, 6_000), (3_000_002, 2, 4_000), (3_000_003, 1, 3_000),
    (3_000_004, 1, 1_000), (3_000_005, 1, 500), (3_000_006, 1, 200),
    (15_004_001, 1, 100),
)
CHAT_SECONDS = (25.0, 70.0)       # between two remarks of one NPC
TRAIN_SECONDS = (6.0, 18.0)       # between two swings at the air


def kind_for_level(level: float) -> NpcKind:
    """The NPC whose level is nearest to a map's monsters."""
    return min(KINDS, key=lambda kind: abs(kind.level - level))


def load_lines(path: Path = LINES_FILE) -> tuple[str, ...]:
    lines = json.loads(path.read_text(encoding='utf-8'))['lines']
    return tuple(line.replace(':', '：') for line in lines if line.strip())      # a colon would split the chat packet


class Routine:
    """When each NPC next swings and next speaks; the first times are spread out so they do not all act together."""

    def __init__(self, rng: random.Random, lines: tuple[str, ...] | None = None):
        self.rng = rng
        self.lines = load_lines() if lines is None else lines
        self.next_at: dict[tuple[int, str], float] = {}
        self.last_line: dict[int, str] = {}

    def due(self, npc_id: int, now: float) -> list[str]:
        """The activities ('train', 'say') this NPC should do now."""
        result = []
        for activity, window in (('train', TRAIN_SECONDS), ('say', CHAT_SECONDS)):
            key = (npc_id, activity)
            if key not in self.next_at:
                self.next_at[key] = now + self.rng.uniform(0, window[1])
            if now >= self.next_at[key]:
                result.append(activity)
                self.next_at[key] = now + self.rng.uniform(*window)
        return result

    def line_for(self, npc_id: int) -> str:
        """A line, never the same twice in a row for one NPC."""
        choices = [line for line in self.lines if line != self.last_line.get(npc_id)] or list(self.lines)
        self.last_line[npc_id] = self.rng.choice(choices)
        return self.last_line[npc_id]
