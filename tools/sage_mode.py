"""仙人模式 (Sage Mode): the rules, kept apart from the server so they can be read and tested on their own.

Opening the mode (1,000,000 查克拉精华) gives exactly what 万花筒写轮眼-须佐之男二阶段 gives (HP 1,000,000, attack
420,000, defence 210,000 ...). After that the player can 精进 it for ever: every 100,000 查克拉精华 put in adds 100
attack, 100 defence, 100 evasion and 1 critical for the first 1,000 of them, and less and less after that (no top).

  layer      1 once opened, then one more for every ten 精进 (a million essence). It names the mode, sets how much
             自然能量 can be held (100 + 10 per layer) and how hard a 仙术 hits (1.5 + 0.15 per layer).
  energy     自然能量, spent while the mode is on (one point every six seconds) and gathered slowly while it is off, or at
             once with 查克拉精华.
  仙术       every class ninjutsu the player knows can be raised to its 仙术 with 查克拉精华.

The state lives in the save's generic cultivation dictionaries (the keys below).
"""
from __future__ import annotations

# --- the save's keys ----------------------------------------------------------------------------------------
LEVEL_KEY = "仙人"            # progression.stages, 1 once the mode is opened
REFINE_KEY = "仙人:精进"       # progression.stage_progress, how many times it was 精进
ENERGY_KEY = "仙人:能量"       # progression.stage_progress
ACTIVE_KEY = "仙人:开启"       # progression.stage_progress, 1 while the mode is on
ART_KEY_PREFIX = "仙术:"       # progression.stage_progress, 1 for every skill raised to its 仙术

# --- the layers and the 精进 -----------------------------------------------------------------------------------
LEVEL_NAMES = ("初窥仙道", "妙木山修行", "蛙组结印", "感知自然", "仙人化", "仙人之体", "完全仙人", "仙法·极", "仙人合一", "六道仙人之境")
# The fixed part of the mode on the 800万 budget (仙术: 40万 attack, 25万 defence, 100万 life, 15万 chakra in all): what the +5% adds to the rest of the player makes up the remainder.
BENCHMARK = {"maxhp": 1_000_000, "maxmp": 150_000, "atk": 20_000, "def": 62_500, "atkspeed": 120, "wlkspeed": 60,
             "damage_reflect": 5, "damage_reduce": 4, "anqi_trigger": 7}
OPEN_COST = 1_000_000
REFINE_COST = 100_000
REFINES_PER_LAYER = 10
REFINE_GAIN = {"atk": 100, "def": 100, "avd": 100, "bsk": 1}    # per 精进
FREE_REFINES = 1_000                     # the first 精进 each give the full gain; after them every one gives less and less (there is still no top)
TAIL_REFINES, TAIL_EXPONENT = 1_000, 0.65
ATTRIBUTE_CEILING = 1_000_000_000        # one attribute's bonus never goes past this (the wire format is a 32-bit integer)

# --- what the mode does to the player's own stats and to the seals ---------------------------------------------
STAT_MULTIPLIER = 1.05
BOOSTED_STAT_RATE_PERCENT = round((STAT_MULTIPLIER - 1) * 100)   # attack, defence, critical and evasion are 5% more (they were four times)
CURSE_SEAL_SKILL_IDS = (3002, 3003)                       # 天之咒印 and 地之咒印: the mode is their upper replacement, they cannot run together
BUFF_SKILL_ID = 9461                                      # the skill whose icon shows in the Buff bar while the mode is on
BUFF_ICON_TYPE = 28                                       # CombatBuffType.LIGHT_SIGHT: the client draws the skill's icon and applies nothing
BUFF_MILLISECONDS = 24 * 60 * 60 * 1000                   # shown until the mode ends (the server takes it away itself)

# --- the energy ------------------------------------------------------------------------------------------------
ENERGY_BASE_CAP, ENERGY_CAP_PER_LEVEL = 100, 10
ABSORB_COST, ABSORB_GAIN = 100_000, 20   # essence for energy, any time
ENTER_MINIMUM = 10                       # the least energy the mode can be entered with
DRAIN_SECONDS = 6.0                      # one energy point per this many seconds while the mode is on
REGEN_SECONDS = 15.0                     # one energy point per this many seconds while it is off (and the level is 1+)

# --- the arts --------------------------------------------------------------------------------------------------
ART_COST = 300_000
CLASS_JUTSU_FAMILY_BY_JOB = {100: 1001, 200: 2001, 300: 3001, 400: 4001}    # 火 水 雷 风: a class jutsu id // 1000
ART_BASE_MULTIPLIER, ART_MULTIPLIER_PER_LEVEL = 1.5, 0.15


def level_name(level: int) -> str:
    """The name of a layer; past the tenth they are numbered."""
    if level <= 0:
        return "未修行"
    if level <= len(LEVEL_NAMES):
        return LEVEL_NAMES[level - 1]
    return f"仙人无极·第{level - len(LEVEL_NAMES)}重"


def layer(opened: bool, refines: int) -> int:
    return 1 + max(0, refines) // REFINES_PER_LAYER if opened else 0


def next_cost(opened: bool) -> int:
    """What the next step costs: opening the mode, or one 精进."""
    return REFINE_COST if opened else OPEN_COST


def energy_cap(level: int) -> int:
    return ENERGY_BASE_CAP + ENERGY_CAP_PER_LEVEL * max(0, level)


def effective_refines(refines: int) -> float:
    """How many full-strength 精进 the given number is worth: all of the first FREE_REFINES, then a power-law tail, so each further one adds less."""
    if refines <= FREE_REFINES:
        return float(max(0, refines))
    extra = refines - FREE_REFINES
    return FREE_REFINES + TAIL_REFINES / TAIL_EXPONENT * ((1 + extra / TAIL_REFINES) ** TAIL_EXPONENT - 1)


def attributes(benchmark: dict[str, int], refines: int) -> dict[str, int]:
    """The mode's bonus: the benchmark plus the 精进 gains (worth less and less past FREE_REFINES), each held under the ceiling."""
    result = dict(benchmark)
    worth = effective_refines(refines)
    for name, gain in REFINE_GAIN.items():
        if refines > 0:
            result[name] = result.get(name, 0) + round(gain * worth)
    return {name: min(ATTRIBUTE_CEILING, value) for name, value in result.items()}


def art_multiplier(level: int) -> float:
    """How much harder a 仙术 hits while the mode is on."""
    return ART_BASE_MULTIPLIER + ART_MULTIPLIER_PER_LEVEL * max(0, level)


def is_class_jutsu(skill_id: int, job: int) -> bool:
    """Only the player's own job's class ninjutsu (a 风遁 job's are 风遁·螺旋丸 and the like) can become 仙术."""
    return CLASS_JUTSU_FAMILY_BY_JOB.get(job) == skill_id // 1000


def art_key(skill_id: int) -> str:
    return f"{ART_KEY_PREFIX}{skill_id}"
