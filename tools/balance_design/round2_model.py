#!/usr/bin/env python3
"""Second-round candidate design: boss ratings and attributes for every boss, system budgets, a timeline derived from the systems, real skill rotation, continuous fights.

Read-only on the game. Writes nothing by itself; round2_documents.py writes the documents.
"""
from __future__ import annotations

import math
import random
import statistics
import sys
from pathlib import Path

TOOLS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOLS))
import fake_flash_server as game  # noqa: E402

CATALOG = game.GAME_DATA_CATALOG

# ---- boss ratings: the brief's scale, anchors and named characters ---------------------------------------------------
RATING_INDEX = {  # label -> combat power index (a point inside the brief's range)
    "下忍": 1, "中忍": 3, "上忍": 10, "上忍高阶": 20, "准影": 40, "影级": 100, "影级高阶": 175, "影级巅峰": 350, "准超影": 700, "超影": 1000,
    "超影高阶": 1500, "准六道": 2000, "六道": 3000, "六道高阶": 10000, "六道巅峰": 30000,
}
ANCHORS = [  # rating index -> (attack, defence, hp): the brief's reference points (a new simulation anchor, not a final value)
    (50, (50_000, 100_000, 20_000_000)), (100, (100_000, 300_000, 60_000_000)), (350, (250_000, 800_000, 150_000_000)),
    (1000, (500_000, 1_500_000, 350_000_000)), (2000, (800_000, 2_500_000, 600_000_000)), (3000, (1_200_000, 4_000_000, 1_000_000_000)),
    (10000, (2_500_000, 8_000_000, 2_000_000_000)), (30000, (5_000_000, 15_000_000, 4_000_000_000)),
]
SPECIFIED = (  # (name fragment, rating label): ratings the brief names. First match wins; the row says 指定
    ("水木", "中忍"), ("再不斩", "上忍高阶"), ("【BOSS】白", "上忍"), ("君麻吕", "准影"), ("蝎", "影级"), ("迪达拉", "影级"), ("照美冥", "影级"),
    ("水影", "影级"), ("纲手", "影级"), ("我爱罗", "影级高阶"), ("雷影", "影级高阶"), ("大野木", "影级高阶"), ("大蛇丸", "影级高阶"),
    ("三代火影", "影级高阶"), ("宇智波鼬", "影级巅峰"), ("真·佩恩六道", "影级巅峰"), ("二代火影", "影级巅峰"), ("四代火影", "影级巅峰"),
    ("波风水门", "影级巅峰"), ("长门", "准超影"), ("初代火影", "超影"), ("宇智波斑", "超影"), ("仙人柱间", "超影高阶"), ("秽土斑", "超影高阶"),
    ("六道带土", "六道"), ("十尾人柱力", "六道"), ("六道鸣人", "六道高阶"), ("六道佐助", "六道高阶"), ("终极六道斑", "六道高阶"), ("辉夜", "六道巅峰"),
)
INFERRED = (  # my design scores for the bosses the brief does not name; the row says 推定 and needs your review
    ("土影", "影级"), ("干柿鬼鲛", "影级"), ("鬼鲛", "影级"), ("小南", "影级"), ("药师兜", "影级"), ("大和", "影级"), ("千代婆婆", "影级"),
    ("自来也", "影级高阶"), ("佩恩·", "影级高阶"), ("旗木卡卡西", "影级高阶"), ("奇拉比", "影级高阶"), ("赤砂之蝎", "影级"), ("秋道丁次", "上忍高阶"),
    ("油女志乃", "上忍高阶"), ("李洛克", "上忍高阶"), ("迈特凯", "影级"), ("日向宁次", "上忍高阶"), ("奈良鹿丸", "上忍高阶"), ("野原琳", "上忍高阶"),
    ("宇智波止水", "影级巅峰"), ("佐助", "影级巅峰"), ("狐忍鸣人", "影级巅峰"), ("终极鸣人", "准超影"), ("重粒子鸣人", "准超影"), ("八尾", "影级巅峰"),
    ("守鹤", "影级高阶"), ("二尾", "影级高阶"), ("三尾", "影级高阶"), ("四尾", "影级高阶"), ("五尾", "影级高阶"), ("六尾", "影级高阶"), ("七尾", "影级高阶"),
    ("黑绝", "准超影"), ("神树根须巨像", "准超影"), ("十尾幼体", "准超影"), ("外道魔像", "六道高阶"), ("橙面具带土", "准超影"), ("白面具带土", "超影"),
    ("仙人兜", "超影"), ("守财鼠", "上忍高阶"), ("多由也", "准影"), ("鬼童丸", "准影"), ("次郎坊", "准影"), ("左近右近", "准影"), ("通灵实验体", "准影"),
    ("化灵木巢", "准影"), ("吞灵土蛊", "准影"), ("佩恩六道", "影级高阶"), ("天道", "影级高阶"), ("外道", "影级"),
)
LEVEL_FALLBACK = ((25, "下忍"), (45, "中忍"), (70, "上忍"), (101, "上忍高阶"), (140, "准影"), (150, "影级"), (170, "影级"), (185, "影级高阶"), (190, "影级巅峰"), (195, "准超影"), (201, "准超影"))
# role tilts (design): what the character does best, from its known mechanics; multiplies the rating's attributes
TILTS = {
    "纲手": dict(hp=1.4, defence=0.9), "我爱罗": dict(defence=1.5), "雷影": dict(attack=1.25, defence=0.8), "大野木": dict(attack=1.4, hp=0.8),
    "大蛇丸": dict(hp=1.2), "宇智波鼬": dict(attack=1.2, defence=0.8), "波风水门": dict(attack=1.1, defence=0.8), "照美冥": dict(defence=1.1),
}


