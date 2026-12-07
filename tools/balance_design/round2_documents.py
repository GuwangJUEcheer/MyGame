#!/usr/bin/env python3
"""Writes the second-round review edition: docs/数值方案2-评审版.md, 数值方案2-附录A-Boss评级与对比.md (+csv), 数值方案2-附录B-新增小怪.csv and the figures."""
from __future__ import annotations

import csv
import random
import statistics
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_candidate_design as base
import round2_model as m
from build_candidate_design import fmt, svg_lines, table

game, CATALOG, DOCS, FIGURES = m.game, m.CATALOG, base.DOCS, base.FIGURES
ROT = m.rotation()
BOSS_INTERVAL, MONSTER_INTERVAL, KAGE_INTERVAL = 1.25, 2.0, 0.6        # BOSS_ATTACK_INTERVAL_SECONDS, MONSTER_ATTACK_INTERVAL_SECONDS, BOSS_BEHAVIORS of the world kages
MUTANT_CHANCE = 0.05                                                    # WORLD_BOSS_MUTANT_CHANCE_PER_10K = 500
PLAYERS = [(2_000_000, "200 万"), (8_000_000, "800 万"), (10_000_000, "1000 万"), (30_000_000, "3000 万"), (100_000_000, "1 亿")]


def player_build(attack: float) -> tuple[float, float, float]:
    """(attack, defence, life) of a player of that attack: up to 800 万 from the systems' schedule, beyond it in the graduate's proportions (the unlimited growth adds all three)."""
    if attack <= 8_000_000:
        low, high = 0.0, 60.0
        for _ in range(60):
            mid = (low + high) / 2
            low, high = (mid, high) if m.player_at(mid)["attack"] < attack else (low, mid)
        built = m.player_at(high)
        return built["attack"], built["defence"], built["hp"]
    return attack, attack * 0.5, attack * 1.875


def boss_for(rating: str, mutant: bool) -> dict:
    attack, defence, hp = m.interpolate(m.RATING_INDEX[rating])
    factor = 5 if mutant else 1
    return {"attack": attack * factor, "defence": defence * factor, "hp": hp * factor}


def matrix_cell(player_attack: float, rating: str, rounds: int = 120) -> tuple[float, float, float, float]:
    """(win normal, win the mutant right after (same life, no potion), win a mutant from full life, median life left after the normal boss)."""
    a, d, hp = player_build(player_attack)
    rng = random.Random(7)
    wins_normal = after = fresh = 0
    left = []
    for _ in range(rounds):
        first = m.continuous_fight(a, d, hp, [boss_for(rating, False), boss_for(rating, True)], BOSS_INTERVAL, rng, ROT["attack_per_second"])
        if first[0]["won"]:
            wins_normal += 1
            left.append(first[0]["life_left"])
            after += 1 if len(first) > 1 and first[1]["won"] else 0
        fresh += 1 if m.continuous_fight(a, d, hp, [boss_for(rating, True)], BOSS_INTERVAL, rng, ROT["attack_per_second"])[0]["won"] else 0
    return wins_normal / rounds, (after / wins_normal if wins_normal else 0.0), fresh / rounds, statistics.median(left) if left else 0.0


def budget_chart() -> None:
    width, height, left, row = 760, 40 + 24 * len(m.BUDGET), 150, 24
    parts = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" font-family="sans-serif" font-size="12"><rect width="{width}" height="{height}" fill="white"/>',
             '<text x="10" y="20" font-size="15" font-weight="bold">各系统属性预算（万）：攻击 / 防御 / 生命（生命缩小为 1/3 显示）</text>']
    scale = 0.9
    for index, (name, attack, defence, hp) in enumerate(m.BUDGET):
        y = 34 + index * row
        parts.append(f'<text x="8" y="{y + 12}">{name}</text>')
        x = left
        for value, color in ((attack, "#d62728"), (defence, "#1f77b4"), (hp / 3, "#2ca02c")):
            parts.append(f'<rect x="{x}" y="{y}" width="{value * scale}" height="16" fill="{color}"/>')
            x += value * scale
        parts.append(f'<text x="{x + 6}" y="{y + 12}">{attack} / {defence} / {hp}</text>')
    parts.append("</svg>")
    (FIGURES / "round2_budget.svg").write_text("\n".join(parts), encoding="utf-8")


