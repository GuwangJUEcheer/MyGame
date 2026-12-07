#!/usr/bin/env python3
"""Candidate numeric design (read-only on the game): budgets, growth timeline, monsters 10-200, boss ratings, challenge matrix.

Writes docs/数值方案-*.md, docs/数值方案-小怪完整表.csv and docs/figures/*.svg. Nothing here changes a game file.
Assumptions that cannot be read from the source are named in ASSUMPTIONS and printed in the documents.
"""
from __future__ import annotations

import csv
import math
import random
import statistics
import sys
from pathlib import Path

TOOLS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOLS))
import fake_flash_server as game  # noqa: E402

DOCS = TOOLS.parent / "docs"
FIGURES = DOCS / "figures"
CATALOG = game.GAME_DATA_CATALOG

ASSUMPTIONS = {
    "hits_per_second": 3.0,          # attacks a player lands per second (skills and plain attacks together); the client's real rate must be measured in game
    "skill_percent": 1.0,            # average skill damage as a share of attack
    "crit_rate": 0.30,               # a graduated player's critical rate (the game caps it at 50%)
    "crit_multiplier": 2.0,          # CRITICAL_DAMAGE_MULTIPLIER
    "boss_crit_rate": 0.20,          # share of boss blows that are critical (x2); the monster crit stats (1140-5000) are not on the player's 500 per-mille scale, so this is a stand-in
    "boss_attack_interval": 1.5,     # seconds between boss blows when nothing else is known (the world 四战 kages use 0.6)
    "player_def_per_attack": 0.5,    # 400万 / 800万
    "player_hp_per_attack": 1.875,   # 1500万 / 800万
}
HITS, CRIT, CRITX = ASSUMPTIONS["hits_per_second"], ASSUMPTIONS["crit_rate"], ASSUMPTIONS["crit_multiplier"]
EXPECTED_CRIT = 1 + CRIT * (CRITX - 1)

# ---- 1. the budgets (the user's numbers) -------------------------------------------------------------------------
ATTACK_BUDGET = [
    ("装备基础属性", 1_200_000), ("装备强化额外收益", 1_200_000), ("装备附加属性", 800_000), ("写轮眼", 1_000_000),
    ("轮回眼", 1_200_000), ("尾兽", 1_000_000), ("仙术", 400_000), ("白眼", 200_000), ("八门", 300_000), ("柔拳", 150_000),
    ("结印", 150_000), ("通灵兽有限培养", 200_000), ("变身卡", 100_000), ("人物基础及其他", 100_000),
]
GRADUATE = {"attack": 8_000_000, "defence": 4_000_000, "hp": 15_000_000, "chakra": 3_000_000}


# ---- 2. growth over play hours -----------------------------------------------------------------------------------
FINITE_HOURS, FINITE_ATTACK, FINITE_EXPONENT = 60.0, 8_000_000.0, math.log(0.25) / math.log(25 / 60)   # 25 h -> 2,000,000


def fit_unlimited_growth() -> tuple[float, float, float]:
    """A(t) = 8M + C*((1 + (t-60)/N)^p - 1) through (100h, 10M), (500h, 20M), (1000h, 30M): the p, N, C with the smallest error, p in 0.5..0.8."""
    points = [(100, 10e6), (500, 20e6), (1000, 30e6)]
    best = None
    for p in [x / 100 for x in range(50, 81, 5)]:
        for n in [10 ** (e / 10) for e in range(10, 50)]:
            shape = [((1 + (t - FINITE_HOURS) / n) ** p - 1) for t, _ in points]
            c = sum(s * (a - FINITE_ATTACK) for s, (_, a) in zip(shape, points)) / sum(s * s for s in shape)
            error = sum(((FINITE_ATTACK + c * s) - a) ** 2 for s, (_, a) in zip(shape, points))
            if best is None or error < best[0]:
                best = (error, p, n, c)
    return best[1], best[2], best[3]


P_UNLIMITED, N_UNLIMITED, C_UNLIMITED = fit_unlimited_growth()


def attack_at_hours(t: float) -> float:
    if t <= 0:
        return 0.0
    if t <= FINITE_HOURS:
        return FINITE_ATTACK * (t / FINITE_HOURS) ** FINITE_EXPONENT
    return FINITE_ATTACK + C_UNLIMITED * ((1 + (t - FINITE_HOURS) / N_UNLIMITED) ** P_UNLIMITED - 1)


