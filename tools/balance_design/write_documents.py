#!/usr/bin/env python3
"""Writes the three candidate-design documents from build_candidate_design.py. Read-only on the game."""
from __future__ import annotations

import csv
import math
import statistics
import sys
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_candidate_design as d
from build_candidate_design import CATALOG, DOCS, FIGURES, fmt, table, game

ASSUME = d.ASSUMPTIONS


def assumptions_block() -> str:
    return table(["假设", "取值", "来源 / 需要验证"], [
        ["每秒命中次数", ASSUME["hits_per_second"], "无法从服务端读出，需要在游戏里实测（平 A 与技能混合）"],
        ["技能平均伤害倍率", ASSUME["skill_percent"], "按 100% 计，技能书倍率没有逐个统计"],
        ["毕业玩家暴击率", ASSUME["crit_rate"], f"游戏上限 50%（`COMBAT_RATE_CAP` = 500‰），期望倍率 ×{d.EXPECTED_CRIT:.2f}"],
        ["暴击倍率", d.CRITX, "`CRITICAL_DAMAGE_MULTIPLIER`"],
        ["Boss 出手间隔", f"{ASSUME['boss_attack_interval']:.1f} 秒（四战影 0.6 秒）", "四战影来自 `BOSS_BEHAVIORS.attack_seconds`，其余 Boss 没有逐个读取"],
        ["Boss 暴击率", ASSUME["boss_crit_rate"], "占位：怪物暴击值（1140～5000）与玩家的千分率不是同一尺度，实际怎么用要读怪物暴击的结算代码"],
        ["玩家防御 / 攻击", ASSUME["player_def_per_attack"], "400 万 / 800 万"],
        ["玩家生命 / 攻击", ASSUME["player_hp_per_attack"], "1500 万 / 800 万"],
    ])