def new_monsters() -> list[dict]:
    """One new ordinary monster for each missing level (140-169 and 190-200): art, behaviour and map reused from the nearest existing ordinary monster."""
    ordinary = []
    for map_id in CATALOG.map_ids:
        game_map = CATALOG.get_map(map_id)
        for monster in game_map.monsters:
            definition = CATALOG.get_monster_definition(monster.template_id)
            if definition and not definition.boss and not definition.name.startswith("【精英】") and monster.respawn_seconds is not None:
                ordinary.append((definition.level, monster.template_id, definition.name, game_map.name, game_map.map_id, monster.respawn_seconds, definition))
    levels = (140, 146, 152, 158, 164, 169, 190, 195, 200)
    rows, next_id = [], 1_000_200
    while next_id in {o[1] for o in ordinary} or CATALOG.get_monster_definition(next_id) is not None:
        next_id += 1
    for level in levels:
        source = min((o for o in ordinary if o[0] < 140 or 170 <= o[0] < 190), key=lambda o: abs(o[0] - level))
        attack, defence, hp = base.monster_curve(level)
        exp = max(1, round(source[6].experience * (hp / max(1, source[6].max_hp)) ** 0.5))
        attack_player = m.player_at(base_hours(level))["attack"]
        ttk = hp / max(1.0, m.hit(attack_player, defence) * ROT["attack_per_second"])
        kills = 3600 / (ttk + 3)
        rows.append(dict(id=next_id, name=f"{source[2]}·强化型", level=level, map=source[3], art_from=source[1], attack=round(attack), defence=round(defence), hp=round(hp),
                         crit=source[6].critical, evasion=source[6].evasion, speed=source[6].speed, exp=exp, gold_min=max(10, level * 4), gold_max=max(10, level * 4) * 2,
                         respawn=source[5], kills_hour=round(kills), exp_hour=round(kills * exp), gold_hour=round(kills * max(10, level * 4) * 1.5), ttk=round(ttk, 2)))
        next_id += 1
    return rows


def base_hours(level: int) -> float:
    """The hours at which a player following the schedule is at this level (200 at 25 h)."""
    return 25 * (level / 200) ** 1.3


def sharingan_costs() -> tuple[list[list], float]:
    """Real cost of 写轮眼: items per level from GameData, the monster that drops them, the live drop rate, kills and hours for a player on the schedule."""
    rate = CATALOG._balance_monster_drops().get("spiritRatePerMillion", 0) / 1_000_000
    rows, hours = [], 0.0
    for stage in range(1, 16):
        config = CATALOG.get_cultivation_stage("XieLunYan", stage)
        level_up, stage_up = config.get("levelUp", {}), config.get("stageUp", {})
        items = int(level_up.get("maxItemCnt", 0) or 0)
        mob = CATALOG.get_monster_definition(int(level_up.get("mobid", 0) or 0))
        player = m.player_at(hours)["attack"] if hours < 60 else 8_000_000
        if mob is None or items == 0 or rate == 0:
            rows.append([stage, config.get("name", ""), "—", fmt(items), "—", "—", "—", "—"])
            continue
        ttk = mob.max_hp / max(1.0, m.hit(max(player, 1.0), mob.defence) * ROT["attack_per_second"])
        kills = items / rate
        spent = kills * (ttk + 3) / 3600
        hours += spent
        rows.append([stage, config.get("name", ""), f"{mob.name} Lv{mob.level}", fmt(items), fmt(kills), f"{ttk:.2f}", f"{spent:.2f}", f"{hours:.1f}"])
    return rows, hours