def interpolate(index: float) -> tuple[float, float, float]:
    """Log-log interpolation of the anchors; below the first anchor it scales down, above the last it scales up with the slope of the last two."""
    points = ANCHORS
    if index <= points[0][0]:
        low, high = points[0], points[1]
    elif index >= points[-1][0]:
        low, high = points[-2], points[-1]
    else:
        low, high = next((a, b) for a, b in zip(points, points[1:]) if a[0] <= index <= b[0])
    share = (math.log(index) - math.log(low[0])) / (math.log(high[0]) - math.log(low[0]))
    return tuple(math.exp(math.log(a) + share * (math.log(b) - math.log(a))) for a, b in zip(low[1], high[1]))


def rating_for(name: str, level: int) -> tuple[str, str]:
    """(label, source): 指定 when the brief names the character, 推定 for my design score, 按等级 when nothing else applies."""
    for fragment, label in SPECIFIED:
        if fragment in name:
            return label, "指定"
    for fragment, label in INFERRED:
        if fragment in name:
            return label, "推定"
    for limit, label in LEVEL_FALLBACK:
        if level < limit:
            return label, "按等级"
    return "准超影", "按等级"


def candidate_boss(name: str, level: int, original: bool, current: tuple[float, float, float]) -> dict:
    label, source = rating_for(name, level)
    index = RATING_INDEX[label]
    if original:      # level <= 100: label only, the numbers stay
        return dict(label=label, index=index, source=source, attack=current[0], defence=current[1], hp=current[2], changed=False, note="原版，不改数值")
    a, d, h = interpolate(index)
    for fragment, tilt in TILTS.items():
        if fragment in name:
            a, d, h = a * tilt.get("attack", 1), d * tilt.get("defence", 1), h * tilt.get("hp", 1)
    note = ""
    if index < 40:
        return dict(label=label, index=index, source=source, attack=current[0], defence=current[1], hp=current[2], changed=False,
                    note="评级低于准影，与它的等级冲突：需要你确认（建议另开独立 ID 的低配版或把等级降下来），数值暂不动")
    return dict(label=label, index=index, source=source, attack=a, defence=d, hp=h, changed=True, note=note)


def all_bosses() -> list[dict]:
    seen: dict[int, dict] = {}
    for map_id in CATALOG.map_ids:
        game_map = CATALOG.get_map(map_id)
        for monster in game_map.monsters:
            definition = CATALOG.get_monster_definition(monster.template_id)
            if definition is None or not definition.boss or definition.name.startswith("【测试】"):
                continue
            row = seen.setdefault(monster.template_id, dict(id=monster.template_id, name=definition.name, level=definition.level, attack=definition.attack,
                                                           defence=definition.defence, hp=definition.max_hp, crit=definition.critical, evasion=definition.evasion,
                                                           speed=definition.speed, exp=definition.experience, maps=[]))
            if game_map.name not in row["maps"]:
                row["maps"].append(game_map.name)
    rows = sorted(seen.values(), key=lambda r: (r["level"], r["id"]))
    for row in rows:
        original = row["level"] <= 100
        row.update(candidate_boss(row["name"], row["level"], original, (row["attack"], row["defence"], row["hp"])))
        row["maps"] = "、".join(row["maps"][:2])
    return rows


