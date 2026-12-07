"""How a simulated player takes part in a world activity: one small entry, one class per activity.

An activity says whether it is open for this player, takes a turn for it, and lets it go. Everything else is the game's own: the window of the activity, joining, the fights
(through the victim's own PvP code), the scores and the rankings are the code real players use, so a simulated player's result is never made up. An activity is added
here only after it was checked that a simulated player in it cannot take a real player's reward (see docs/模拟玩家实体化-阶段4.md).
"""
from __future__ import annotations

from typing import Any

from muye_battle_bot import MuyeBattleBrain


class MuyeBattleActivity:
    """木叶大战: the robots join a team, fight the other team and revive; the roster, score and 连杀 titles are the game's."""

    name = "muye_battle"

    def __init__(self, actor: Any):
        self.brain = MuyeBattleBrain(actor)

    def is_open(self) -> bool:
        return self.brain._window_open()

    def step(self, now: float) -> None:
        self.brain.tick(now)

    def leave(self) -> None:
        self.brain._stand_down()


def activities_for(actor: Any) -> list[MuyeBattleActivity]:
    return [MuyeBattleActivity(actor)]