# ======================================================================================================================
def document_budget_and_growth() -> str:
    out = ["# 数值方案 1：属性预算与成长曲线（候选，未生效）\n",
           "**本文只是候选方案，没有修改任何正式配置、存档或代码。** 生成脚本：`tools/balance_design/`。\n",
           "## 0. 本方案用到的假设（必须在游戏里验证）\n", assumptions_block()]

    out.append("\n## 1. 毕业玩家属性与攻击预算\n")
    out.append(table(["属性", "200 级有限养成毕业目标（常驻、不含临时 Buff 和大量无限培养）"],
                     [["攻击", "8,000,000"], ["防御", "4,000,000"], ["生命", "15,000,000"], ["查克拉", "3,000,000（暂定）"],
                      ["暴击 / 闪避", "按千分率，游戏上限 500‰（50%）；毕业目标 暴击 300‰、闪避 300‰（见第 7 节冲突）"]]))
    total = sum(v for _, v in d.ATTACK_BUDGET)
    rows = []
    for name, attack in d.ATTACK_BUDGET:
        rows.append([name, fmt(attack), f"{attack / total:.1%}", fmt(attack * 0.5), fmt(attack * 1.875), fmt(attack * 0.375)])
    rows.append(["**合计**", fmt(total), "100%", fmt(total * 0.5), fmt(total * 1.875), fmt(total * 0.375)])
    out.append("\n攻击预算按你的分配；防御、生命、查克拉预算**暂按攻击预算同比例拆分**（防御 = 攻击 × 0.5，生命 = 攻击 × 1.875，查克拉 = 攻击 × 0.375）。装备类系统实际的防御/生命占比与攻击不同，这是下一轮用真实装备数据校准的第一项。\n\n")
    out.append(table(["系统", "攻击预算", "占比", "防御预算", "生命预算", "查克拉预算"], rows))
    four = sum(v for n, v in d.ATTACK_BUDGET if n in ("装备基础属性", "装备强化额外收益", "装备附加属性", "写轮眼", "轮回眼", "尾兽"))
    out.append(f"\n装备（三项）+ 写轮眼 + 轮回眼 + 尾兽合计 {fmt(four)}，占 {four / total:.0%}（目标 80%，其余 20% 是辅助养成）。\n"
               "**互斥项**：变身卡每次只能穿一张，按“攻击最高的一张”计入（现有最高是宇智波鼬珍藏版 999,999，超出预算 10 万的 10 倍，见第 7 节）；仙术的 +300% 百分比不在上述预算内，必须取消或并入（见第 7 节）。\n")

    out.append("\n## 2. 成长时间：小时 → 攻击\n")
    out.append("有限养成阶段（0～60 小时）：`攻击 = 800万 × (t/60)^%.2f`，前期慢、后期快；60 小时毕业；毕业后用次线性公式：`攻击 = 800万 + C × [(1 + (t-60)/N)^p − 1]`，通过 (100h, 1000万)、(500h, 2000万)、(1000h, 3000万) 拟合得 **p = %.2f，N = %.1f，C = %s**。\n" % (d.FINITE_EXPONENT, d.P_UNLIMITED, d.N_UNLIMITED, fmt(d.C_UNLIMITED)))
    hours = [1, 5, 10, 20, 25, 30, 45, 60, 100, 250, 500, 1000, 2000, 5000, 10000, 20000]
    out.append(table(["累计有效小时", "攻击", "该小时的边际收益（攻击/小时）", "相对 60 小时边际"],
                     [[h, fmt(d.attack_at_hours(h)), fmt(d.marginal_per_hour(h)), f"{d.marginal_per_hour(h) / d.marginal_per_hour(60):.1%}"] for h in hours]))
    targets = [(2_000_000, "20～30 小时"), (8_000_000, "60 小时左右"), (10_000_000, "100 小时左右"), (20_000_000, "500 小时左右"),
               (30_000_000, "1000 小时左右"), (100_000_000, "更长期（上亿）"), (1_000_000_000, "十亿（仅检验不指数膨胀）")]
    out.append("\n**目标检查：**\n\n" + table(["目标攻击", "设计目标", "本曲线需要的小时"], [[fmt(a), n, fmt(d.hours_to_reach(a))] for a, n in targets]))
    out.append("\n毕业后每增加 1 倍攻击需要的时间越来越长（1000 万到 2000 万 ≈ %s 小时；2000 万到 4000 万 ≈ %s 小时；4000 万到 8000 万 ≈ %s 小时），没有任何属性上限，也没有按当前总属性复利。\n" % (
        fmt(d.hours_to_reach(20e6) - d.hours_to_reach(10e6)), fmt(d.hours_to_reach(40e6) - d.hours_to_reach(20e6)), fmt(d.hours_to_reach(80e6) - d.hours_to_reach(40e6))))
    grid = [10 ** (e / 20) for e in range(0, 90)]
    d.svg_lines(FIGURES / "growth_attack.svg", "攻击随有效游戏小时增长（对数横轴）", [("攻击", [(t, d.attack_at_hours(t)) for t in grid if t >= 1])], "小时（对数）", "攻击（对数）", True, True)
    d.svg_lines(FIGURES / "growth_marginal.svg", "每小时边际收益（对数）", [("边际攻击/小时", [(t, d.marginal_per_hour(t)) for t in grid if t >= 1])], "小时（对数）", "攻击/小时（对数）", True, True)
    out.append("\n![攻击成长](figures/growth_attack.svg)\n\n![边际收益](figures/growth_marginal.svg)\n")
    out.append("\n注意：60 小时处边际收益从 %s/小时 降到毕业后的 %s/小时，是有意的“毕业感”。若希望更平滑，可以把有限阶段的指数从 %.2f 调低，这会同时改变 20～30 小时到 200 万的目标。\n" % (
        fmt(d.marginal_per_hour(59)), fmt(d.marginal_per_hour(61)), d.FINITE_EXPONENT))

    out.append("\n## 3. 各核心养成系统：阶数、属性、耗时\n")
    out.append("规则：平滑曲线 `预算 × ((k−1)/(n−1))^2.2`，进入三个“突破阶”（约 1/3、2/3 处和最后一阶）的增量放大 1.5 倍后整体归一化，第 1 阶为 0，最后一阶 = 全部预算；每阶耗时 `∝ k^1.5`，总和为该系统的有效小时数。**不新增阶数**，阶数沿用现有数据。普通升阶的倍数上限检查：第 3 阶起相邻两阶倍数。材料成本数量需要按下一章的资源产出表校准，这里只给出“小时”。\n")
    systems = [("写轮眼", 15, 1_000_000, 8, 15_200_000), ("轮回眼（轮眼）", 9, 1_200_000, 10, 1_200), ("结印", 12, 150_000, 2, 8_000), ("柔拳", 8, 150_000, 2, 9_740)]
    for name, stages, budget, system_hours, current in systems:
        values, step_hours = d.stage_curve(budget, stages), d.stage_hours(system_hours, stages)
        rows = []
        for k in range(1, stages + 1):
            ratio = (values[k - 1] / values[k - 2]) if k >= 3 else float("nan")
            rows.append([f"{k}{' ★突破' if k in d.breakthrough_stages(stages) else ''}", fmt(values[k - 1]), "—" if math.isnan(ratio) else f"×{ratio:.2f}", "—" if k == 1 else f"{step_hours[k - 2]:.2f}", "—" if k == 1 else f"{sum(step_hours[:k - 1]):.2f}"])
        peak = max((values[k] / values[k - 1] for k in range(3, stages)), default=0)
        out.append(f"\n### {name}（{stages} 阶，预算攻击 {fmt(budget)}，计划 {system_hours} 小时；现状满阶攻击 {fmt(current)}）\n\n")
        out.append(table(["阶", "攻击总加成", "相邻倍数", "本阶耗时（小时）", "累计耗时"], rows))
        out.append(f"\n第 4 阶起最大相邻倍数 ×{peak:.2f}（第 2→3 阶从几乎为 0 起步，绝对值只有几千，不算断崖；目标：第 4 阶起不超过约 ×4）。★ 是“突破阶”：进入该阶的增量是平滑增量的 1.5 倍，让阶段感更明显。防御、生命、查克拉按第 1 节同比例拆分。\n")
    out.append("\n### 尾兽（预算攻击 100 万，计划 8 小时）\n\n游戏里的“尾兽”是 9 个尾兽宠物（401～409，一尾到九尾）。现状每只尾兽满潜力 180 级攻击只有约 7,538，远低于预算。候选：把尾兽的**宠物潜力公式整体缩放**，使 9 只全部培养满的有限部分合计 100 万攻击（约每只 11 万），其余同第 5 节的宠物公式。尾兽阶数与进化材料沿用现有数据，成长按同一条 2.2 次幂曲线。\n")
    out.append("\n### 仙术、白眼、八门（预算 40 万 / 20 万 / 30 万）\n\n现状仙术 10 级基准 42 万攻击，**并另有 +300% 攻防暴闪**，实际约 ×4；白眼满级 15,000；八门满 6,707。候选：仙术取消 +300% 百分比，改为固定加成并入 40 万预算；白眼、八门按同一条 2.2 次幂曲线放大到预算，相邻阶倍数不超过 ×4。\n")

    out.append("\n## 4. 装备\n")
    out.append("### 4.1 强化（保留玩家的强化等级，只改倍数）\n\n现状 +25 = 基础 ×69.75（+11 到 +12 单步 ×2，+12 起每级 +465%）；预算要求强化额外收益 = 120 万 ≈ 全身基础属性 120 万，即 +25 约 ×2。候选 `倍数 = 1 + (s/25)^1.6`：\n\n")
    out.append(table(["强化", "现状倍数", "候选倍数", "候选相邻增量"],
                     [[s, "×%.2f" % cur, "×%.2f" % d.enhance_multiplier(s), "—" if s == 0 else "+%.3f" % (d.enhance_multiplier(s) - d.enhance_multiplier(s - 1))]
                      for s, cur in zip(range(0, 26), [1.0, 1.13, 1.25, 1.5, 1.6, 1.88, 2.14, 2.5, 2.88, 3.35, 4.0, 4.65, 9.3, 13.95, 18.6, 23.25, 27.9, 32.55, 37.2, 41.85, 46.5, 51.15, 55.8, 60.45, 65.1, 69.75])]))
    out.append("\n### 4.2 基础属性（各等级段最好的一件的攻击）\n\n100 级以前保持现状；150 级以后用几何曲线从 150 级的 2,768 到 200 级的 200,000（6 个攻击部位 ≈ 120 万），消除 150→160 级的 ×36 断崖：\n\n")
    ratio = (200_000 / 2_768) ** (1 / 50)
    current_best = {100: 514, 110: 155, 120: 615, 130: 1230, 140: 1845, 150: 2768, 160: 99630, 170: None, 180: 184500, 190: None, 200: None}
    out.append(table(["等级段起点", "现状最好一件攻击", "候选", "候选相邻档倍数"],
                     [[lv, fmt(current_best[lv]) if current_best[lv] else "—", fmt(2_768 * ratio ** (lv - 150)) if lv >= 150 else "保持现状",
                       "—" if lv <= 150 else "×%.2f" % ratio ** 10] for lv in range(100, 201, 10)]))
    out.append("\n### 4.3 附加属性\n\n现状 stage10 → stage11 攻击上限 364 → 30,000（×82）。预算 80 万 ≈ 6 件攻击装备 × 约 4 条属性 × 约 33,000：候选 stage11 起每阶 ×2.2，stage10 的 364 到 33,000 需要 6 阶（stage11～16）：\n\n")
    out.append(table(["阶", "攻击上限候选", "相邻倍数"], [[s, fmt(364 * 2.2 ** (s - 10)), "×2.2"] for s in range(10, 17)]))
    out.append("\n实际阶数以 GameData 为准；该表只说明“每阶倍数”的规则。\n")

    out.append("\n## 5. 宠物潜力\n")
    out.append("### 5.1 现状公式与审查\n\n"
               "`PetAddValue` 攻击 = `(2p/300 + 0.003)×等级 + 0.0000388×p² + 0.018p − 0.231`，p > 1400 时 `p = p×0.82 + 213`。防御、生命、暴击、查克拉同形式（见 `_pet_attack_bonus` 等）。审查结论：\n\n"
               "1. **p² 项意味着潜力无上限时攻击按二次方增长**（`0.0000388×(0.82p)² ≈ 2.6e-5 p²`），一旦取消潜力硬上限，这条公式会出现“p 翻倍、攻击翻 4 倍”，必须替换。\n"
               "2. 多只宠物：`_pet_attack_bonus` 对**每只**宠物各算一次再求和；允许同时带多只（`ATTACHED` + `ATTACKING`），收益线性叠加，没有重复统计，但没有边际递减。\n"
               "3. 宠物被动百分比和梦幻度（最多 ×2）作用在宠物自己的数值上；主人百分比（道具/家族/仙术/技能）再作用在总和上，所以“宠物 → 乘梦幻度 → 乘主人百分比”是**连乘**，在仙术 +300% 存在时被放大约 ×4。候选：宠物属性作为固定值并入主人的固定加成，不再被主人的百分比二次放大；梦幻度只作用于有限培养部分。\n\n")
    out.append("### 5.2 候选：有限部分与无限潜力分开\n\n"
               "- **有限培养**（宠物 + 尾兽的资质、等级、被动、梦幻度，潜力到现有上限 6,198）：整体缩放到攻击约 20 万（宠物）与约 100 万（尾兽，见第 3 节），防御、生命同比例。\n"
               "- **无限潜力**（现有上限之后的潜力材料，n = 超出上限的潜力点数）：`A(n) = C × [(1 + n/N)^p − 1]`，不设硬上限。\n\n")
    n_list = [0, 100, 300, 1_000, 3_000, 10_000, 30_000, 100_000, 300_000, 1_000_000]
    rows = []
    for n in n_list:
        row = [fmt(n)]
        for p in (0.5, 0.65, 0.8):
            row.append(fmt(d.pet_unlimited(n, 400_000, 1_000, p)))
        rows.append(row)
    out.append("参数初值：C = 40 万、N = 1,000 点，p = 0.5 / 0.65 / 0.8（建议 0.65）。**N 和 C 需要用潜力材料的实际产出和培养成本校准，这里是占位**：\n\n")
    out.append(table(["无限潜力点 n", "A(n) p=0.5", "A(n) p=0.65", "A(n) p=0.8"], rows))
    out.append("\n边际收益（n=1,000 → 1,100 的每点收益）：p=0.65 时 %.1f 攻击/点；n=100,000 → 100,100 时 %.2f 攻击/点（下降 %.0f 倍）。\n" % (
        (d.pet_unlimited(1_100, 400_000, 1_000, 0.65) - d.pet_unlimited(1_000, 400_000, 1_000, 0.65)) / 100,
        (d.pet_unlimited(100_100, 400_000, 1_000, 0.65) - d.pet_unlimited(100_000, 400_000, 1_000, 0.65)) / 100,
        ((d.pet_unlimited(1_100, 400_000, 1_000, 0.65) - d.pet_unlimited(1_000, 400_000, 1_000, 0.65)) / 100) / max(1e-9, (d.pet_unlimited(100_100, 400_000, 1_000, 0.65) - d.pet_unlimited(100_000, 400_000, 1_000, 0.65)) / 100)))
    grid_n = [10 ** (e / 10) for e in range(0, 61)]
    d.svg_lines(FIGURES / "pet_potential.svg", "宠物无限潜力收益 A(n)（C=40万, N=1000）", [(f"p={p}", [(n, d.pet_unlimited(n, 400_000, 1_000, p)) for n in grid_n]) for p in (0.5, 0.65, 0.8)], "潜力点（对数）", "攻击（对数）", True, True)
    out.append("\n![宠物潜力](figures/pet_potential.svg)\n")
    out.append("\n多只宠物：总无限收益对“全部宠物的潜力点之和”算**一次** A(n)，而不是每只各算一次，避免 N 只宠物把增量乘 N。\n")

    out.append("\n## 6. 大数值、溢出与客户端显示\n")
    out.append(table(["位置", "限制", "当前代码", "对本方案的影响"], [
        ["怪物最大生命", "int32 = 2,147,483,647", "`_configure_monster_variant`、`_spawn_world_boss_mutant` 都 `min(INT32_MAX, …)`", "现有 30 多个 Boss 生命已超 4.29 亿，**五倍变异后被截断到 21.47 亿，实际倍数不到 5**（例：守鹤 12 亿 ×5 → 21.47 亿）。本方案把 Boss 生命控制在 4.29 亿以内，变异后不再截断"],
        ["客户端单次伤害", "int32", "`patch_client_damage_number.py` 已把中间值改成 double，最终仍 `Math.min(客户端生命, 伤害)` 转 int", "单次伤害 ≤ 怪物生命 ≤ 21 亿安全；攻击 1 亿 × 技能倍率 1,000% × 暴击 2 = 20 亿，接近上限，**攻击到数亿后需要复查这一步**"],
        ["属性写入包", "`<i` 有符号 32 位，`min(INT32_MAX, …)`", "`struct.pack('<i', min(INT32_MAX, …))`", "攻击/生命/防御到 21 亿被截断；1 亿攻击仍有约 20 倍余量"],
        ["存档", "Python 整数、JSON", "无上限", "没有问题"],
        ["客户端属性显示", "Flash 文本字段", "未在服务端验证", "**需要实机查看 7～9 位数字（800 万、1 亿）是否被截断或换行**，列入人工验收"],
    ]))
    out.append("\n\n## 7. 预算与现有系统的冲突和我的处理建议\n\n")
    out.append(table(["冲突", "现状", "建议"], [
        ["怪打玩家公式", "`怪攻击 × 100 ÷ (100 + 玩家防御)`：玩家防御 400 万时，攻击 500 万的 Boss 一下只打 125 点", "必须改成与玩家打怪同一类曲线，例如 `攻击² ÷ (攻击 + 防御)`（第 3 份文档用模拟验证），否则防御一旦上百万就没有任何怪能威胁玩家，Boss 攻击预算形同虚设"],
        ["仙术 +300%", "攻防暴闪另加 300%，约总量 ×4", "取消百分比，改为固定加成并入 40 万预算；保留有限数量的 Buff 玩法不动"],
        ["变身卡", "最高 999,999 攻击 / 9,999,999 生命（珍藏版鼬）", "预算 10 万攻击：把单卡上限收敛到预算内，珍藏版另议（是否保留作为稀有奖励由你定）"],
        ["暴击/闪避", "怪物暴击常见 1140～5000，游戏对玩家暴击上限 500‰", "怪物暴击超过 500 无意义；闪避预算与 `_player_hit_chance` 同看，需要另做一张暴击/闪避表"],
        ["五倍变异", "所有属性 ×5 含防御；玩家打怪是减法，防御 ×5 可能让变异怪无法被打伤", "Boss 防御设计为“目标玩家攻击 ÷ 8”，变异后仍是 0.625 倍，仍可击杀（见第 3 份文档）；变异时防御只乘一个较小系数也可选"],
        ["怪物生命上限", "int32", "见第 6 节；Boss 基础生命控制在 4.29 亿以内，或把怪物生命改为 64 位（涉及协议，不建议）"],
    ]))
    out.append("\n## 8. 尚未验证\n\n- 每秒命中次数、技能倍率（影响所有时间）；\n- 装备各部位的攻击/防御/生命占比和可穿戴部位数；\n- 尾兽宠物进化与阶数的具体材料；\n- 暴击、闪避的实际预算表；\n- 材料成本（需要资源产出表的完整校准，下一轮）。\n")
    return "\n".join(out)