def hours_to_reach(target: float) -> float:
    low, high = 0.0, 1e9
    for _ in range(200):
        mid = (low + high) / 2
        low, high = (mid, high) if attack_at_hours(mid) < target else (low, mid)
    return high


def marginal_per_hour(t: float) -> float:
    return (attack_at_hours(t + 0.5) - attack_at_hours(max(0.0, t - 0.5)))


# ---- 3. system stages ---------------------------------------------------------------------------------------------
BREAKTHROUGH_BOOST = 1.5      # the step into a breakthrough stage is this much bigger than the smooth step (budget is renormalized)


def breakthrough_stages(stages: int) -> set[int]:
    """The stages that feel like a break-through: a third of the way, two thirds, and the last."""
    return {round(stages / 3) + 1, round(2 * stages / 3) + 1, stages}


def stage_curve(budget: float, stages: int, exponent: float = 2.2) -> list[float]:
    """The total at each stage: smooth steps from budget * ((k-1)/(n-1))^exponent, the step into a breakthrough stage 1.5x its smooth size; stage 1 is nothing, the last is the budget."""
    smooth = [budget * ((k - 1) / (stages - 1)) ** exponent for k in range(1, stages + 1)]
    steps = [smooth[k] - smooth[k - 1] for k in range(1, stages)]
    boosted = [step * (BREAKTHROUGH_BOOST if (k + 2) in breakthrough_stages(stages) else 1.0) for k, step in enumerate(steps)]
    scale = budget / sum(boosted)
    values, total = [0.0], 0.0
    for step in boosted:
        total += step * scale
        values.append(total)
    return values


def stage_hours(total_hours: float, stages: int, exponent: float = 1.5) -> list[float]:
    """The hours each step costs: later steps cost more (they pay more), the total is `total_hours`."""
    weights = [k ** exponent for k in range(1, stages)]
    scale = total_hours / sum(weights)
    return [weight * scale for weight in weights]


def enhance_multiplier(level: int) -> float:
    """+0 -> x1.0 ... +25 -> x2.0 (the strengthening adds as much as the base): 1 + (s/25)^1.6."""
    return 1 + (level / 25) ** 1.6


# ---- 4. monsters ---------------------------------------------------------------------------------------------------
MONSTER_ANCHORS = {  # level: (attack, defence, hp): the reference values from the brief; below 100 the original monsters stay
    100: (4_500, 1_200, 400_000), 120: (12_000, 4_000, 1_200_000), 140: (35_000, 12_000, 3_200_000),
    160: (80_000, 30_000, 8_000_000), 180: (180_000, 80_000, 18_000_000), 200: (350_000, 180_000, 35_000_000),
}


def monster_curve(level: int) -> tuple[float, float, float]:
    levels = sorted(MONSTER_ANCHORS)
    level = max(levels[0], min(levels[-1], level))
    for low, high in zip(levels, levels[1:]):
        if low <= level <= high:
            share = (level - low) / (high - low)
            return tuple(math.exp(math.log(a) + share * (math.log(b) - math.log(a))) for a, b in zip(MONSTER_ANCHORS[low], MONSTER_ANCHORS[high]))
    return MONSTER_ANCHORS[levels[-1]]


def rating_of_monster(level: int, elite: bool) -> str:
    bands = ((50, "下忍"), (100, "中忍"), (150, "上忍"), (201, "准影"))
    name = next(label for limit, label in bands if level < limit)
    return name + ("（精英）" if elite else "")


def time_to_kill(player_attack: float, monster_defence: float, monster_hp: float) -> float:
    per_hit = max(1.0, player_attack - monster_defence) * ASSUMPTIONS["skill_percent"] * EXPECTED_CRIT
    return monster_hp / (per_hit * HITS)


