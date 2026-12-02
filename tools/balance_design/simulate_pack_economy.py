#!/usr/bin/env python3
"""Hours of farming one band of ordinary monsters needs to cover each finite material, with the packs and the 精魄 the live project.json gives.

Reads the packDrops table, opens every pool pack into expected materials (nested packs included) and divides each system's requirement by the hourly yield.
Writes docs/掉落经济调整/正式配置/各等级刷怪材料产出与完成时间.csv. Read-only.
"""
from __future__ import annotations

import csv
import json
import sys
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import drop_economy_design as design  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
CONFIG = json.loads((ROOT / "www/editor_workspace/project.json").read_text(encoding="utf-8"))["overrides"]["balance_rules"]["monster_drops"]
OUT = ROOT / "docs/掉落经济调整/正式配置/各等级刷怪材料产出与完成时间.csv"
KILLS_PER_HOUR = (1800, 5000, 10000)
TALISMAN, LUNHUI_TALISMAN = 16_000_037, 16_000_062
MATERIALS = {"精魄": None, "写轮眼灵符": TALISMAN, "轮回灵符": LUNHUI_TALISMAN, "强化灵珠": 16_000_016, "升阶灵珠": 16_000_019, "精炼锤": 15_028_002}
ESSENCE = 15_009_005                                           # 终极精华露: the one unlimited-growth material the pools carry
POTENTIAL = tuple(design.POTENTIAL_STEP)


def lunhui_talisman_need() -> float:
    """Expected 轮回灵符 to take the 轮回眼 from 六道开启 to 轮回六道: attempts per stage = chance-limited or blessing-limited, whichever is fewer."""
    config, total = design.C.get_cultivation_config("LunHuiYan"), 0.0
    for stage in range(2, 10):
        up = config[f"stage{stage}"]["stageUp"]
        average_blessing = (up["zhufu_min"] + up["zhufu_max"]) / 2
        by_blessing = 1 + (up["zhufu_show"] / average_blessing if average_blessing else 1e9)
        attempts = min(100 / up["prob"], by_blessing)
        total += attempts * up["needItemCnt"]
    return total


def pool_expectation(pool: list[int]) -> dict[int, float]:
    result: dict[int, float] = defaultdict(float)
    for pack_id in pool:
        for item_id, count in design.expand(pack_id)[0].items():
            result[item_id] += count / len(pool)
    return result


def main() -> None:
    needs = dict(design.NEEDS)
    needs[LUNHUI_TALISMAN] = lunhui_talisman_need()
    pools = CONFIG["packDrops"]["pools"]
    spirit_rate = CONFIG["spiritRatePerMillion"] / 1e6
    rows = []
    for band in CONFIG["packDrops"]["normal"]:
        b, a = pool_expectation(pools[band["bPool"]]), (pool_expectation(pools[band["aPool"]]) if band.get("aPool") else {})
        per_kill: dict[int, float] = defaultdict(float)
        for item_id, count in b.items():
            per_kill[item_id] += band["bPerMillion"] / 1e6 * count
        for item_id, count in a.items():
            per_kill[item_id] += band["aPerMillion"] / 1e6 * count
        for kills in KILLS_PER_HOUR:
            hours, per_hour = {}, {}
            for name, item_id in MATERIALS.items():
                rate = kills * (spirit_rate * design.SPIRIT_PER_KILL if item_id is None else per_kill.get(item_id, 0.0))
                need = needs["spirits"] if item_id is None else needs[item_id]
                per_hour[name] = rate
                hours[name] = need / rate if rate else float("inf")
            rows.append([f"{band['minLevel']}～{band['maxLevel']}", kills, f"{band['bPerMillion'] / 1e4:.3f}%", f"{band['aPerMillion'] / 1e4:.4f}%",
                         *(f"{per_hour[name]:.1f}" for name in MATERIALS), *(f"{hours[name]:.0f}" if hours[name] != float("inf") else "无来源" for name in MATERIALS),
                         f"{kills * per_kill.get(ESSENCE, 0):.3f}", f"{kills * sum(per_kill.get(i, 0) * design.POTENTIAL_STEP[i] for i in POTENTIAL):.2f}"])
    OUT.parent.mkdir(parents=True, exist_ok=True)
    with OUT.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["等级", "每小时击杀", "B概率", "A概率", *(f"{n}/小时" for n in MATERIALS), *(f"{n} 凑满所需小时" for n in MATERIALS), "终极精华露/小时（仙术，无限）", "潜力点/小时（通灵，无限）"])
        writer.writerows(rows)
    print("needs", {k: round(v, 1) for k, v in needs.items()})
    for row in rows:
        if row[1] == 5000:
            print(row[0], "hours:", dict(zip(MATERIALS, row[10:16])), "essence/h", row[16], "potential/h", row[17])


if __name__ == "__main__":
    main()