# ======================================================================================================================
def collect_monsters() -> list[dict]:
    seen, where = {}, defaultdict(list)
    for map_id in CATALOG.map_ids:
        definition_map = CATALOG.get_map(map_id)
        for monster in definition_map.monsters:
            definition = CATALOG.get_monster_definition(monster.template_id)
            if definition is None:
                continue
            seen.setdefault(monster.template_id, (definition, monster.respawn_seconds))
            if definition_map.name not in where[monster.template_id]:
                where[monster.template_id].append(definition_map.name)
    rows = []
    for template_id, (definition, respawn) in seen.items():
        rows.append(dict(id=template_id, name=definition.name, level=definition.level, boss=definition.boss, hp=definition.max_hp, attack=definition.attack, defence=definition.defence,
                         crit=definition.critical, evasion=definition.evasion, speed=definition.speed, fixed=definition.fixed_damage, exp=definition.experience,
                         maps="、".join(where[template_id][:2]), respawn=respawn, elite="、".join(f"{game.EliteAttribute(a.attr_type).name}×{a.value}({a.probability_per_10k / 100:.2f}%)" for a in (definition.elite_candidates or ())[:3])))
    return rows


def level_hours(level: int) -> float:
    """When on-curve players are at this level (the basic stage ends at ~25 h with level 200)."""
    return 25 * (level / 200) ** 1.3


