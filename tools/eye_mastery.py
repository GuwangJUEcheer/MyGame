"""三大瞳术掌握: the rules of the 15th stage of the 写轮眼, kept apart from the server so they can be read and tested on their own.

It follows 净眼 (stage 14). Its bar takes 100,000 精魄 of any kind and is counted apart from 净眼's own bar (the stage data is
add_eye_mastery_stage.py). Once the stage is reached it gives, as the bar fills,

  - the full budget of the 写轮眼 for 生命, 查克拉, 攻击 and 防御 (from the stage data), and
  - 100 闪避 and 300 暴击 (per mille) (given here: the client's eye page has bars for nine attributes only).

When the bar is full the player can go on eating 精魄, like feeding a pet its potential. Each one adds a fixed amount by its
grade (叛忍精魄 is grade 1, 妖猴精魄 grade 2 ... 岩甲精魄 grade 14):

    攻击 +(grade + 1)    防御 +grade    生命 +5 * grade

and every grade point (the grade of each 精魄 eaten, which is also what 自由防御 counts) slowly adds 闪避 and 暴击 as well, up to a ceiling
(FREE_EVASION_MAX, FREE_CRITICAL_MAX) that keeps the totals below the game's own cap of 500 per mille.

Those 精魄 count against a limit (FREE_LIMIT_STEP at first). The limit can only be raised once it has been reached: the first
精魄 eaten at the limit lifts it by another step, so the player may keep eating without end.

The state lives in the save's generic cultivation dictionary (the keys below).
"""
from __future__ import annotations

STAGE = 15

# --- the save's keys (progression.stage_progress) -----------------------------------------------------------------
EATEN_KEY = "写轮眼:自由吞噬"
LIMIT_KEY = "写轮眼:自由上限"
ATTACK_KEY = "写轮眼:自由攻击"
DEFENCE_KEY = "写轮眼:自由防御"
LIFE_KEY = "写轮眼:自由生命"

# --- the numbers -----------------------------------------------------------------------------------------------------
FIRST_SPIRIT_ID = 15_022_001
GRADE_COUNT = 14
FULL_EVASION = 100                       # per mille: the game caps both at 500
FULL_CRITICAL = 300
FREE_LIMIT_STEP = 10_000
LIFE_PER_GRADE = 5
POINTS_PER_EVASION = 700                 # grade points of 精魄 eaten past the full bar for +1 闪避 (100 精魄 of grade 7)
POINTS_PER_CRITICAL = 1_400              # ... for +1 暴击
FREE_EVASION_MAX = 300                   # with the bar's 100: 400 of the cap's 500
FREE_CRITICAL_MAX = 150                  # with the bar's 300: 450
EVASION_MAX = FULL_EVASION + FREE_EVASION_MAX      # the most this system can give
CRITICAL_MAX = FULL_CRITICAL + FREE_CRITICAL_MAX
BAR = 100_000                            # what the client's 闪避 and 暴击 bars run to


def spirit_grade(item_id: int) -> int:
    """1 for 叛忍精魄 up to 14 for 岩甲精魄, 0 for anything that is not one of the fourteen."""
    grade = item_id - FIRST_SPIRIT_ID + 1
    return grade if 1 <= grade <= GRADE_COUNT else 0


def grade_bonus(grade: int) -> dict[str, int]:
    """What one 精魄 of the grade adds."""
    return {"atk": grade + 1, "def": grade, "maxhp": LIFE_PER_GRADE * grade}


def full_bar_extras(progress: int, requirement: int) -> dict[str, int]:
    """The 闪避 and 暴击 the filling bar has given so far."""
    share = min(progress, requirement) / requirement if requirement > 0 else 1
    return {"avd": round(FULL_EVASION * share), "bsk": round(FULL_CRITICAL * share)}


def limit_of(stage_progress: dict[str, int]) -> int:
    return max(FREE_LIMIT_STEP, stage_progress.get(LIMIT_KEY, 0))


def eat(stage_progress: dict[str, int], item_id: int, count: int) -> int:
    """Eat `count` 精魄 of the item beyond the full bar; returns how many were taken (all of them, the limit has no top)."""
    grade = spirit_grade(item_id)
    if grade == 0 or count <= 0:
        return 0
    eaten, limit = stage_progress.get(EATEN_KEY, 0), limit_of(stage_progress)
    remaining = count
    while remaining > 0:
        if eaten >= limit:
            limit += FREE_LIMIT_STEP
        taken = min(remaining, limit - eaten)
        eaten += taken
        remaining -= taken
    stage_progress[EATEN_KEY], stage_progress[LIMIT_KEY] = eaten, limit
    for key, attribute in ((ATTACK_KEY, "atk"), (DEFENCE_KEY, "def"), (LIFE_KEY, "maxhp")):
        stage_progress[key] = stage_progress.get(key, 0) + grade_bonus(grade)[attribute] * count
    return count


def eaten_bonus(stage_progress: dict[str, int]) -> dict[str, int]:
    """The 攻击, 防御 and 生命 all the free 精魄 have added."""
    return {
        "atk": stage_progress.get(ATTACK_KEY, 0),
        "def": stage_progress.get(DEFENCE_KEY, 0),
        "maxhp": stage_progress.get(LIFE_KEY, 0),
    }


def free_extras(stage_progress: dict[str, int]) -> dict[str, int]:
    """The 闪避 and 暴击 the 精魄 eaten past the full bar have added: the grade points eaten are exactly the 自由防御 total (防御 +grade each)."""
    points = max(0, stage_progress.get(DEFENCE_KEY, 0))
    return {"avd": min(FREE_EVASION_MAX, points // POINTS_PER_EVASION), "bsk": min(FREE_CRITICAL_MAX, points // POINTS_PER_CRITICAL)}


def on_bar(value: int, maximum: int) -> int:
    """A 闪避 or 暴击 value as the client's bars show it: the most this system can give is BAR."""
    return min(BAR, round(value * BAR / maximum))