# ---- the player's budgets (the brief's table, in units of 10,000) -----------------------------------------------------
BUDGET = [  # system: (attack, defence, hp)  x 10,000
    ("装备基础", 120, 65, 230), ("装备强化额外收益", 120, 65, 230), ("装备附加", 80, 40, 120), ("写轮眼", 100, 30, 70), ("轮回眼", 120, 55, 180),
    ("尾兽", 100, 55, 300), ("仙术", 40, 25, 100), ("白眼", 20, 10, 30), ("八门", 30, 5, 30), ("柔拳", 15, 15, 30), ("结印", 15, 5, 20),
    ("通灵兽", 20, 10, 70), ("变身卡", 10, 5, 30), ("人物基础及其他", 10, 15, 60),
]
# when a system is worked on: (start hour, end hour, back-loading exponent). A design plan, to be proven by the resource economy
SCHEDULE = {
    "装备基础": (0, 55, 1.7), "装备强化额外收益": (5, 60, 1.9), "装备附加": (10, 60, 1.8), "写轮眼": (0, 50, 1.5), "轮回眼": (12, 60, 1.6), "尾兽": (8, 58, 1.6),
    "仙术": (15, 45, 1.3), "白眼": (10, 40, 1.2), "八门": (4, 30, 1.1), "柔拳": (2, 25, 1.0), "结印": (2, 25, 1.0), "通灵兽": (6, 50, 1.3),
    "变身卡": (20, 60, 1.2), "人物基础及其他": (0, 60, 1.0),
}


def system_progress(name: str, hours: float) -> float:
    start, end, exponent = SCHEDULE[name]
    return min(1.0, max(0.0, (hours - start) / (end - start))) ** exponent


def player_at(hours: float) -> dict[str, float]:
    """Attack, defence, life of a player who followed the schedule: the sum of what each system has given by then."""
    totals = {"attack": 0.0, "defence": 0.0, "hp": 0.0}
    for name, attack, defence, hp in BUDGET:
        progress = system_progress(name, hours)
        totals["attack"] += attack * 10_000 * progress
        totals["defence"] += defence * 10_000 * progress
        totals["hp"] += hp * 10_000 * progress
    return totals


# ---- the real skill rotation ------------------------------------------------------------------------------------------
def rotation(skill_level: int = 10, critical_rate: float = 0.30) -> dict:
    """Sustained multiplier of attack per second from the real attack skills of GameData: the two best learnable at level 1 (153% and 120% of attack, each on its
    own 1.12 s cooldown at skill level 10). The plain attack is left out (its rate is the client's), so this is a floor."""
    rows = []
    for skill_id in CATALOG.skill_names:
        definition = CATALOG.get_skill_definition(skill_id)
        if definition is None or definition.effect_type != "attack" or definition.required_level > 1:
            continue
        cooldown = definition.cooldown_ms(skill_level) / 1000
        if 0.4 < cooldown <= 3 and definition.damage_percent(skill_level) > 100:           # the spammable ones; the 30 s-and-longer ultimates are not a rotation
            rows.append((definition.damage_percent(skill_level) / 100, cooldown, definition.mp_costs.get(skill_level, 0), skill_id))
    rows.sort(reverse=True)
    best = rows[0]
    second = next(row for row in rows if row[0] != best[0])
    chosen = [best, second]
    raw = sum(percent / cooldown for percent, cooldown, _, _ in chosen)
    return {"attack_per_second": raw * (1 + critical_rate), "raw": raw, "mp_per_second": sum(mp / cooldown for _, cooldown, mp, _ in chosen), "skills": [row[3] for row in chosen],
            "percents": [row[0] for row in chosen], "cooldown": chosen[0][1]}


def hit(attack: float, defence: float) -> float:
    return attack * attack / (attack + defence)


def continuous_fight(player_attack: float, player_defence: float, player_hp: float, bosses: list[dict], interval: float, rng: random.Random, rotation_dps: float,
                     boss_crit: float = 0.20, player_crit: float = 0.30) -> list[dict]:
    """Fight the bosses one after another with the same life: the player keeps what is left. Returns one result per boss fought."""
    results, life = [], player_hp
    tick = 0.25
    for boss in bosses:
        boss_hp, elapsed, next_blow = boss["hp"], 0.0, interval
        per_hit = hit(player_attack, boss["defence"]) * rotation_dps * tick      # one attack-sized hit times the rotation's attacks per second, per tick
        blow = hit(boss["attack"], player_defence)
        while boss_hp > 0 and life > 0 and elapsed < 1_800:
            elapsed += tick
            boss_hp -= per_hit
            while next_blow <= elapsed:
                life -= blow * (2.0 if rng.random() < boss_crit else 1.0)
                next_blow += interval
        results.append({"won": boss_hp <= 0 and life > 0, "seconds": elapsed, "life_left": max(0.0, life) / player_hp})
        if boss_hp > 0:
            break
    return results