def candidate_monster(row: dict, band_medians: dict[int, tuple[float, float, float]]) -> tuple[float, float, float]:
    if row["level"] < 100 or row["boss"]:
        return row["attack"], row["defence"], row["hp"]
    curve = d.monster_curve(row["level"])
    median = band_medians[row["level"] // 10]
    out = []
    for value, mid, target in zip((row["attack"], row["defence"], row["hp"]), median, curve):
        out.append(target * min(2.0, max(0.5, value / mid if mid else 1.0)))
    return tuple(out)


def document_monsters() -> str:
    rows = [r for r in collect_monsters() if not r["boss"] and 10 <= r["level"] <= 200]
    rows.sort(key=lambda r: (r["level"], r["id"]))
    by_band: dict[int, list[dict]] = defaultdict(list)
    for r in rows:
        by_band[r["level"] // 10].append(r)
    medians = {band: tuple(statistics.median(r[k] for r in items) for k in ("attack", "defence", "hp")) for band, items in by_band.items()}
    bm = CATALOG._balance_monster_drops()
    special, overrides = bm.get("specialDrops", {}), bm.get("dropOverrides", {})

    with (DOCS / "数值方案-小怪完整表.csv").open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["怪物ID", "名称", "等级", "地图", "战力评级", "现攻击", "现防御", "现生命", "候选攻击", "候选防御", "候选生命", "暴击(未改)", "闪避(未改)", "速度(未改)", "固定伤害(未改)", "经验(现)", "金币最小", "金币最大", "精英词条(现有)", "特殊掉落/覆盖", "刷新秒"])
        for r in rows:
            a, de, hp = candidate_monster(r, medians)
            minimum = max(10, r["level"] * 4)
            drops = "；".join(f"{x.get('itemId') or x.get('pool')}@{x.get('prob10000', 0) / 100:.2f}%" for x in special.get(str(r["id"]), [])) + ("；完全替换" if str(r["id"]) in overrides else "")
            writer.writerow([r["id"], r["name"], r["level"], r["maps"], d.rating_of_monster(r["level"], bool(r["elite"])), r["attack"], r["defence"], r["hp"], round(a), round(de), round(hp), r["crit"], r["evasion"], r["speed"], r["fixed"], r["exp"], minimum, minimum * 2, r["elite"], drops, r["respawn"]])

    out = ["# 数值方案 2：10～200 级小怪与精英怪（候选，未生效）\n",
           f"完整表：`docs/数值方案-小怪完整表.csv`（{len(rows)} 种、按等级排序，含你要求的全部列；材料/掉落列给出“特殊掉落/覆盖”，通用掉落见下文第 3 节）。**没有修改任何怪物数据。**\n",
           "规则：100 级以前保持原版；≥100 级的普通怪 `候选 = 参考曲线(等级) × (该怪现值 ÷ 同十级段中位数)`（比例限制在 0.5～2），参考曲线是你给的 100/120/140/160/180/200 级参考值之间的对数线性插值。精英怪在这个游戏里是**词条变异**（每只怪各有生命/攻击/防御/暴击/闪避/金币的词条，倍数写在怪物自己的数据里，出现概率会 ×5），所以精英怪不另设数值，沿用词条倍数；下表给出变异后的数值。\n",
           "\n## 1. 各等级段：现状 → 候选（中位数）\n"]
    band_rows = []
    for band in sorted(by_band):
        items = by_band[band]
        medians_now = tuple(statistics.median(r[k] for r in items) for k in ("attack", "defence", "hp"))
        cand = [candidate_monster(r, medians) for r in items]
        medians_new = tuple(statistics.median(c[i] for c in cand) for i in range(3))
        band_rows.append([f"{band * 10}～{band * 10 + 9}", len(items)] + [fmt(v) for v in medians_now] + [fmt(v) for v in medians_new])
    out.append(table(["等级段", "怪数", "现攻击", "现防御", "现生命", "候选攻击", "候选防御", "候选生命"], band_rows))
    jumps = [(r["level"], r["name"], r["hp"]) for r in rows if r["level"] >= 150]
    out.append("\n**现状问题**：等级 172 的精英（如白绝、神树根兽）攻击 27 万、生命 800 万，已经高于你给的 160 级参考（8 万/800 万）和 180 级（18 万/1800 万）中的攻击值，说明现有数据与参考值的曲线不一致，候选值会把它们拉回曲线。\n")

    out.append("\n## 2. 战斗效率检查（击杀时间 1～5 秒）\n\n" + assumptions_block() +
               "\n\n候选怪 vs 不同攻击的玩家（击杀时间 = 生命 ÷ ((攻击 − 防御) × 暴击期望 × 每秒命中次数)，秒）：\n\n")
    ttk_rows = []
    for level in (100, 120, 140, 160, 180, 200):
        a, de, hp = d.monster_curve(level)
        ttk_rows.append([level, fmt(a), fmt(de), fmt(hp)] + [("%.1f" % d.time_to_kill(p, de, hp)) if p > de else "打不动" for p in (100_000, 500_000, 2_000_000, 8_000_000, 30_000_000)])
    out.append(table(["怪等级", "攻击", "防御", "生命", "攻击 10 万", "50 万", "200 万", "800 万", "3000 万"], ttk_rows))
    out.append("\n读法：200 万攻击的玩家（20～30 小时）打 160～180 级小怪 约 2～5 秒；800 万毕业玩家打 200 级小怪约 %.1f 秒，打 100 级旧地图小怪约 %.2f 秒（碾压）。10 万攻击的玩家打不动 200 级怪（防御 18 万）——这是设计意图（地图门槛），若要软化可把防御曲线压低。\n" % (
        d.time_to_kill(8e6, *d.monster_curve(200)[1:]), d.time_to_kill(8e6, *d.monster_curve(100)[1:])))

    out.append("\n## 3. 每小时经验、金币与掉落\n\n")
    out.append("金币公式沿用现状：普通怪 = `max(10, 等级×4)` 到 ×2；Boss = 等级×15,000 ±20%。通用掉落沿用 `monster_drops` 配置（普通道具 45%、精魄 20%、食材 2%、卡片 0.3%、技能书/碎片 0.03% 每次击杀；周五六日 10:00～20:00 双倍），这些概率本方案**不改**。\n\n")
    level_rows = []
    for level in (100, 120, 140, 160, 180, 200):
        attack_now = d.attack_at_hours(level_hours(level))
        a, de, hp = d.monster_curve(level)
        ttk = d.time_to_kill(attack_now, de, hp) if attack_now > de else float("inf")
        kills_per_hour = 3600 / (ttk + 3.0) if ttk != float("inf") else 0
        need = game.EXP_BY_LEVEL[level] if level < len(game.EXP_BY_LEVEL) else 0
        hours_for_level = level_hours(level) - level_hours(level - 10)
        exp_per_kill = need * 10 / (hours_for_level * kills_per_hour) / 10 if kills_per_hour else 0   # level-up cost spread over the hours of this band
        level_rows.append([level, "%.1f" % level_hours(level), fmt(attack_now), "%.1f" % ttk, fmt(kills_per_hour), fmt(max(10, level * 4) * 1.5 * kills_per_hour), fmt(need), "%.2f" % hours_for_level, fmt(exp_per_kill),
                           fmt(statistics.median([r["exp"] for r in rows if r["level"] // 10 == level // 10] or [0]))])
    out.append(table(["等级", "到达小时", "同级同进度玩家攻击", "击杀秒", "每小时击杀（含 3 秒走位）", "每小时金币", "升到下一级所需经验", "本段计划小时数", "每次击杀应给经验", "现中位经验"], level_rows))
    out.append("\n（“同级同进度”：200 级对应 25 小时、200 万攻击，等级与小时的关系 `25 × (等级/200)^1.3`；“每次击杀应给经验” = 升级经验 ÷ (本段小时 × 每小时击杀)。这是校准经验倍率的目标，实际是否需要改经验，要看现有经验是否已落在这个量级——表中最后两列直接对比。）\n")
    out.append("""
### 3.1 这张表暴露的问题（需要你决定）

1. **经验表与怪物经验相差 3～5 个数量级。** 现有升级经验：100 级 29.9 亿、180 级 6890 亿；而 100 级怪每只给约 5,000 经验。按 25 小时到 200 级的节奏，每只怪要给 2,000 万～7 亿经验，这是不可能的“校准”，说明高等级的升级主要靠经验道具（修炼灵符等）而不是杀怪。本方案**没有重做经验表**：如果希望靠杀怪升级，需要同时调整经验表和怪物经验（建议先看经验道具的产出，再定怎么改）。
2. **普通小怪的等级有空洞。** 全游戏的普通小怪在 140～169 级和 190～200 级之间没有（上表“怪数”只有 130～139 和 170～189 级），你给的 140、160、200 级参考值目前没有对应的怪可套用。建议：要么新增这些等级的小怪（独立 ID），要么把现有 172 级的精英下调到曲线上，作为 160 级段使用。
3. 110～119 级（5 只）、120～129 级（7 只）、130～139 级（2 只）样本很小，比例系数已限制在 0.5～2 倍，个别仍可能偏离，需要你过目 CSV。
""")
    return "\n".join(out)


# ======================================================================================================================
def document_bosses() -> str:
    bosses = [r for r in collect_monsters() if r["boss"] and r["name"][:4] != "【测试】" and r["level"] >= 100]
    bosses.sort(key=lambda r: (r["level"], r["id"]))
    rows, designed = [], {name: d.designed_boss(name) for name in d.RATINGS}
    tilt = {"纲手": dict(hp=1.3), "我爱罗": dict(defence=1.3), "雷影": dict(attack=1.1), "艾": dict(attack=1.1), "大野木": dict(attack=1.3)}
    for r in bosses:
        original = r["level"] <= d.UNCHANGED_UP_TO_ID_LEVEL
        rating = d.rating_of_boss(r["name"], r["level"])
        new = designed[rating]
        factors = {}
        for key, value in tilt.items():
            if key in r["name"] and "纲手" if False else key in r["name"]:
                factors = value
        rows.append(dict(r, rating=rating if not original else "（原版，不改）", original=original,
                         attack=r["attack"], new_attack=r["attack"] if original else new["attack"] * factors.get("attack", 1.0),
                         new_defence=r["defence"] if original else new["defence"] * factors.get("defence", 1.0),
                         new_hp=r["hp"] if original else new["hp"] * factors.get("hp", 1.0)))
    out = ["# 数值方案 3：Boss 评级、修改前后对照与挑战矩阵（候选，未生效）\n",
           "原版水木到 100 级佩恩六道（等级 ≤ 100 的全部 Boss）**保持原样**；需要加强这些原著人物时，新开独立 ID 的“真·”版本（本方案没有创建）。评级只用于 100 级以上的 Boss，评级的归属是我按名字和等级做的初稿（`RATING_BY_KEYWORD`），需要你审。\n",
           "## 0. 评级与设计规则\n"]
    out.append(table(["评级", "综合战力指数", "基础攻击", "设计面向的玩家攻击（= 7 × Boss 攻击）", "设计防御（= 该玩家攻击）", "目标击杀秒数", "需要的生命", "设计生命（封顶 20 亿）"],
                     [[name, fmt(power), fmt(a), fmt(designed[name]["challenger"]), fmt(designed[name]["defence"]), d.KILL_SECONDS[name], fmt(designed[name]["wanted_hp"]), fmt(designed[name]["hp"])] for name, (a, power) in d.RATINGS.items()]))

    out.append("\n规则解释：\n- 攻击取你给定的评级基础值；面向的玩家攻击 = 7 × Boss 攻击（此时 Boss 大约要打 60 下才能打倒同档玩家，与几十秒的击杀时间匹配）。**六道级 Boss（攻击 120 万）对应 840 万攻击的毕业玩家**，六道高阶对应约 1750 万，六道巅峰对应 3500 万（约 1500 小时的玩家）；\n- 防御 = 面向的玩家攻击；生命 = 面向玩家的每秒伤害 × 目标击杀秒数，**封顶 20 亿**（int32 上限 21.47 亿），超过封顶的评级实际击杀时间比目标短；\n- 这个设计**只有在玩家打怪也改成比例公式** `攻击²/(攻击+防御)` **时才成立**：现在是 `攻击 − 防御`，防御等于攻击就只剩 1 点伤害，五倍变异更是完全打不动；\n- 五影的“恢复 / 护盾 / 速度 / 爆发”见第 4 节。\n")
    out.append("\n### 0.1 评级之间的实际差距\n\n评级基础攻击比：影级 1，超影 5，准六道 8，六道 12，六道高阶 25，六道巅峰 50；而战力指数比是 1 : 10 : 20 : 30 : 60 : 120。战力指数是攻、防、生的综合，攻击比小于指数比是合理的（防御、生命随等级一起涨）。\n")

    out.append("\n## 1. 全部 100 级以上 Boss：修改前后\n\n")
    body = []
    for r in rows:
        mutant_hp = r["new_hp"] * 5
        body.append([r["id"], r["name"], r["level"], r["rating"], fmt(r["attack"]), fmt(r["defence"]), fmt(r["hp"]), fmt(r["new_attack"]), fmt(r["new_defence"]), fmt(r["new_hp"]),
                     "是" if r["hp"] * 5 > game.INT32_MAX else "否", "是" if mutant_hp > game.INT32_MAX and not r["original"] else "否"])
    out.append(table(["ID", "名称", "等级", "评级", "现攻击", "现防御", "现生命", "新攻击", "新防御", "新生命", "现五倍变异被截断", "新五倍变异被截断"], body))
    clipped_now = sum(1 for r in rows if r["hp"] * 5 > game.INT32_MAX)
    clipped_new = sum(1 for r in rows if not r["original"] and r["new_hp"] * 5 > game.INT32_MAX)
    out.append(f"\n现状有 **{clipped_now} 个** Boss 的五倍变异生命超过 int32 被截断（实际倍数小于 5）；候选后 {clipped_new} 个。\n")

    out.append("\n## 2. 普通 Boss 与五倍变异 Boss 的属性对照（按评级）\n\n")
    mutant_rows = []
    for name, spec in designed.items():
        mutant_rows.append([name, fmt(spec["attack"]), fmt(spec["defence"]), fmt(spec["hp"]), fmt(spec["attack"] * 5), fmt(spec["defence"] * 5), fmt(spec["hp"] * 5), ("是（约 ×%.1f）" % (game.INT32_MAX / spec["hp"])) if spec["hp"] * 5 > game.INT32_MAX else "否"])
    out.append(table(["评级", "普通攻击", "普通防御", "普通生命", "变异攻击 ×5", "变异防御 ×5", "变异生命 ×5", "变异生命超 int32"], mutant_rows))
    out.append("\n变异时生命超过 21.47 亿的会被 int32 截断，实际倍数小于 5（见最后一列）。\n")

    out.append("\n## 3. 挑战矩阵（模拟 200 次，随机暴击）\n\n玩家模型：攻击 A，防御 0.5A，生命 1.875A（200 万玩家 = 100 万防御 / 375 万生命；800 万 = 400 万 / 1500 万；1 亿 = 5000 万 / 1.875 亿）。**两组公式**：“当前”= 玩家打怪 `攻击−防御`、怪打玩家 `怪攻击×100/(100+玩家防御)`；“候选”= 两个方向都用 `攻击²/(攻击+对方防御)`。Boss 按候选公式设计，“当前”表用来展示现有公式下它为什么不成立。\n\n")
    players = [2_000_000, 8_000_000, 10_000_000, 30_000_000, 100_000_000]
    for formula, label in (("current", "当前公式"), ("candidate", "候选公式")):
        out.append(f"\n### {label}\n\n")
        header = ["评级 / 状态"] + [f"{fmt(p)} 攻击玩家：胜率 / 击杀秒 / 被打几下倒" for p in players]
        table_rows = []
        for name, spec in designed.items():
            for mutant in (False, True):
                boss = {k: spec[k] * (5 if mutant and k in ("attack", "defence", "hp") else 1) for k in ("attack", "defence", "hp")}
                boss["hp"] = min(game.INT32_MAX, boss["hp"])      # the server clamps a mutant's life to int32
                interval = d.ASSUMPTIONS["boss_attack_interval"]
                cells = []
                for p in players:
                    result = d.simulate(p, boss, formula, interval, rounds=100)
                    cells.append(f"{result['win']:.0%} / {fmt(result['kill_s']) if result['kill_s'] != float('inf') else '∞'} / {fmt(result['hits_to_die'])}")
                table_rows.append([f"{name}{'（变异）' if mutant else ''}"] + cells)
        out.append(table(header, table_rows))
    out.append("\n读法：“被打几下倒”是玩家生命 ÷ Boss 单下伤害。**当前公式下，任何防御超过几万的玩家都几乎不会被击倒，Boss 攻击预算无从体现；候选公式下才出现“越级打 → 先被打死、对口打 → 能赢、越过很多 → 碾压”的梯度。** 变异怪攻击、防御、生命同时 ×5，对口玩家基本打不过，只有高一档以上的玩家才有胜率，这是五倍变异想要的效果，但要确认是否符合你对“变异”的期待。\n")

    out.append("\n## 4. 五影技能与基础属性的关系（已知部分）\n\n")
    out.append("- 四战五影（`BOSS_BEHAVIORS`）出手间隔 0.6 秒，是普通 Boss 间隔（本表假设 1.5 秒）的 2.5 倍频率，实际每秒伤害比矩阵再高 2.5 倍；\n- 护盾：`KAGE_SHIELD_SKILLS`、`SHIELD_ADVANTAGE_REDUCTION`、`SHIELD_REVERSE_COUNTER_*`，护盾按五行克制减伤，有 `SHIELD_CONTROL_IMMUNE_ABOVE_LEVEL`（高于某等级免疫控制），我没有把护盾减伤折算进模拟，**矩阵偏乐观**；\n- 纲手的恢复、雷影的速度、大野木的爆发：候选里用倾向系数表示（纲手生命 ×1.3、我爱罗防御 ×1.3、雷影攻击 ×1.1、大野木攻击 ×1.3），具体恢复比例和爆发倍率需要读取各自技能表后再校准，**这一项没有量化完成**；\n- 二阶段：我爱罗 → 守鹤、奇拉比 → 八尾等（`ALL_SECOND_PHASES`），击杀一阶段后又出现一个新 Boss，等于总生命翻倍，本矩阵只模拟一阶段。\n")
    out.append("\n## 5. 未验证\n\n- 每秒命中次数、Boss 实际出手频率、各技能；\n- 护盾、恢复、二阶段、召唤小怪对战斗时间的影响；\n- 玩家闪避对 Boss 命中的影响（未建模）；\n- 战力指数和评级是我按名字归属，未参考“者之书”等公式书（我没有这些资料，需要你给出评分来源，才能生成各人物攻防生速倾向）。\n")
    return "\n".join(out)


def main() -> None:
    FIGURES.mkdir(parents=True, exist_ok=True)
    (DOCS / "数值方案-1-预算与成长.md").write_text(document_budget_and_growth(), encoding="utf-8")
    (DOCS / "数值方案-2-小怪与精英.md").write_text(document_monsters(), encoding="utf-8")
    (DOCS / "数值方案-3-Boss评级与挑战矩阵.md").write_text(document_bosses(), encoding="utf-8")
    print("written; unlimited growth fit p=%.2f N=%.1f C=%s" % (d.P_UNLIMITED, d.N_UNLIMITED, fmt(d.C_UNLIMITED)))


if __name__ == "__main__":
    main()
