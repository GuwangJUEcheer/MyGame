"""Who a simulated player is: made from one seed, so the same slot is always the same person.

Level, attribute points, name, appearance and temperament are drawn once, here, and never re-drawn while the player lives. The level comes from a normal
distribution cut off at 1..100; the attribute points are what a real character of that level has earned (`ap_budget`, the game's own per-level growth),
split by the player's fighting style, so a simulated player is never stronger or weaker than its level allows. The budget is a function that
can be swapped for the ninja power-rating system when it exists.
"""
from __future__ import annotations

import random
from dataclasses import dataclass
from typing import Callable

MIN_LEVEL, MAX_LEVEL = 1, 100
LEVEL_MEAN, LEVEL_STDDEV = 50.0, 20.0              # configurable: the shape of the crowd
BASE_MAX_HP, BASE_MAX_MP = 500, 200                 # a level-1 character
HP_PER_LEVEL, MP_PER_LEVEL = 25, 10                 # what each level-up adds (see _grant_experience)
JOBS = (100, 200, 300, 400)                         # the four jobs of character creation; 200 and 400 are the female ones

FAMILY_NAMES = ("宇智波", "旗木", "猿飞", "日向", "奈良", "山中", "秋道", "犬冢", "油女", "春野", "漩涡", "波风", "千手", "志村", "水无月", "药师", "迪达", "角都")
GIVEN_NAMES = ("影丸", "雾斗", "凛", "岚", "苍", "夜叉", "疾风", "晓", "雷牙", "翔", "樱舞", "霜", "炎", "琥珀", "千夏", "凪", "朔", "月读", "云雀", "银")

# attack, defence, speed, constitution: the shares of the attribute points each fighting style puts where
STYLE_WEIGHTS = {
    "attacker": (0.55, 0.10, 0.15, 0.20),
    "guardian": (0.15, 0.40, 0.10, 0.35),
    "swift": (0.25, 0.10, 0.45, 0.20),
    "balanced": (0.30, 0.20, 0.20, 0.30),
}
STYLE_JITTER = 0.15                                 # how far one player's split may stray from its style's, as a share of each weight


def ap_budget(level: int) -> int:
    """The attribute points a real character has earned by this level: 5 per level-up, 10 from level 70 on."""
    return sum(10 if reached >= 70 else 5 for reached in range(2, level + 1))


@dataclass(frozen=True)
class Temperament:
    aggression: float            # 0..1: how readily it turns on a real player once provoked
    activity_willingness: float  # 0..1: how likely it joins a world activity
    restlessness: float          # 0..1: how often it idles or changes map


@dataclass(frozen=True)
class SimulatedPerson:
    seed: int
    name: str
    level: int
    job: int
    face: int
    hair: int
    skin_color: int
    style: str
    attribute_points: dict[str, int]       # ap_atk, ap_def, ap_dex, ap_phy: they add up to the budget of the level
    max_hp: int
    max_mp: int
    temperament: Temperament
    decision_offset_seconds: float         # staggers this player's decisions from everyone else's


def level_from_normal(rng: random.Random, mean: float = LEVEL_MEAN, stddev: float = LEVEL_STDDEV) -> int:
    """A level from a normal distribution, drawn again until it falls inside 1..100 (so the ends are not piled up)."""
    while True:
        level = round(rng.gauss(mean, stddev))
        if MIN_LEVEL <= level <= MAX_LEVEL:
            return level


def split_points(rng: random.Random, budget: int, style: str) -> dict[str, int]:
    """The whole budget over the four attributes by the style's weights with a little personal drift; the parts always add up to the budget."""
    weights = [weight * (1 + rng.uniform(-STYLE_JITTER, STYLE_JITTER)) for weight in STYLE_WEIGHTS[style]]
    total = sum(weights)
    parts = [int(budget * weight / total) for weight in weights]
    parts[0] += budget - sum(parts)                  # the rounding leftover goes to the main attribute
    return dict(zip(("ap_atk", "ap_def", "ap_dex", "ap_phy"), parts))


def generate_person(
    seed: int,
    *,
    level_mean: float = LEVEL_MEAN,
    level_stddev: float = LEVEL_STDDEV,
    budget: Callable[[int], int] = ap_budget,
) -> SimulatedPerson:
    rng = random.Random(seed)
    level = level_from_normal(rng, level_mean, level_stddev)
    style = rng.choice(tuple(STYLE_WEIGHTS))
    job = rng.choice(JOBS)
    return SimulatedPerson(
        seed=seed,
        name=rng.choice(FAMILY_NAMES) + rng.choice(GIVEN_NAMES),
        level=level,
        job=job,
        face=2 if job in (200, 400) else 1,
        hair=rng.randint(0, 3),
        skin_color=rng.randint(0, 2),
        style=style,
        attribute_points=split_points(rng, budget(level), style),
        max_hp=BASE_MAX_HP + HP_PER_LEVEL * (level - 1),
        max_mp=BASE_MAX_MP + MP_PER_LEVEL * (level - 1),
        temperament=Temperament(
            aggression=round(rng.random(), 2),
            activity_willingness=round(rng.uniform(0.2, 1.0), 2),
            restlessness=round(rng.random(), 2),
        ),
        decision_offset_seconds=round(rng.uniform(0.0, 3.0), 2),
    )