def main() -> None:
    FIGURES.mkdir(parents=True, exist_ok=True)
    bosses = m.all_bosses()
    # ---- appendix A
    with (DOCS / "数值方案2-附录A-Boss评级表.csv").open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["ID", "名称", "等级", "地图", "评级", "评级指数", "评级来源(指定/推定/按等级)", "现攻击", "现防御", "现生命", "候选攻击", "候选防御", "候选生命", "是否改动", "备注"])
        for r in bosses:
            writer.writerow([r["id"], r["name"], r["level"], r["maps"], r["label"], r["index"], r["source"], r["attack"], r["defence"], r["hp"], round(r["attack"]), round(r["defence"]), round(r["hp"]), "是" if r["changed"] else "否", r["note"]])
    changed = [r for r in bosses if r["changed"]]
    conflicts = [r for r in bosses if "冲突" in r["note"]]
    mutant_over = [r for r in changed if r["hp"] * 5 > game.INT32_MAX]
    app = ["# 数值方案 2 · 附录 A：全部 Boss 评级与修改前后对比（候选）\n",
           f"共 {len(bosses)} 个 Boss（不含【测试】）。**等级 ≤ 100 的原版 Boss 只加评级标签，不改数值**（{sum(1 for r in bosses if not r['changed'] and not r['note'].startswith('评级'))} 个）；其余按评级基准改（{len(changed)} 个）；"
           f"{len(conflicts)} 个评级与等级冲突，数值暂不动，需要你确认。评级来源：**指定** = 你给的名单；**推定** = 我的设计评分（不是官方评分，需要你审）；**按等级** = 名单里没有，按等级兜底。\n",
           "完整逐行表：`数值方案2-附录A-Boss评级表.csv`（含 ID、地图、评级指数、来源、现值与候选值）。下表是节选（每个评级的数量与代表）：\n"]
    counts: dict[str, list] = {}
    for r in bosses:
        counts.setdefault(r["label"], []).append(r["name"].replace("【BOSS】", "").replace("【四战】", "四战·").replace("【五影】", "五影·"))
    app.append(table(["评级", "指数", "数量", "候选基准（攻击 / 防御 / 生命）", "代表人物"],
                     [[label, m.RATING_INDEX[label], len(names), " / ".join(fmt(v) for v in m.interpolate(m.RATING_INDEX[label])) if m.RATING_INDEX[label] >= 40 else "原版不改", "、".join(names[:6])]
                      for label, names in sorted(counts.items(), key=lambda kv: m.RATING_INDEX[kv[0]])]))
    app.append("\n## 评级与等级冲突（需要你确认）\n\n" + table(["ID", "名称", "等级", "我的评级", "来源"], [[r["id"], r["name"], r["level"], r["label"], r["source"]] for r in conflicts]) +
               "\n这些是游戏里 172～188 级的原著配角 Boss（丁次、志乃、鹿丸、李洛克、琳、守财鼠、第二个“白”）。按你的人物评级他们是上忍/上忍高阶，但游戏里他们站在 170 多级的地图，直接降低数值会改变地图定位。建议：保留现有数值与等级，仅挂上“上忍高阶（强化版）”标签，或另开独立 ID 的低配版。\n")
    app.append("\n## 候选值的规则\n\n- 评级指数在你给的锚点之间做对数线性插值（准影 50 → 影级 100 → 影级巅峰 350 → 超影 1000 → 准六道 2000 → 六道 3000 → 六道高阶 10000 → 六道巅峰 30000）；\n- 不同人物按原著能力加倾向系数（纲手生命 ×1.4、我爱罗防御 ×1.5、雷影攻击 ×1.25 防御 ×0.8、大野木攻击 ×1.4 生命 ×0.8、大蛇丸生命 ×1.2、鼬攻击 ×1.2 防御 ×0.8、水门攻击 ×1.1 防御 ×0.8、照美冥防御 ×1.1），**这些倾向是我按他们的已知技能做的设计，没有“者之书”的官方数据**；\n- 所有评级都是**游戏设计评级，不是官方评分**。\n")
    (DOCS / "数值方案2-附录A-Boss评级与对比.md").write_text("\n".join(app), encoding="utf-8")

    # ---- the new monsters
    monsters = new_monsters()
    with (DOCS / "数值方案2-附录B-新增小怪.csv").open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["新ID(预留)", "名称", "等级", "所属地图(沿用被参考怪的地图)", "外观/图标/行为沿用的怪物ID", "攻击", "防御", "生命", "暴击", "闪避", "速度", "经验", "金币最小", "金币最大", "刷新间隔秒", "击杀秒(同进度玩家)", "每小时击杀", "每小时经验", "每小时金币"])
        for r in monsters:
            writer.writerow([r["id"], r["name"], r["level"], r["map"], r["art_from"], r["attack"], r["defence"], r["hp"], r["crit"], r["evasion"], r["speed"], r["exp"], r["gold_min"], r["gold_max"], r["respawn"], r["ttk"], r["kills_hour"], r["exp_hour"], r["gold_hour"]])

    # ---- timeline from the systems
    hours = [0, 2, 5, 10, 15, 20, 25, 30, 40, 50, 60]
    series_a = [(h, m.player_at(h)["attack"]) for h in range(1, 61)]
    svg_lines(FIGURES / "round2_player_growth.svg", "玩家属性随小时（由各系统的培养进度累加，0～60 小时）", [("攻击", series_a), ("防御", [(h, m.player_at(h)["defence"]) for h in range(1, 61)]), ("生命", [(h, m.player_at(h)["hp"]) for h in range(1, 61)])], "小时", "属性", False, False)
    budget_chart()
    sharingan, sharingan_hours = sharingan_costs()
    milestones = [(25, 2_000_000), (60, 8_000_000)]

    # ---- the main document
    out = ["# 数值方案 第二轮（评审版，候选，未生效）\n",
           "> 本文件和 **`数值方案2-附录A-Boss评级表.csv`**（全部 Boss 逐行）、**`数值方案2-附录B-新增小怪.csv`**（新增小怪逐行）一起发给评审人即可（三个文件）。图在 `figures/round2_*.svg`。**没有修改任何正式配置、代码或存档。**\n",
           "## 0. 第二轮 16 条要求的完成情况\n"]
    out.append(table(["要求", "状态", "说明"], [
        ["1 战斗公式的真实验证", "**部分**", "用了真实的技能表（攻击技能倍率和冷却）、真实的怪物/Boss 出手间隔（1.25 秒、2.0 秒、四战影 0.6 秒）、真实的暴击倍率和上限；**没有调用真实的 `_calculate_player_damage` 等函数**，护盾、回血、百分比伤害、召唤物、通灵兽、固定伤害没有进入模拟"],
        ["2 原版 Boss 保留", "完成", "等级 ≤ 100 的 Boss 只加评级标签，数值不动（附录 A）"],
        ["3 评级体系与逐个评级", "完成（有待你审）", f"全部 {len(bosses)} 个 Boss 已建表，来源分“指定 / 推定 / 按等级”，{len(conflicts)} 个冲突待确认"],
        ["4 Boss 基础属性", "完成", "用你给的锚点，按评级插值，加人物倾向，不再用“防御 = 玩家攻击”"],
        ["5 五倍变异与大数值", "完成调查，未实施", "见第 4 节：服务端生命没有协议限制；客户端有一处 int 限制，列出三个方案和改造成本"],
        ["6 玩家独立预算", "**部分**", "攻击/防御/生命按你的表落地；查克拉、暴击、闪避、敏捷的独立预算**未做**（缺少这些属性在各系统里的数据）"],
        ["7 有限养成曲线", "部分", "阶数曲线沿用第一轮并修正归一化；写轮眼的真实升级成本已读出（第 6 节），其他系统的成本未读出"],
        ["8 装备（槽位、套装、词条）", "**未做**", "没有读取真实槽位、套装效果和词条数量；仍是第一轮的粗估"],
        ["9 宠物潜力（C、N 校准）", "**未做**", "没有读出潜力丹的产出和每次增量，C 与 N 仍是占位"],
        ["10 仙术、变身卡", "提出方案，未校准", "第 7 节"],
        ["11 新增小怪", "完成（待你审）", "第 5 节和附录 B：9 个等级的新增小怪，复用现有怪物的外观与地图，不动 172 级精英"],
        ["12 经验与升级", "**未做**", "仍然是第一轮发现的问题：升级经验与怪物经验差几个数量级；没有重算"],
        ["13 成长时间（C、N、p 校准依据、60 小时左右导数）", "部分", "第 2 节；毕业前由系统累加得出，毕业后由第一轮的次线性公式连接，其参数的校准依据仍是三个目标点"],
        ["14 实际资源经济", "**未完成，这是最大缺口**", "只有写轮眼的真实成本一项；材料来源、各地图每小时产出、多系统资源竞争、各无限系统的收益曲线都没有做。因此**本文不能证明玩家 60 小时能到 800 万**"],
        ["15 战斗模拟", "部分", "见第 1 条；增加了“普通 Boss 击杀后立即遇到变异 Boss，继承剩余生命”的连续战斗（第 3 节）"],
        ["16 交付物", "部分", "已交：成长图、预算图、Boss 评级表、变异对照、连续战斗矩阵、新增小怪表、协议方案、未解决问题；缺：各系统完整阶段成本表、各地图资源产出表、培养时间模拟"],
    ]))
    out.append(f"\n## 1. 战斗公式与已使用的真实数据\n\n候选双向公式 `攻击² ÷ (攻击 + 对方防御)`。真实数据来源：\n\n- 攻击技能：GameData 里可连放的两个最强技能（技能 {ROT['skills'][0]}、{ROT['skills'][1]}，倍率 {ROT['percents'][0]:.0%} 和 {ROT['percents'][1]:.0%}，冷却 {ROT['cooldown']:.2f} 秒，消耗 {ROT['mp_per_second']:.0f} 查克拉/秒）。持续输出 = {ROT['raw']:.2f} × 攻击/秒（含 30% 暴击后 {ROT['attack_per_second']:.2f}）。**平 A 没算**（它的频率由客户端决定），所以这是下限；更长冷却的大招（30 秒到 240 秒）也没算；\n- 出手间隔：Boss 1.25 秒、普通怪 2.0 秒、四战影 0.6 秒（`BOSS_ATTACK_INTERVAL_SECONDS` 等）；\n- 暴击倍率 2、玩家暴击上限 50%（`COMBAT_RATE_CAP`）；\n- 变异：所有属性 ×5、5% 概率（`WORLD_BOSS_MUTANT_*`）；\n- **没有读出**：Boss 暴击率（用 20% 占位）、护盾减伤（`SHIELD_*`）、纲手回血比例、各技能的真实伤害百分比、召唤物和通灵兽的攻击。\n")
    out.append("\n## 2. 成长：由各系统累加，不再拟合曲线\n\n玩家预算（你的表，单位万）：\n\n" + table(["系统", "攻击", "防御", "生命"], [[n, a, d_, h] for n, a, d_, h in m.BUDGET] + [["**合计**", sum(b[1] for b in m.BUDGET), sum(b[2] for b in m.BUDGET), sum(b[3] for b in m.BUDGET)]]) +
               "\n![预算](figures/round2_budget.svg)\n\n每个系统在“起止小时 + 后重指数”的计划里累加（`SCHEDULE`，起止小时是我的设计，**需要用资源经济证明**）。结果：\n\n")
    out.append(table(["累计小时", "攻击", "防御", "生命"], [[h, fmt(m.player_at(h)["attack"]), fmt(m.player_at(h)["defence"]), fmt(m.player_at(h)["hp"])] for h in hours]))
    out.append("\n![成长](figures/round2_player_growth.svg)\n\n**里程碑检查**：25 小时 → %s（目标 200 万）；60 小时 → %s（目标 800 万，毕业）。这是计划的结果，不是实测。\n" % (fmt(m.player_at(25)["attack"]), fmt(m.player_at(60)["attack"])))
    left_slope, right_slope = (m.player_at(60)["attack"] - m.player_at(59)["attack"]), None
    out.append(f"\n**60 小时前后的导数**：左侧（59→60 小时）{fmt(left_slope)} 攻击/小时。右侧用第一轮的次线性公式 `800万 + C×[(1+(t−60)/N)^p − 1]`（p = {base.P_UNLIMITED:.2f}，N = {base.N_UNLIMITED:.0f} 小时，C = {fmt(base.C_UNLIMITED)}）：{fmt(base.attack_at_hours(61) - base.attack_at_hours(60))} 攻击/小时。这三个参数是用 (100 小时, 1000 万)、(500 小时, 2000 万)、(1000 小时, 3000 万) 三个目标点拟合出来的，**不是由资源经济推出的**，要在第 6 节补完后重新拟合。毕业时的收益落差（左 {fmt(left_slope)} → 右 {fmt(base.attack_at_hours(61) - base.attack_at_hours(60))}）是有意的“毕业感”，但落差 {left_slope / max(1, base.attack_at_hours(61) - base.attack_at_hours(60)):.1f} 倍，若觉得太陡需要把有限阶段的收益往前移。\n")

    out.append("\n## 3. 实际连续战斗矩阵\n\n"
               f"玩家按第 2 节的构筑（≤ 800 万来自各系统累加；1000 万以上按毕业比例外推，**这一步不是合法构筑，是假设**）。Boss 取评级基准（不含人物倾向）。每格 120 次模拟：**普通 Boss 胜率 / 赢了之后立刻接变异 Boss 的胜率（继承剩余生命，不吃药）/ 变异 Boss 满血挑战胜率**；变异不做 int32 截断（假设按第 4 节放开）。出手间隔 1.25 秒。\n\n")
    ratings = ["影级", "影级巅峰", "超影", "准六道", "六道", "六道高阶", "六道巅峰"]
    rows = []
    for rating in ratings:
        row = [rating]
        for attack, _ in PLAYERS:
            normal, after, fresh, left = matrix_cell(attack, rating)
            row.append(f"{normal:.0%} / {after:.0%} / {fresh:.0%}")
        rows.append(row)
    out.append(table(["评级"] + [f"{label} 攻击" for _, label in PLAYERS], rows))
    out.append(f"\n读法：变异 Boss 的 5 倍属性使“赢普通 Boss 后马上接变异”基本是另一场硬仗；变异按 {MUTANT_CHANCE:.0%} 概率出现，所以玩家期望遇到的难度不是第三个数字。**没有计入吃药、复活、技能冷却中的大招、护盾和回血，对玩家和 Boss 都偏简化。**\n")

    out.append("\n## 4. 大数值与协议兼容（调查结论）\n\n")
    out.append(table(["环节", "现状（读源码和反编译客户端得到）", "结论"], [
        ["服务端怪物生命", "Python 整数；只有 3 处主动 `min(INT32_MAX, …)`（普通变异/狂暴配置、副本属性、世界 Boss 变异）", "删除这 3 处即可，没有协议限制；这是改造成本最低的部分（约 3 行 + 测试）"],
        ["Boss 生命发给客户端的路径", "出生包不带生命值；战斗中只发“生命百分比”（`SHOW_MONSTER_HP`）和每次伤害数值；`TARGET_INFO`（选中目标）以文本发送 `hp:max_hp` 绝对值", "百分比血条不受影响；`TARGET_INFO` 的客户端解析类型**还没有核对**"],
        ["客户端本地战斗", "`Monster.clientCombatMaxHp` 返回 `int`，由 GameData 的 `maxHP × 精英倍率` 算出；`clientCombatHp` 也是 `int`，`Math.min(clientCombatHp, 伤害)` 用它裁剪单次伤害显示", "**生命超过 21.47 亿时客户端本地值会回绕，伤害显示被裁剪。**这是唯一确认的客户端限制"],
        ["单次伤害", "`patch_client_damage_number` 已把中间量改成 Number，最终转 `int`", "攻击 × 技能倍率 × 暴击 超过 21.47 亿（例如攻击 3 亿 × 360% × 2）会溢出；现阶段（≤ 1 亿）安全"],
        ["经验、金币", "服务端整数；写入协议处多处 `<i` 并 `min(INT32_MAX, …)`", "单次经验/金币 > 21 亿会被截断；Boss 金币 = 等级 × 15000 ≈ 300 万，安全"],
    ]))
    out.append("\n**三个方案：**\n\n" + table(["方案", "做法", "改造成本", "风险"], [
        ["A. 只放开服务端（推荐的第一步）", "删除 3 处 `INT32_MAX` 截断；客户端仍显示百分比血条；超过 21.47 亿的 Boss 在客户端本地战斗里用服务端权威结算", "很小（服务端），但**客户端的伤害裁剪仍可能把单次伤害显示成偏小的值**（只影响数字显示，不影响结算）", "低；需要实机验证数字显示"],
        ["B. 修客户端 `int` → `Number`", "用现有的 ABC 补丁方式（类似 `patch_client_damage_number.py`）改 `Monster.clientCombatMaxHp` 和 `clientCombatHp` 的类型，并核对 `TARGET_INFO` 解析", "中：一个补丁脚本 + FFDec 反编译验证 + 回归；不改协议", "中；要保证所有使用这两个值的地方（共 5 处）一起改"],
        ["C. 比例化显示", "服务端保持真实生命，对客户端发缩放后的生命（例如 ÷ 缩放因子），伤害同比例缩放", "大：所有伤害和生命数字都要双向换算，容易出现显示与结算不一致", "高；不建议"],
    ]))
    out.append("\n**当前阶段的临时兼容方案**：如果不做 B，只能保留生命 ≤ 21.47 亿（六道及以上评级的生命会超出，所以它们的五倍变异不是完整的 5 倍）。这**不是完整的五倍变异设计**，应当在文档里明确。\n")

    out.append("\n## 5. 新增小怪（补 140～169 级、190～200 级）\n\n")
    out.append("每个新增怪复用现有普通小怪的外观、图标、行为、地图和刷新间隔，名字暂用“原名·强化型”，**ID 是预留的，没有写入游戏**；不动 172 级精英。属性取第一轮的小怪曲线；经验由原怪经验按 √生命比放大（**不是升级校准的结果，见第 8 节**）；击杀秒和每小时收益按“同进度玩家”（25 小时 = 200 级）计算。\n\n")
    out.append(table(["新 ID", "名称", "等级", "地图", "外观沿用", "攻击", "防御", "生命", "经验", "金币", "刷新秒", "击杀秒", "每小时击杀", "每小时经验", "每小时金币"],
                     [[r["id"], r["name"], r["level"], r["map"], r["art_from"], fmt(r["attack"]), fmt(r["defence"]), fmt(r["hp"]), fmt(r["exp"]), f"{r['gold_min']}～{r['gold_max']}", r["respawn"], r["ttk"], fmt(r["kills_hour"]), fmt(r["exp_hour"]), fmt(r["gold_hour"])] for r in monsters]))
    out.append("\n**没有读出**：这些怪放在哪张地图、与现有怪的混合比例；掉落材料（沿用 `monster_drops` 的通用概率）；多人形 NPC 参与活动和大量小怪同时攻击玩家的自动群攻场景。\n")

    out.append("\n## 6. 实际培养成本：写轮眼（唯一读出真实成本的系统）\n\n")
    out.append(f"数据来自 GameData 的 `XieLunYan`：每级需要的“精魄”数量（`maxItemCnt`）、掉落它的怪物（`mobid`）；精魄的掉率取**当前线上配置** `spiritRatePerMillion` = {CATALOG._balance_monster_drops().get('spiritRatePerMillion', 0) / 10_000:.0f}%（文件默认值是 2%，被改成了 10 倍；若恢复默认，所有时间 ×10）。击杀秒按第 2 节的玩家和候选公式计算，另加 3 秒走位。\n\n")
    out.append(table(["阶", "名称", "刷哪只怪", "需要精魄", "需要击杀", "击杀秒", "本阶小时", "累计小时"], sharingan))
    out.append(f"\n**结论**：按这个真实成本，写轮眼 15 阶累计需要约 **{sharingan_hours:,.0f} 小时**，主要被第 15 阶的 100,000 个精魄决定，远超第一轮估算的 8 小时。也就是说，**要么大幅降低第 15 阶的精魄需求，要么提高掉率，写轮眼才能装进 60 小时毕业计划**；这条也提醒：其他系统（轮回眼、尾兽、装备）的真实成本如果也是这个量级，60 小时毕业无法成立。这是第 14 条里“不能靠拟合曲线宣称 60 小时”的第一个实证。每阶还需要的“写轮眼灵符”（`stageUp.needItemCnt`，按 `prob` 概率成功）的来源没有读出，没有计入。\n")

    out.append("\n## 7. 仙术、变身卡、装备、宠物：目前能给的立场\n\n"
               "- **仙术**：保留技能和开启特效，把“攻防暴闪统一 +300%”降到一个按预算校准的较小倍率。粗算：预算中除仙术外的攻击 760 万，仙术固定部分 40 万，若再保留百分比，+5%～+10% 就会再贡献 38～76 万，所以百分比建议降到 **+5% 以内**，并把固定加成的 40 万相应减去。**具体倍率需要在“开启前后真实战斗收益”里校准，没做。**\n"
               "- **变身卡**：保留珍藏版宇智波鼬和玩家已有卡片；把珍藏版 999,999 攻击 / 9,999,999 生命降到预算里变身卡 10 万攻击 / 30 万生命的 **2～3 倍**（稀有加成），具体数字待你决定。未做校准。\n"
               "- **装备**：强化 +25 约 ×2 只是候选；需要读真实槽位、套装效果、可穿戴限制和词条数量，才能算全身预算和“换装后其他系统是否瞬间失效”，**没做**。\n"
               "- **宠物**：同意取消潜力平方项；A(n) 的 C、N 必须由潜力丹的真实产出确定，**没做**，p 的 0.5～0.75 对照也未做。\n")
    out.append("\n## 8. 经验与升级\n\n未重算。第一轮发现升级经验（100 级 29.9 亿）与怪物经验（约 5,000）相差几个数量级；本轮没有结合经验道具产出、任务和活动经验重新算每个等级段的耗时，因此新增小怪的经验也只是占位。\n")
    out.append("\n## 9. 仍未解决的问题\n\n1. 资源经济（要求 14）只做了写轮眼一项，是最大缺口；60 小时到 800 万目前**不能证明**；\n2. 装备（真实槽位、套装、词条）、宠物（C、N）、经验升级、查克拉/暴击/闪避/敏捷独立预算都没做；\n3. 战斗验证没有调用真实的伤害函数，也没有护盾、回血、百分比伤害、召唤物、通灵兽、固定伤害；\n4. Boss 的人物倾向、评级归属需要你审；评级与等级冲突的 7 个 Boss 需要你确认；\n5. `TARGET_INFO` 的客户端解析类型未核对，大数值的客户端显示需要实机验证；\n6. 新增小怪的地图与混合比例、掉落材料。\n")
    (DOCS / "数值方案2-评审版.md").write_text("\n".join(out), encoding="utf-8")
    print("bosses", len(bosses), "changed", len(changed), "conflicts", len(conflicts), "sharingan hours", round(sharingan_hours))


if __name__ == "__main__":
    main()
