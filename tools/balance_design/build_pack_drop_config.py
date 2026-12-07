#!/usr/bin/env python3
"""Calibrates the pack-drop chances and writes them, with the tail-beast soul drops, into www/editor_workspace/project.json (monster_drops rules).

    python build_pack_drop_config.py            # print the calibration, write nothing
    python build_pack_drop_config.py --apply    # write project.json (and bump its revision) and the CSVs of docs/掉落经济调整/正式配置

Calibration: the brief's chances are the ceiling. For each level band one factor (at most 1) scales both of its chances so that the packs an hour of farming gives
(REFERENCE_KILLS_PER_HOUR kills) are worth no more than the band's budget, in units of one 纲手礼包. The budget grows with the level.
"""
from __future__ import annotations

import argparse
import csv
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import drop_economy_design as design  # noqa: E402

game, C = design.game, design.C
PROJECT = Path(__file__).resolve().parents[2] / "www" / "editor_workspace" / "project.json"
OUT = Path(__file__).resolve().parents[2] / "docs" / "掉落经济调整" / "正式配置"
GANG_SHOU = 11010014
REFERENCE_KILLS_PER_HOUR = 5000                       # the brief's own example of a farming hour (group attacks, auto-fight)

# The brief's chances (per kill): (min level, max level, B, A)
BRIEF = ((1, 39, 0.001, 0.0), (40, 59, 0.003, 0.0002), (60, 79, 0.005, 0.0005), (80, 99, 0.008, 0.001), (100, 119, 0.010, 0.0015), (120, 139, 0.015, 0.002),
         (140, 159, 0.020, 0.003), (160, 179, 0.025, 0.004), (180, 189, 0.030, 0.005), (190, 200, 0.040, 0.008))
# What an hour of farming may give, in 纲手礼包 equivalents, by band
BUDGET = (0.3, 0.6, 0.9, 1.2, 1.5, 2.0, 2.4, 2.8, 3.2, 3.6)

# Whitelist, audited by reading what each pack really opens into (see the review doc). 千颗强化灵珠包, 射手座终极宝藏 (1300+ beads, potential, essence), 屈原的祝福 (potential
# talismans) and 迎新服豪华礼包 (junk items) stay out of every pool.
GEM_PACKS = (11000022, 11000023, 11000024, 11000025, 11000026, 11000027)
POOLS = {
    "b_early": (*GEM_PACKS, 11000028, 11000029, 11000030, 11010120, 11010122, 11020004),
    "b_mid": (11010077, 11010079, 11010057, 11010056, 11010094, 11020004, 11000029, 11000030, 11000360, 11000361),
    "b_late": (11010077, 11010079, 11010057, 11010056, 11010094, 11010101, 11000366, 11000367, 11000368, 11000369, 11000370),
    "a_40": (11020003, 11000164, 11000165, 11010046),
    "a_80": (11020003, 11000164, 11000165, 11010046, 11010014, 11010002),
    "a_120": (11010014, 11010002, 11010007, 11010100, 11010102, 11010046, 11020010),
    "a_160": (11010014, 11010002, 11010007, 11010100, 11010102, 11010046, 11020010, 11010091),
    "s_hidden": (11000382,),
    "s_boss": (11000382, 11000427, 11000423, 11000184, 11010091, 11020011),
}
BAND_POOLS = (("b_early", ""), ("b_early", "a_40"), ("b_mid", "a_40"), ("b_mid", "a_80"), ("b_mid", "a_80"), ("b_late", "a_120"), ("b_late", "a_120"), ("b_late", "a_160"),
              ("b_late", "a_160"), ("b_late", "a_160"))
ELITE_MULTIPLIER, ELITE_S_MIN_LEVEL, ELITE_S_PER_MILLION = 4, 120, 150

# Boss classes: the brief's chances per ten thousand (A, S, SS), and the Boss kills an hour of farming gives (an estimate from respawn times)
BOSS_BRIEF = {"original": (500, 50, 0), "late": (1500, 300, 10), "high": (2500, 800, 50), "world": (5000, 2000, 200)}
BOSS_KILLS_PER_HOUR = {"original": 20, "late": 12, "high": 8, "world": 4}
BOSS_BUDGET_SHARE = 0.4                               # of the band budget, for Bosses of that class's level
BOSS_CLASS_LEVEL = {"original": 60, "late": 120, "high": 170, "world": 170}
BOSS_A_POOL = {"original": "a_40", "late": "a_80", "high": "a_160", "world": "a_160"}

