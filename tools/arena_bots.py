"""Arena opponents that are not real accounts: a persisted roster of generated players.

Each bot is a plain dict (see ``generate_roster``); the server turns one into an
``ArenaOpponentSnapshot`` when it is shown in the arena or challenged. A bot has no
character save, so its rank lives only in the roster file.
"""
from __future__ import annotations

import json
import os
import random
import threading
from pathlib import Path
from typing import Any

BOT_ID_BASE = 3_000_000
LEVEL_RANGE = (50, 120)
ATTACK_RANGE = (2_000, 50_000)
DEFENCE_RANGE = (500, 30_000)
MAX_HP_RANGE = (20_000, 500_000)

_SURNAMES = (
    "木叶", "砂隐", "雾隐", "云隐", "岩隐", "雨隐", "音隐", "草隐", "瀑布", "月光",
    "赤砂", "白牙", "苍蓝", "烈火", "寒冰", "疾风", "雷鸣", "幻影", "暗夜", "晨曦",
)
_GIVEN_NAMES = (
    "影", "刃", "岚", "霜", "炎", "雷", "风", "月", "夜", "星",
    "鸣", "牙", "彻", "凛", "冽", "翔", "隼", "鹰", "狼", "狐",
    "忍", "斩", "破", "灭", "归", "尘", "渊", "曜", "烬", "澈",
)
_TITLES = ("", "", "", "之", "·")


def _lerp(low: int, high: int, strength: float) -> int:
    return round(low + (high - low) * strength)


def _bot_name(rng: random.Random, taken: set[str]) -> str:
    while True:
        title = rng.choice(_TITLES)
        name = rng.choice(_SURNAMES) + title + rng.choice(_GIVEN_NAMES) + rng.choice(_GIVEN_NAMES)
        if name not in taken:
            taken.add(name)
            return name


def generate_roster(
    *,
    count: int,
    ranks: list[int],
    templates: list[dict[str, Any]],
    seed: int = 208,
) -> list[dict[str, Any]]:
    """Make ``count`` bots; the best rank gets the strongest stats, the worst the weakest.

    ``templates`` supply the look and ninjutsu (face, hair, gender, job, equipped_look, ...) of
    real characters, so every generated player is dressed with data the client can render.
    """
    rng = random.Random(seed)
    ordered_ranks = sorted(ranks)[:count]
    taken: set[str] = set()
    roster = []
    for index, rank in enumerate(ordered_ranks):
        strength = 1.0 - index / max(1, len(ordered_ranks) - 1)
        wobble = lambda: min(1.0, max(0.0, strength + rng.uniform(-0.04, 0.04)))  # noqa: E731
        template = rng.choice(templates)
        roster.append(
            {
                "id": BOT_ID_BASE + index + 1,
                "name": _bot_name(rng, taken),
                "rank": rank,
                "level": _lerp(*LEVEL_RANGE, wobble()),
                "attack": _lerp(*ATTACK_RANGE, wobble()),
                "defence": _lerp(*DEFENCE_RANGE, wobble()),
                "max_hp": _lerp(*MAX_HP_RANGE, wobble()),
                "critical": _lerp(50, 4_000, wobble()),
                "dexterity": _lerp(20, 600, wobble()),
                "attack_speed": 160,
                "walk_speed": 100,
                **{key: template[key] for key in (
                    "job", "gender", "face", "hair", "skin_color", "ling_face",
                    "ling_color", "equipped_look", "shenqi_ids", "skills",
                )},
            }
        )
    return roster


class ArenaBotRoster:
    """Thread-safe view of the roster file; it is re-read when the file changes."""

    def __init__(self, path: Path):
        self.path = path
        self._lock = threading.RLock()
        self._mtime = None
        self._bots: dict[int, dict[str, Any]] = {}

    def _refresh_locked(self) -> None:
        try:
            mtime = self.path.stat().st_mtime_ns
        except OSError:
            self._bots, self._mtime = {}, None
            return
        if mtime == self._mtime:
            return
        payload = json.loads(self.path.read_text(encoding="utf-8"))
        self._bots = {int(bot["id"]): bot for bot in payload.get("bots", [])}
        self._mtime = mtime

    def bots(self) -> list[dict[str, Any]]:
        with self._lock:
            self._refresh_locked()
            return list(self._bots.values())

    def get(self, bot_id: int) -> dict[str, Any] | None:
        with self._lock:
            self._refresh_locked()
            return self._bots.get(int(bot_id))

    def set_rank(self, bot_id: int, rank: int) -> None:
        with self._lock:
            self._refresh_locked()
            bot = self._bots.get(int(bot_id))
            if bot is None:
                return
            bot["rank"] = int(rank)
            self._write_locked()

    def _write_locked(self) -> None:
        temporary = self.path.with_name(f".{self.path.name}.{os.getpid()}.tmp")
        try:
            temporary.write_text(
                json.dumps({"version": 1, "bots": list(self._bots.values())}, ensure_ascii=False),
                encoding="utf-8",
            )
            temporary.replace(self.path)
        finally:
            temporary.unlink(missing_ok=True)
        self._mtime = self.path.stat().st_mtime_ns