# ---- 5. bosses -----------------------------------------------------------------------------------------------------
BOSS_HP_CAP = 2_000_000_000        # a body must stay below int32 (2,147,483,647); a x5 mutant is clamped there by the server (existing behaviour)
CHALLENGER_PER_ATTACK = 7          # the player attack a rating is designed for = 7 x its attack: the boss then needs ~60 blows to kill a player of that attack
RATINGS = {  # rating: (base attack from the brief, combat power index)
    "准影": (50_000, 50), "影级": (100_000, 100), "超影": (500_000, 1_000), "准六道": (800_000, 2_000), "六道": (1_200_000, 3_000),
    "六道高阶": (2_500_000, 6_000), "六道巅峰": (5_000_000, 12_000),
}
KILL_SECONDS = {"准影": 30, "影级": 40, "超影": 50, "准六道": 55, "六道": 60, "六道高阶": 60, "六道巅峰": 60}      # well inside the ~88 s a same-tier player survives
UNCHANGED_UP_TO_ID_LEVEL = 100          # the original 水木 .. 佩恩六道 (level <= 100, ids 2100001-2100009) stay exactly as they are
RATING_BY_KEYWORD = (  # first match wins
    ("六道仙人", "六道巅峰"), ("辉夜", "六道巅峰"), ("十尾", "六道高阶"), ("外道魔像", "六道高阶"), ("终极六道斑", "六道高阶"),
    ("六道带土", "六道"), ("六道鸣人", "六道"), ("重粒子鸣人", "六道"), ("终极鸣人", "六道"), ("宇智波斑", "准六道"), ("黑绝", "六道"),
    ("初代火影", "准六道"), ("二代火影", "超影"), ("仙人兜", "超影"), ("橙面具", "超影"), ("白面具", "超影"),
    ("【五影】", "影级"), ("【四战】水影", "影级"), ("【四战】雷影", "影级"), ("【四战】风影", "影级"), ("【四战】火影", "影级"), ("【四战】土影", "影级"),
    ("雷影", "准影"), ("水影", "准影"), ("土影", "影级"), ("鬼鲛", "准影"),
)


def rating_of_boss(name: str, level: int) -> str:
    for keyword, rating in RATING_BY_KEYWORD:
        if keyword in name:
            return rating
    if level >= 190:
        return "超影" if level < 195 else "准六道"
    if level >= 175:
        return "超影" if level >= 185 else "影级"
    return "影级" if level >= 150 else "准影"


def designed_boss(rating: str) -> dict[str, float]:
    """attack from the rating; built for a player of 7x that attack; defence = that player's attack (with the ratio formula it then takes half of each blow,
    and a x5 mutant, with five times the defence, still takes a sixth); life = the kill time at that attack, capped below int32."""
    attack, _ = RATINGS[rating]
    challenger = CHALLENGER_PER_ATTACK * attack
    defence = float(challenger)
    per_second = player_hit_on_boss(challenger, defence, "candidate") * ASSUMPTIONS["skill_percent"] * EXPECTED_CRIT * HITS
    return {"attack": attack, "defence": defence, "hp": min(BOSS_HP_CAP, per_second * KILL_SECONDS[rating]), "challenger": challenger,
            "wanted_hp": per_second * KILL_SECONDS[rating]}


# ---- 6. the fight --------------------------------------------------------------------------------------------------
def player_hit_on_boss(attack: float, boss_defence: float, formula: str) -> float:
    if formula == "current":                       # attack - defence, at least 1
        return max(1.0, attack - boss_defence)
    return attack * attack / (attack + boss_defence)   # candidate: the same curve as the blow on the player


def hit_on_player(boss_attack: float, player_defence: float, formula: str) -> float:
    if formula == "current":                       # monster attack x 100 / (100 + defence)
        return boss_attack * 100 / (100 + player_defence)
    return boss_attack * boss_attack / (boss_attack + player_defence)     # candidate: the same curve both ways


