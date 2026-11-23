"""仙人模式 (Sage Mode): the rules, kept apart from the server so they can be read and tested on their own.

A player cultivates the mode in levels (修行层), and there is no highest one: every level adds the same share of the
bonus and the next level only costs more (up to a ceiling the 查克拉精华 cap allows).

  level      the power of the mode. At level 10 it gives what 万花筒写轮眼-须佐之男二阶段 gives (HP 1,000,000, attack 420,000,
             defence 210,000 ...), and each level after the tenth adds a tenth of that again, for ever.
  energy     自然能量, spent while the mode is on (one point every six seconds) and gathered slowly while it is off, or at
             once with 查克拉精华. The most it can hold grows with the level (100 + 10 per level).
  仙术       every class ninjutsu the player knows can be raised to its 仙术 with 查克拉精华; while the mode is on it hits
             harder, by 1.5 + 0.15 per level (x3 at level 10, x16.5 at level 100).

The state lives in the save's generic cultivation dictionaries (the keys below).
"""
from __future__ import annotations

# --- the save's keys ----------------------------------------------------------------------------------------
LEVEL_KEY = "仙人"            # progression.stages
ENERGY_KEY = "仙人:能量"       # progression.stage_progress
ACTIVE_KEY = "仙人:开启"       # progression.stage_progress, 1 while the mode is on
ART_KEY_PREFIX = "仙术:"       # progression.stage_progress, 1 for every skill raised to its 仙术

# --- the levels ------------------------------------------------------------------------------------------------
LEVEL_NAMES = ("初窥仙道", "妙木山修行", "蛙组结印", "感知自然", "仙人化", "仙人之体", "完全仙人", "仙法·极", "仙人合一", "六道仙人之境")
BENCHMARK_LEVEL = 10                     # the level that equals the 须佐之男二阶段
BENCHMARK_STAGE = 7                      # 写轮眼 stage 7: 万花筒写轮眼-须佐之男二阶段
OPEN_COST = 1_000_000
COST_PER_LEVEL = 500_000                 # going from level n to n+1 costs n x this ...
COST_CEILING = 10_000_000                # ... but never more than this
ATTRIBUTE_CEILING = 1_000_000_000        # one attribute's bonus never goes past this (the wire format is a 32-bit integer)

# --- the energy ------------------------------------------------------------------------------------------------
ENERGY_BASE_CAP, ENERGY_CAP_PER_LEVEL = 100, 10
ABSORB_COST, ABSORB_GAIN = 100_000, 20   # essence for energy, any time
ENTER_MINIMUM = 10                       # the least energy the mode can be entered with
DRAIN_SECONDS = 6.0                      # one energy point per this many seconds while the mode is on
REGEN_SECONDS = 15.0                     # one energy point per this many seconds while it is off (and the level is 1+)

# --- the arts --------------------------------------------------------------------------------------------------
ART_COST = 300_000
CLASS_JUTSU_FIRST_PREFIX, CLASS_JUTSU_LAST_PREFIX = 1, 4    # 火 水 雷 风 skills: ids 1xxxxxx - 4xxxxxx
ART_BASE_MULTIPLIER, ART_MULTIPLIER_PER_LEVEL = 1.5, 0.15


def level_name(level: int) -> str:
    """The name of a level; past the tenth they are numbered."""
    if level <= 0:
        return "未修行"
    if level <= len(LEVEL_NAMES):
        return LEVEL_NAMES[level - 1]
    return f"仙人无极·第{level - len(LEVEL_NAMES)}重"


def level_up_cost(level: int) -> int:
    """The 查克拉精华 it takes to go from this level to the next (the cost of opening for level 0)."""
    if level <= 0:
        return OPEN_COST
    return min(COST_CEILING, COST_PER_LEVEL * level)


def energy_cap(level: int) -> int:
    return ENERGY_BASE_CAP + ENERGY_CAP_PER_LEVEL * max(0, level)


def scaled_attributes(benchmark: dict[str, int], level: int) -> dict[str, int]:
    """The mode's bonus: the benchmark's attributes times level / 10, each held under the ceiling."""
    if level <= 0:
        return {}
    return {name: min(ATTRIBUTE_CEILING, value * level // BENCHMARK_LEVEL) for name, value in benchmark.items()}


def art_multiplier(level: int) -> float:
    """How much harder a 仙术 hits while the mode is on."""
    return ART_BASE_MULTIPLIER + ART_MULTIPLIER_PER_LEVEL * max(0, level)


def is_class_jutsu(skill_id: int) -> bool:
    return CLASS_JUTSU_FIRST_PREFIX <= skill_id // 1_000_000 <= CLASS_JUTSU_LAST_PREFIX


def art_key(skill_id: int) -> str:
    return f"{ART_KEY_PREFIX}{skill_id}"