# Tail-beast souls: 6000 of one tail turn a pet into that tail. Each tail Boss drops 30-50 of its own soul on every kill (about 8 kills an hour among its maps).
TAIL_SOUL_BOSSES = {
    2_100_140: 16_000_150, 2_100_141: 16_000_151, 2_100_142: 16_000_212, 2_100_143: 16_000_213, 2_100_144: 16_000_214,
    2_100_147: 16_000_211, 2_100_138: 16_000_152, 6_000_000: 16_000_210, 5_200_047: 16_000_210,
}
NINE_TAILS_BOSS, NINE_TAILS_SOUL, NINE_TAILS_SOUL_RANGE = 2_100_145, 16_000_178, (80, 120)
TAIL_SOUL_RANGE = (30, 50)


# Hidden maps: the brief's per-kill chances divided by ten (it asked for that before any further calibration), by the map's quality tier.
HIDDEN_TIERS = {
    "普通": {"bPerMillion": 3000, "aPerMillion": 500, "sPerMillion": 0, "bPool": "b_mid", "aPool": "a_40", "sPool": ""},
    "优秀": {"bPerMillion": 5000, "aPerMillion": 1000, "sPerMillion": 100, "bPool": "b_late", "aPool": "a_80", "sPool": "s_hidden"},
    "稀有": {"bPerMillion": 8000, "aPerMillion": 3000, "sPerMillion": 300, "bPool": "b_late", "aPool": "a_120", "sPool": "s_boss"},
    "极品": {"bPerMillion": 10000, "aPerMillion": 5000, "sPerMillion": 1000, "bPool": "b_late", "aPool": "a_160", "sPool": "s_boss"},
    "珍藏": {"bPerMillion": 15000, "aPerMillion": 8000, "sPerMillion": 2000, "bPool": "b_late", "aPool": "a_160", "sPool": "s_boss"},
}
BOSS_PET_EQUIPMENT = {"orangePercent": 15, "orangeStars": 5, "purpleStars": [5, 6, 7]}   # every Boss of the open world: one piece of pet equipment of its level with each kill
HIDDEN_BOSS_EQUIPMENT = {"orangePercent": 30, "orangeStars": 5, "purpleStars": [7, 8, 9, 10]}   # every hidden-map Boss: one piece of its own level, orange +5 (30%) or purple +9/+10 (70%)
HIDDEN_MAP_TIERS = {**{10_000 + n: "普通" for n in (1, 2, 3)}, **{10_000 + n: "优秀" for n in (4, 5, 6)}, **{10_000 + n: "稀有" for n in (7, 8, 9)},
                    30_001: "稀有", game.MICE_BOSS_COPY_ID: "优秀",
                    30_002: "优秀", 30_003: "优秀", 30_004: "稀有", 30_005: "稀有", 30_006: "稀有", 30_007: "极品", 30_008: "珍藏"}      # the seven movie dungeons      # 洞窟寻宝 x9, 雪姬忍法帖, 大蛇丸秘密基地


def pack_value(pack_id: int, anchor: float) -> float:
    contents, _ = design.expand(pack_id)
    return sum(design.value_by_system(contents).values()) / anchor


def pool_average(pool_name: str, anchor: float) -> float:
    pool = POOLS[pool_name]
    return sum(pack_value(pack_id, anchor) for pack_id in pool) / len(pool)


def calibrate_bands(anchor: float) -> list[dict]:
    bands = []
    for index, ((low, high, brief_b, brief_a), budget, (b_pool, a_pool)) in enumerate(zip(BRIEF, BUDGET, BAND_POOLS)):
        b_value, a_value = pool_average(b_pool, anchor), (pool_average(a_pool, anchor) if a_pool else 0.0)
        per_hour = REFERENCE_KILLS_PER_HOUR * (brief_b * b_value + brief_a * a_value)
        factor = min(1.0, budget / per_hour) if per_hour else 1.0
        bands.append({"minLevel": low, "maxLevel": high, "bPerMillion": round(brief_b * factor * 1e6), "aPerMillion": round(brief_a * factor * 1e6),
                      "bPool": b_pool, "aPool": a_pool, "_briefB": brief_b, "_briefA": brief_a, "_factor": factor, "_budget": budget, "_valuePerHour": per_hour * factor})
    return bands