def simulate(player_attack: float, boss: dict[str, float], formula: str, interval: float, rounds: int = 200, seed: int = 1) -> dict[str, float]:
    rng = random.Random(seed)
    player_def, player_hp = player_attack * ASSUMPTIONS["player_def_per_attack"], player_attack * ASSUMPTIONS["player_hp_per_attack"]
    damage_to_boss = player_hit_on_boss(player_attack, boss["defence"], formula) * ASSUMPTIONS["skill_percent"]
    damage_to_player = hit_on_player(boss["attack"], player_def, formula)
    boss_crit = ASSUMPTIONS["boss_crit_rate"]
    wins, kill_times, survive = 0, [], []
    for _ in range(rounds):
        hp_boss, hp_player, t, next_boss = boss["hp"], player_hp, 0.0, interval
        while hp_boss > 0 and hp_player > 0 and t < 3_600:
            t += 1 / HITS
            hp_boss -= damage_to_boss * (CRITX if rng.random() < CRIT else 1.0)
            while next_boss <= t and hp_boss > 0:
                hp_player -= damage_to_player * (2.0 if rng.random() < boss_crit else 1.0)
                next_boss += interval
        if hp_boss <= 0 and hp_player > 0:
            wins += 1
        (kill_times if hp_boss <= 0 else survive).append(t)
    return {"win": wins / rounds, "kill_s": statistics.median(kill_times) if kill_times else float("inf"),
            "hit": damage_to_player, "hits_to_die": player_hp / damage_to_player if damage_to_player else float("inf"),
            "dps": damage_to_boss * HITS * EXPECTED_CRIT}


# ---- 7. pets ---------------------------------------------------------------------------------------------------------
def pet_unlimited(n: float, c: float, scale: float, p: float) -> float:
    """A(n) = C * ((1 + n/N)^p - 1)."""
    return c * ((1 + n / scale) ** p - 1)


# ---- svg ---------------------------------------------------------------------------------------------------------------
def svg_lines(path: Path, title: str, series: list[tuple[str, list[tuple[float, float]]]], x_label: str, y_label: str, log_x=False, log_y=False) -> None:
    width, height, left, bottom, top, right = 760, 420, 80, 50, 40, 150
    xs = [x for _, pts in series for x, _ in pts]
    ys = [y for _, pts in series for _, y in pts if y > 0 or not log_y]
    fx = (lambda v: math.log10(max(v, 1e-9))) if log_x else (lambda v: v)
    fy = (lambda v: math.log10(max(v, 1e-9))) if log_y else (lambda v: v)
    x0, x1, y0, y1 = fx(min(xs)), fx(max(xs)), fy(min(ys)), fy(max(ys))
    px = lambda v: left + (fx(v) - x0) / max(1e-9, x1 - x0) * (width - left - right)
    py = lambda v: height - bottom - (fy(v) - y0) / max(1e-9, y1 - y0) * (height - bottom - top)
    colors = ("#1f77b4", "#d62728", "#2ca02c", "#9467bd", "#ff7f0e", "#8c564b")
    parts = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" font-family="sans-serif" font-size="12">',
             f'<rect width="{width}" height="{height}" fill="white"/>', f'<text x="{left}" y="22" font-size="15" font-weight="bold">{title}</text>',
             f'<line x1="{left}" y1="{height - bottom}" x2="{width - right}" y2="{height - bottom}" stroke="#444"/>',
             f'<line x1="{left}" y1="{top}" x2="{left}" y2="{height - bottom}" stroke="#444"/>',
             f'<text x="{(left + width - right) / 2}" y="{height - 10}" text-anchor="middle">{x_label}</text>',
             f'<text x="16" y="{height / 2}" transform="rotate(-90 16 {height / 2})" text-anchor="middle">{y_label}</text>']
    for index, value in enumerate((min(ys), max(ys))):
        parts.append(f'<text x="{left - 6}" y="{py(value) + 4}" text-anchor="end">{value:,.0f}</text>')
    for value in (min(xs), max(xs)):
        parts.append(f'<text x="{px(value)}" y="{height - bottom + 16}" text-anchor="middle">{value:,.0f}</text>')
    for index, (name, points) in enumerate(series):
        color = colors[index % len(colors)]
        path_points = " ".join(f"{px(x):.1f},{py(y):.1f}" for x, y in points if y > 0 or not log_y)
        parts.append(f'<polyline fill="none" stroke="{color}" stroke-width="2" points="{path_points}"/>')
        parts.append(f'<text x="{width - right + 10}" y="{top + 18 * index + 10}" fill="{color}">{name}</text>')
    parts.append("</svg>")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(parts), encoding="utf-8")


def fmt(value: float) -> str:
    if value == float("inf"):
        return "∞"
    return f"{value:,.0f}" if abs(value) >= 100 else f"{value:,.1f}"


def table(headers: list[str], rows: list[list]) -> str:
    return "| " + " | ".join(headers) + " |\n|" + "---|" * len(headers) + "\n" + "\n".join("| " + " | ".join(str(cell) for cell in row) + " |" for row in rows) + "\n"