def calibrate_boss(anchor: float) -> dict[str, dict]:
    table = {}
    s_value = sum(pack_value(p, anchor) for p in POOLS["s_boss"]) / len(POOLS["s_boss"])
    for boss_class, (brief_a, brief_s, brief_ss) in BOSS_BRIEF.items():
        a_pool = BOSS_A_POOL[boss_class]
        a_value = pool_average(a_pool, anchor)
        brief_s += brief_ss                                           # the SS whitelist is empty: its chance goes to the S pool
        band = next(i for i, (low, high, _, _) in enumerate(BRIEF) if low <= BOSS_CLASS_LEVEL[boss_class] <= high)
        per_hour = BOSS_KILLS_PER_HOUR[boss_class] * (brief_a / 1e4 * a_value + brief_s / 1e4 * s_value)
        factor = min(1.0, BOSS_BUDGET_SHARE * BUDGET[band] / per_hour) if per_hour else 1.0
        table[boss_class] = {"aPer10000": round(brief_a * factor), "sPer10000": round(brief_s * factor), "ssPer10000": 0,
                             "aPool": a_pool, "sPool": "s_boss", "ssPool": "ss_audited", "_factor": factor, "_brief": (brief_a, brief_s)}
    return table


def boss_class_of(template_id: int, definition, world_ids: frozenset[int]) -> str:
    if template_id in world_ids:
        return "world"
    return "original" if definition.level <= 100 else "late" if definition.level < 150 else "high"


def tail_special_drops() -> dict[str, list[dict]]:
    rows = {}
    for boss_id, soul in TAIL_SOUL_BOSSES.items():
        rows[str(boss_id)] = [{"itemId": soul, "minCount": TAIL_SOUL_RANGE[0], "maxCount": TAIL_SOUL_RANGE[1], "prob10000": 10_000, "bind": False, "source": "designed-tail-soul-v1"}]
    rows[str(NINE_TAILS_BOSS)] = [{"itemId": NINE_TAILS_SOUL, "minCount": NINE_TAILS_SOUL_RANGE[0], "maxCount": NINE_TAILS_SOUL_RANGE[1], "prob10000": 10_000, "bind": False,
                                   "source": "designed-tail-soul-v1"}]
    return rows


def build_pack_drops(bands: list[dict], boss: dict[str, dict]) -> dict:
    world_ids = frozenset({5_400_099} | {int(e.get("mobId") or 0) for e in C.wang_boss_entries()})
    by_template = {}
    for map_id in C.map_ids:
        for spawn in C.get_map(map_id).monsters:
            definition = C.get_monster_definition(spawn.template_id)
            if definition and definition.boss and not definition.name.startswith(("【精英】", "【测试】")):
                by_template[spawn.template_id] = boss_class_of(spawn.template_id, definition, world_ids)
    return {
        "pools": {name: list(ids) for name, ids in POOLS.items()} | {"ss_audited": []},
        "normal": [{k: v for k, v in band.items() if not k.startswith("_") and v != ""} for band in bands],
        "elite": {"multiplier": ELITE_MULTIPLIER, "sMinLevel": ELITE_S_MIN_LEVEL, "sPerMillion": ELITE_S_PER_MILLION, "sPool": "s_boss"},
        "boss": {name: {**{k: v for k, v in row.items() if not k.startswith("_")}, "petEquipment": BOSS_PET_EQUIPMENT} for name, row in boss.items()},
        "bossClassByTemplate": {str(t): c for t, c in sorted(by_template.items())},
        "hidden": {str(copy_id): {"tier": tier, **HIDDEN_TIERS[tier], **({"bossEquipment": HIDDEN_BOSS_EQUIPMENT} if copy_id != game.MICE_BOSS_COPY_ID else {})}
                   for copy_id, tier in HIDDEN_MAP_TIERS.items()},      # the 大蛇丸秘密基地 Boss already pays exactly one purple piece of its level
    }


def write_csvs(bands: list[dict], boss: dict[str, dict], pack_drops: dict) -> None:
    OUT.mkdir(parents=True, exist_ok=True)

    def names(pool: str) -> str:
        return "；".join(C.get_item_definition(i).name for i in POOLS[pool]) if pool else ""
    with (OUT / "小怪礼包掉落（正式）.csv").open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["等级", "你给的B", "你给的A", "校准系数", "正式B", "正式A", "精英B（×4）", "精英A（×4）", "B池", "A池", f"按每小时{REFERENCE_KILLS_PER_HOUR}击杀的礼包价值/小时（纲手=1）", "本档预算"])
        for band in bands:
            writer.writerow([f"{band['minLevel']}～{band['maxLevel']}", f"{band['_briefB']:.3%}", f"{band['_briefA']:.3%}", f"{band['_factor']:.2f}", f"{band['bPerMillion'] / 1e4:.3f}%",
                             f"{band['aPerMillion'] / 1e4:.4f}%", f"{band['bPerMillion'] * ELITE_MULTIPLIER / 1e4:.3f}%", f"{band['aPerMillion'] * ELITE_MULTIPLIER / 1e4:.4f}%",
                             names(band["bPool"]), names(band["aPool"]), f"{band['_valuePerHour']:.2f}", band["_budget"]])
    with (OUT / "Boss礼包掉落（正式）.csv").open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["Boss类别", "你给的A/S/SS（万分比）", "校准系数", "正式A", "正式S（含SS并入）", "正式SS", "A池", "S池", "该类别Boss数量"])
        counts = {c: list(pack_drops["bossClassByTemplate"].values()).count(c) for c in boss}
        for name, row in boss.items():
            writer.writerow([name, "/".join(map(str, BOSS_BRIEF[name])), f"{row['_factor']:.2f}", f"{row['aPer10000'] / 100:.2f}%", f"{row['sPer10000'] / 100:.2f}%", "0%（白名单为空）",
                             names(row["aPool"]), names("s_boss"), counts[name]])
    with (OUT / "实际开放的礼包白名单.csv").open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["池", "礼包ID", "名称", "开启方式"])
        for pool, ids in POOLS.items():
            for pack_id in ids:
                definition = C.get_item_definition(pack_id)
                writer.writerow([pool, pack_id, definition.name, definition.use_type])
    with (OUT / "尾兽残魂来源（正式）.csv").open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["Boss模板", "Boss", "掉落残魂", "每次击杀数量", "100%掉落"])
        for boss_id, soul in {**TAIL_SOUL_BOSSES, NINE_TAILS_BOSS: NINE_TAILS_SOUL}.items():
            low, high = NINE_TAILS_SOUL_RANGE if boss_id == NINE_TAILS_BOSS else TAIL_SOUL_RANGE
            writer.writerow([boss_id, C.get_monster_definition(boss_id).name, C.get_item_definition(soul).name, f"{low}～{high}", "是"])


def apply_to_project(pack_drops: dict) -> int:
    project = json.loads(PROJECT.read_text(encoding="utf-8"))
    rules = project["overrides"]["balance_rules"]["monster_drops"]
    rules["packDrops"] = pack_drops
    special = rules.setdefault("specialDrops", {})
    for template_id, rows in tail_special_drops().items():
        authored = [row for row in special.get(template_id, []) if row.get("source") != "designed-tail-soul-v1"]
        special[template_id] = authored + rows
    project["revision"] += 1
    project["updatedAt"] = datetime.now(timezone.utc).isoformat()
    with PROJECT.open("w", encoding="utf-8", newline="\n") as handle:
        handle.write(json.dumps(project, ensure_ascii=False, indent=2) + "\n")
    return project["revision"]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    anchor = sum(design.value_by_system(design.expand(GANG_SHOU)[0]).values())
    bands, boss = calibrate_bands(anchor), calibrate_boss(anchor)
    pack_drops = build_pack_drops(bands, boss)
    for band in bands:
        print(f"{band['minLevel']:>3}-{band['maxLevel']:<3} factor {band['_factor']:.2f}  B {band['bPerMillion'] / 1e4:.3f}%  A {band['aPerMillion'] / 1e4:.4f}%  value/h {band['_valuePerHour']:.2f} (budget {band['_budget']})")
    for name, row in boss.items():
        print(f"boss {name:<9} factor {row['_factor']:.2f}  A {row['aPer10000'] / 100:.2f}%  S {row['sPer10000'] / 100:.2f}%")
    print("bosses by class", {c: list(pack_drops['bossClassByTemplate'].values()).count(c) for c in boss})
    if apply:
        write_csvs(bands, boss, pack_drops)
        print("project.json revision", apply_to_project(pack_drops))


if __name__ == "__main__":
    main()
