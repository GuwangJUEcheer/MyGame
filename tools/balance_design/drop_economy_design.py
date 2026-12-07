#!/usr/bin/env python3
"""Candidate drop economy (read-only): revised pack grading, drop tables for monsters, elites, bosses and hidden maps, resources per hour per map, time to finish each system.

Writes into docs/掉落经济调整/. Nothing here changes a game file. Value unit: "% of one system's finite requirement" (where the requirement can be read from GameData) times a system weight;
items whose system requirement is not readable get a flagged fixed estimate. Every table says which of its numbers are estimates.
"""
from __future__ import annotations

import csv
import math
import statistics
import sys
from collections import defaultdict
from pathlib import Path

TOOLS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOLS))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import fake_flash_server as game  # noqa: E402
import round2_model as model  # noqa: E402

C = game.GAME_DATA_CATALOG
OUT = TOOLS.parent / "docs" / "掉落经济调整"
BM = C._balance_monster_drops()
ROT = model.rotation()["attack_per_second"]
CORE = {"装备", "写轮眼", "轮回眼", "尾兽"}
WEIGHT = {"装备": 1.0, "写轮眼": 1.0, "轮回眼": 1.0, "尾兽": 1.0, "通灵": 0.6, "仙术": 0.6, "技能": 0.5, "变身卡": 0.5, "宝石": 0.5, "消耗品": 0.05, "货币": 0.0, "其他": 0.2}
ATTACK_STAGES = (100_000, 500_000, 2_000_000, 8_000_000, 10_000_000, 30_000_000, 100_000_000)
NORMAL_BANDS = ((1, 39, 0.001, 0.0), (40, 59, 0.003, 0.0002), (60, 79, 0.005, 0.0005), (80, 99, 0.008, 0.001), (100, 119, 0.010, 0.0015), (120, 139, 0.015, 0.002),
                (140, 159, 0.020, 0.003), (160, 179, 0.025, 0.004), (180, 189, 0.030, 0.005), (190, 200, 0.040, 0.008))
BAND_SYSTEMS = {0: {"装备", "消耗品", "写轮眼"}, 1: {"装备", "写轮眼", "技能"}, 2: {"写轮眼", "装备", "通灵"}, 3: {"写轮眼", "装备", "通灵", "仙术"}, 4: {"写轮眼", "装备", "轮回眼", "通灵"},
                5: {"轮回眼", "装备", "通灵", "尾兽"}, 6: {"轮回眼", "尾兽", "装备", "仙术"}, 7: {"轮回眼", "尾兽", "仙术", "装备"}, 8: {"尾兽", "轮回眼", "仙术", "装备"}, 9: {"尾兽", "轮回眼", "装备", "仙术", "通灵"}}
REFERENCE = {11010014: "纲手礼包", 11010002: "风影礼包", 11010007: "风影礼包（珍）", 11010101: "水影礼包", 11010100: "融魂礼包", 11010091: "尾兽残魂宝箱", 11010077: "精炼礼包"}
EVENT_WORDS = ("媒体", "测试", "07073", "265G", "360", "游戏谷", "骏网", "新浪", "多玩", "YY", "Ninja", "Exvlusive", "新手", "首充", "回归", "合服", "公测", "周年", "千服", "特权", "中秋", "国庆", "新春", "新年", "七夕", "耶诞",
               "元旦", "春分", "龙年", "寒假", "腊八", "元宵", "端午", "劳动", "樱花", "春游", "团圆", "安慰奖", "第一奖", "情人", "金秋", "深秋", "开学", "家族", "公会", "生存", "消耗", "超值抢购", "感恩", "光棍节", "限量", "限时", "羁绊礼包")
FORCED_TIER = {11010091: "S"}                                        # the brief: even one remnant soul is S
SPIRIT_IDS = tuple(range(15_022_001, 15_022_015))
SPIRIT_PER_KILL = 3.0                                               # mean of SPIRIT_DROP_COUNT_RANGE (1, 5)
CARD_RATE, NORMAL_ITEM_RATE, SPIRIT_RATE = game.NORMAL_CARD_DROP_PPM / 1e6, BM["normalItemRatePerMillion"] / 1e6, BM["spiritRatePerMillion"] / 1e6


# ---- what each system needs (readable from GameData) ---------------------------------------------------------------------------
def finite_needs() -> dict[int | str, float]:
    needs: dict[int | str, float] = {}
    needs["spirits"] = sum(float(C.cultivation_progress_requirement("XieLunYan", s)) for s in range(1, 16))
    talisman = 0.0
    for stage in range(1, 16):
        up = C.get_cultivation_stage("XieLunYan", stage).get("stageUp", {})
        talisman += float(up.get("needItemCnt", 0) or 0) * 100 / max(1, int(up.get("prob", 100) or 100))
    needs[16_000_037] = talisman
    strength = C.get_equipment_system_config("strength")
    needs[16_000_016] = sum(float(r.get("needItemCnt", 0) or 0) * 100 / max(1, int(r.get("prob", 100) or 100)) for r in strength.values() if isinstance(r, dict))
    needs[16_000_019] = sum(float(r.get("stageItemCnt", 0) or 0) * 100 / max(1, int(r.get("prob", 100) or 100)) for r in strength.values() if isinstance(r, dict))
    needs[15_028_002] = 5 * 100 / 30
    needs["potential"] = 6_200 - 5_978                                  # a pet's potential from the lowest to the highest free value
    return needs


NEEDS = finite_needs()
POTENTIAL_STEP = {15_023_001: 100, 15_023_002: 50, 15_023_003: 10, 15_023_004: 20}


def system_of(item_id: int) -> str:
    d = C.get_item_definition(item_id)
    if d is None:
        return "其他"
    n = d.name
    if item_id in SPIRIT_IDS or "写轮眼" in n:
        return "写轮眼"
    if "残魂" in n:
        return "尾兽"
    if "轮回" in n or "轮眼" in n or "融魂" in n:
        return "轮回眼"
    if any(w in n for w in ("强化灵珠", "升阶灵珠", "精炼", "幸运符", "打造", "精铁")) or d.section == "ZhuangBei":
        return "装备"
    if any(w in n for w in ("潜力", "进阶符", "祝福丹", "梦幻", "通灵", "记忆符")):
        return "通灵"
    if "精华" in n:
        return "仙术"
    if d.section in ("JiNengShu", "JiNengCanJuan") or "秘笈" in n or "秘籍" in n:
        return "技能"
    if "变身卡" in n or 1_210_000 <= item_id < 1_220_000:
        return "变身卡"
    if d.section == "BaoShi" or "勾玉" in n or "宝石" in n:
        return "宝石"
    if d.coupon_reward > 0 or d.money_reward > 0 or any(w in n for w in ("元宝", "点券", "点卷", "金币")):
        return "货币"
    if d.section in ("XiaoHao", "BuffWuPin"):
        return "消耗品"
    return "其他"


def item_points(item_id: int) -> tuple[float, bool]:
    """(value, measured): value in % of a system's finite requirement times the system weight; measured = the requirement was read from GameData."""
    system, weight = system_of(item_id), 0.0
    weight = WEIGHT[system_of(item_id)]
    if item_id in SPIRIT_IDS:
        return 100 / NEEDS["spirits"] * weight, True
    if item_id in NEEDS:
        return 100 / NEEDS[item_id] * weight, True
    if item_id in POTENTIAL_STEP:
        return 100 * POTENTIAL_STEP[item_id] / 6_200 * weight, True
    d = C.get_item_definition(item_id)
    base = {"技能": 0.5, "变身卡": 1.0, "宝石": max(0.05, d.required_level / 400) if d else 0.1, "装备": max(0.05, (d.required_level if d else 0) / 600), "通灵": 0.3, "仙术": 0.2,
            "尾兽": 1.0, "轮回眼": 0.8, "写轮眼": 0.3, "消耗品": 0.01, "其他": 0.05, "货币": 0.0}[system]
    return base * weight, False


# ---- packs, opened as the server opens them ---------------------------------------------------------------------------------------
def pack_rows(pack_id: int) -> list[tuple[int, float, float]]:
    d = C.get_item_definition(pack_id)
    groups = d.parameters.get("items") if d and isinstance(d.parameters.get("items"), dict) else {}
    kind = d.use_type.lower() if d else ""
    rows = []
    for group, entries in groups.items():
        if not isinstance(entries, dict):
            continue
        valid = [e for e in entries.values() if isinstance(e, dict) and int(e.get("id", 0) or 0) > 0]
        if kind != "libao_select":
            valid = [e for e in valid if int(e["id"]) not in game.MODELLESS_TRANSFORM_CARD_IDS]       # the server drops these when it opens a pack
        total = sum(max(0, int(e.get("weight", 0) or 0)) for e in valid)
        job = 1.0 if str(group) == "0" else 0.25
        for e in valid:
            share = (int(e.get("weight", 0) or 0) / total if total else 0.0) if kind == "libao_rand" else (1 / len(valid) if kind == "libao_select" else 1.0)
            rows.append((int(e["id"]), float(int(e.get("count", 1) or 1)), share * job))
    if not rows and d and d.contents:
        rows = [(i, float(q), 1.0) for i, q in d.contents if i not in game.MODELLESS_TRANSFORM_CARD_IDS]
    return rows


def expand(pack_id: int) -> tuple[dict[int, float], str]:
    """(expected items of one opening, loop verdict): a random pack that can give itself again is a legal re-roll (its exit probability is used); a fixed loop is an error."""
    verdict, total = "", defaultdict(float)
    stack = [(pack_id, 1.0, 0)]
    visited = 0
    while stack:
        current, weight, depth = stack.pop()
        visited += 1
        if weight < 1e-7 or visited > 60_000:
            continue
        if depth > 80:
            verdict = "固定循环（数据错误）"
            continue
        for item_id, quantity, share in pack_rows(current):
            d = C.get_item_definition(item_id)
            if d is not None and d.section == "LiBao":
                if share >= 0.9999 and item_id == current:
                    verdict = "固定自引用（数据错误）"
                    continue
                if item_id == current or (item_id == pack_id and depth > 0):
                    verdict = verdict or "随机再抽（合法）"
                stack.append((item_id, weight * share * quantity, depth + 1))
            else:
                total[item_id] += weight * share * quantity
    return dict(total), verdict


def value_by_system(contents: dict[int, float]) -> dict[str, float]:
    result: dict[str, float] = defaultdict(float)
    for item_id, count in contents.items():
        points, _ = item_points(item_id)
        result[system_of(item_id)] += points * count
    return dict(result)


def write(name: str, headers: list[str], rows: list[list]) -> None:
    with (OUT / name).open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(headers)
        writer.writerows(rows)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    pack_ids = sorted(C.shop_item_ids_by_section().get("LiBao", ()))
    graded = {}
    for pid in pack_ids:
        contents, loop = expand(pid)
        systems = value_by_system(contents)
        d = C.get_item_definition(pid)
        graded[pid] = dict(d=d, contents=contents, loop=loop, systems=systems, value=sum(systems.values()),
                           currency={i: n for i, n in contents.items() if system_of(i) == "货币"},
                           money_bag=any("金币袋" in C.get_item_definition(i).name for i in contents if C.get_item_definition(i)),
                           measured=all(item_points(i)[1] for i in contents if item_points(i)[0] > 0) if contents else False)
    anchor = graded[11010014]["value"] or 1.0

    def tier(pid: int) -> str:
        info = graded[pid]
        if "成长礼包" in info["d"].name:
            return "成长（保护）"
        if pid in FORCED_TIER:
            return FORCED_TIER[pid]
        v = info["value"]
        return "SS" if v >= 12 * anchor else "S" if v >= 4 * anchor else "A" if v >= 0.7 * anchor else "B" if v >= 0.15 * anchor else "C"

    # ---- 1-3 packs
    def reason_not_to_drop(pid: int) -> str:
        info, name = graded[pid], graded[pid]["d"].name
        if "成长礼包" in name:
            return "成长礼包：保护，不进任何掉落池"
        if info["currency"]:
            return "含元宝/点券/金币类货币：暂不进掉落池（元宝规则不动）"
        if info["d"].use_type.lower() == "libao_fufei":
            return "付费开启：不绕过原有开启限制"
        if "固定" in info["loop"] or "错误" in info["loop"]:
            return "固定循环/自引用：数据错误，需要先修"
        if any(w in name for w in EVENT_WORDS):
            return "节日/平台/新手活动礼包：不进常规掉落池，可单独审核有用的几个"
        if tier(pid) == "SS":
            return "SS 级：数值多由估计得出（装备等级折算），必须逐个人工审核后才能进稀有来源"
        if not info["contents"]:
            return "展开后没有奖励（空礼包或奖励全被过滤）"
        return ""
    write("礼包价值分级（修订）.csv", ["礼包ID", "名称", "开启方式", "等级", "系统价值（完成度%×权重）", "评级", "主要系统", "含货币", "含金币袋", "循环判断", "数值是否全部来自读出的需求", "同名礼包数", "参考礼包"],
          [[pid, g["d"].name, g["d"].use_type, g["d"].required_level, round(g["value"], 2), tier(pid), max(g["systems"], key=g["systems"].get) if g["systems"] else "", "是" if g["currency"] else "",
            "是" if g["money_bag"] else "", g["loop"], "是" if g["measured"] else "否（含估计值）", sum(1 for q in pack_ids if graded[q]["d"].name == g["d"].name), REFERENCE.get(pid, "")] for pid, g in graded.items()])
    recommended = [pid for pid in pack_ids if not reason_not_to_drop(pid) and tier(pid) in ("B", "A", "S")]
    write("推荐开放掉落的礼包清单.csv", ["礼包ID", "名称", "评级", "主要系统", "价值", "建议来源"], [[pid, graded[pid]["d"].name, tier(pid), max(graded[pid]["systems"], key=graded[pid]["systems"].get),
          round(graded[pid]["value"], 2), {"B": "普通小怪/精英怪/中低隐藏地图", "A": "高等级小怪（低概率）/精英/隐藏地图/后期 Boss", "S": "稀有隐藏地图/高阶 Boss/变异 Boss", "SS": "极稀有来源（审核后）"}[tier(pid)]] for pid in recommended])
    write("不适合进入掉落池的礼包清单.csv", ["礼包ID", "名称", "原因"], [[pid, graded[pid]["d"].name, reason_not_to_drop(pid)] for pid in pack_ids if reason_not_to_drop(pid)])
    pools = {t: [pid for pid in recommended if tier(pid) == t] for t in ("B", "A", "S", "SS")}

    # ---- 8 item -> system
    seen = sorted({i for g in graded.values() for i in g["contents"]})
    write("物品来源与养成系统对应表.csv", ["物品ID", "名称", "养成系统", "单件价值", "价值是否读出", "是否有限养成", "说明"], [
        [i, C.get_item_definition(i).name, system_of(i), round(item_points(i)[0], 5), "是" if item_points(i)[1] else "估计", "否（无限成长）" if system_of(i) in ("仙术",) or i in POTENTIAL_STEP else "是",
         C.get_item_definition(i).description[:60].replace("\n", " ")] for i in seen if C.get_item_definition(i)])

    # ---- 4 monsters by level band, 5 elites
    def band_index(level: int) -> int:
        return next(i for i, (low, high, _, _) in enumerate(NORMAL_BANDS) if low <= level <= high)

    def band_pool(tier_name: str, band: int) -> list[int]:
        fitting = [pid for pid in pools[tier_name] if (graded[pid]["systems"] and max(graded[pid]["systems"], key=graded[pid]["systems"].get) in BAND_SYSTEMS[band])]
        if tier_name == "A" and band >= 6:
            fitting.append(11010091)                                  # the only 尾兽 supply that is a pack
        return fitting or pools[tier_name]

    def pool_value(pids: list[int]) -> dict[str, float]:
        out: dict[str, float] = defaultdict(float)
        for pid in pids:
            for system, v in graded[pid]["systems"].items():
                out[system] += v / len(pids)
        return dict(out)

    write("各等级小怪掉落表.csv", ["小怪等级", "B级礼包概率", "A级礼包概率", "B池大小", "A池大小", "B池代表", "A池代表", "每只期望：B池系统价值", "每只期望：A池系统价值", "精魄", "图鉴卡", "普通道具", "说明"],
          [[f"{low}～{high}", f"{pb:.2%}", f"{pa:.2%}", len(band_pool('B', i)), len(band_pool('A', i)), "；".join(graded[p]['d'].name for p in band_pool('B', i)[:4]), "；".join(graded[p]['d'].name for p in band_pool('A', i)[:4]),
            "；".join(f"{k}{v * pb:.3f}" for k, v in sorted(pool_value(band_pool('B', i)).items(), key=lambda kv: -kv[1])[:3]), "；".join(f"{k}{v * pa:.3f}" for k, v in sorted(pool_value(band_pool('A', i)).items(), key=lambda kv: -kv[1])[:3]) if pa else "—",
            f"{SPIRIT_RATE:.0%}×1～5", f"{CARD_RATE:.0%}", f"{NORMAL_ITEM_RATE:.0%}（药/装备，后期药品只留最高档）", "初始模拟概率（你给的），未联合校准；元宝不动"] for i, (low, high, pb, pa) in enumerate(NORMAL_BANDS)])
    write("精英怪掉落表.csv", ["小怪等级", "普通物品收益倍数", "B级礼包概率", "A级礼包概率", "S级礼包概率", "额外材料（现有）", "说明"],
          [[f"{low}～{high}", "3×（范围 2～4）", f"{min(1, pb * 4):.2%}", f"{min(1, pa * 4):.2%}", "0.02%" if low >= 120 else "0%", f"材料 {BM['eliteMaterialRatePer10000'] / 100:.0f}%、卡片 {BM['eliteCardRatePer10000'] / 100:.1f}%（现有）", "概率 = 同级普通怪的 4 倍，S 级只从 120 级起；元宝倍率与词条机制不动；十拳剑碎片等专属来源保留"]
           for low, high, pb, pa in NORMAL_BANDS])

    # ---- 6 bosses
    boss_rows = []
    direction = {"水木": "新手装备、基础强化", "再不斩": "装备、技能书", "白": "基础培养材料", "君麻吕": "武器培养、精炼材料", "蝎": "装备打造、精炼礼包", "迪达拉": "宝石、强化材料", "大蛇丸": "通灵、封印、写轮眼材料",
                 "宇智波鼬": "写轮眼灵符、祝福丹", "佩恩六道": "轮回眼材料", "雷影": "装备强化、精炼礼包", "水影": "水影礼包", "土影": "高阶装备、打造石", "纲手": "纲手礼包、综合培养材料", "我爱罗": "风影礼包、风影礼包（珍）",
                 "长门": "轮回眼、稀有忍术", "初代火影": "高级装备、综合培养材料", "宇智波斑": "高阶变身卡、综合培养材料"}
    pack_of = {"纲手": 11010014, "我爱罗": 11010002, "水影": 11010101, "佩恩六道": 11010100, "雷影": 11010077}
    seen_boss = {}
    for map_id in C.map_ids:
        for m in C.get_map(map_id).monsters:
            d = C.get_monster_definition(m.template_id)
            if d and d.boss and not d.name.startswith(("【精英】", "【测试】")):
                seen_boss.setdefault(m.template_id, (d, C.get_map(map_id).name))
    for tid, (d, map_name) in sorted(seen_boss.items(), key=lambda kv: (kv[1][0].level, kv[0])):
        klass = "原版普通Boss" if d.level <= 100 else "世界Boss" if any(w in d.name for w in ("【五影】", "【四战】")) else "高阶个人Boss" if d.level >= 150 else "后期普通Boss"
        a, s, ss = {"原版普通Boss": (0.05, 0.005, 0), "后期普通Boss": (0.15, 0.03, 0.001), "高阶个人Boss": (0.25, 0.08, 0.005), "世界Boss": (0.50, 0.20, 0.02)}[klass]
        focus = next((v for k, v in direction.items() if k in d.name), "综合培养材料（按等级）")
        packs = [graded[p]["d"].name for k, p in pack_of.items() if k in d.name and p in graded]
        boss_rows.append([tid, d.name, d.level, map_name, klass, f"{a:.1%}", f"{s:.1%}", f"{ss:.1%}", focus, "；".join(packs) or "", "A、S、SS 互斥抽取：先掷 SS，再 S，再 A（一次击杀最多 1 个礼包）；另有稳定基础材料"])
    write("全部Boss专属掉落表.csv", ["BossID", "名称", "等级", "地图", "类别", "A级礼包", "S级礼包", "SS级礼包", "主要奖励方向", "指定礼包", "抽取方式"], boss_rows)

    # ---- 7 hidden maps: the three that exist, plus candidates that reuse real maps (the portal mechanic of 雪姬忍法帖 / 大蛇丸秘密基地)
    existing = [["30001", "雪姬忍法帖", "现有（本项目）", "稀有", "击杀 104010000 波之国 普通怪 3%", "强化灵珠、礼包、修炼灵符（大）、随机商城道具；掉落与经验 ×2", "116010000 起的 4 张自建地图"],
                ["MiceBoss", "大蛇丸秘密基地", "现有", "优秀", "老鼠捉迷藏 20% 开启", "老鼠 Boss 掉落", "一张地图"],
                ["10001～10009", "洞窟寻宝（9 档）", "现有", "普通→优秀", "需要钥匙道具 15030001", "怪物 / 金币 / 宝箱三类", "441000000"]]
    proposed = [("边境秘库", "装备宝藏型", "普通", "击杀 103010000 火之国边境 / 103030000 边境玄界 普通怪 5%", "精炼礼包、强化灵珠、幸运符", "103030000", 26),
                ("波之国暗渠", "通灵型", "普通", "击杀 104040000 波之国秘林 普通怪 5%", "进阶符、记忆符、少量通灵祝福丹", "104040000", 32),
                ("音隐地牢", "写轮眼型", "优秀", "击杀 105010000 音隐边境 / 105040000 音隐南门 普通怪 3%", "精魄、写轮眼灵符、祝福丹", "105040000", 44),
                ("傀儡工厂地下层", "装备宝藏型", "优秀", "击杀 106040000 傀儡工厂 普通怪 3%", "精炼礼包、勾玉、宝石", "106040000", 54),
                ("蛇窟深处", "通灵型", "优秀", "击杀 108010000 大蛇丸基地 / 108030000 毒蛇巢穴 普通怪 3%", "进阶符、通灵祝福丹、仙术精华", "108030000", 78),
                ("晓之密室", "写轮眼型", "稀有", "击杀 110010000 晓组织基地 / 110040000 残缺之境 普通怪 2%", "写轮眼灵符礼包、精魄、祝福丹", "110040000", 94),
                ("轮回之间", "轮回眼型", "稀有", "击杀 109040000 伊邪那岐之谷 / 110030000 晓组织地窟 普通怪 2%", "轮回秘笈福袋、融魂礼包", "109040000", 84),
                ("雾隐宝库", "综合礼包型", "稀有", "击杀 112050000 雾隐村 普通怪 1.5%", "水影礼包、精炼礼包", "112050000", 121),
                ("岩隐秘库", "装备宝藏型", "稀有", "击杀 113040000 土影之殿 / 113030000 砂岩峡谷 普通怪 1.5%", "精炼礼包、强化灵珠、勾玉", "113030000", 128),
                ("尾兽祭坛", "尾兽型", "极品", "击杀 115140000 十尾之森 普通怪 1%", "尾兽残魂宝箱（唯一的尾兽礼包来源）", "115140000", 170),
                ("神树秘境", "综合礼包型", "极品", "击杀 115090000 神树之根 / 115430000 神树大殿 普通怪 1%", "纲手礼包、风影礼包、融魂礼包", "115090000", 170),
                ("六道遗迹", "极品宝藏型", "珍藏", "击杀 115420000 无限月读之梦 普通怪 0.5%", "审核后的 S 级礼包（千颗强化灵珠包、沉船宝藏等）、珍稀变身卡", "115420000", 170)]
    grade = {"普通": (1.2, 0.03, 0.005, 0.0), "优秀": (1.75, 0.05, 0.01, 0.001), "稀有": (2.5, 0.08, 0.03, 0.003), "极品": (4.0, 0.10, 0.05, 0.01), "珍藏": (6.5, 0.15, 0.08, 0.02)}
    VISIT_KILLS = 150                                              # ESTIMATE: kills in one stay, not read from the game
    rows7 = [[e[0], e[1], e[2], e[3], e[4], e[5], "—", "—", "—", "—", "—", "—", e[6], "现有"] for e in existing]
    for number, (name, kind, value, entry, resources, map_id, level) in enumerate(proposed, 1):
        multiple, pb, pa, ps = grade[value]
        rows7.append([f"新{number}", name, kind, value, entry, resources, f"{multiple}×", f"{pb:.1%}", f"{pa:.1%}", f"{ps:.1%}",
                      f"B {pb * VISIT_KILLS:.1f} / A {pa * VISIT_KILLS:.1f} / S {ps * VISIT_KILLS:.2f}",
                      f"B {pb * VISIT_KILLS / 10:.2f} / A {pa * VISIT_KILLS / 10:.2f} / S {ps * VISIT_KILLS / 10:.3f}", f"{map_id}（约 {level} 级）", "候选新增：只加配置，不加玩法"])
    write("隐藏地图掉落及价值评级.csv", ["编号", "名称", "类型", "价值评级", "进入方式", "资源方向", "普通物品收益倍率（不含元宝）", "B级礼包/击杀", "A级礼包/击杀", "S级礼包/击杀",
                                       f"按你给的概率，每次停留（估计 {VISIT_KILLS} 击杀）期望礼包数", "建议校准（概率÷10）后每次期望", "地图（沿用现有）", "备注"], rows7)

    # ---- 9 map hourly resources
    rows9 = []
    needs_spirit = NEEDS["spirits"]
    for map_id in C.map_ids:
        game_map = C.get_map(map_id)
        monsters = [(m, C.get_monster_definition(m.template_id)) for m in game_map.monsters]
        monsters = [(m, d) for m, d in monsters if d and not d.boss]
        if len(monsters) < 5 or map_id > 199_999_999:
            continue
        level = int(statistics.median(d.level for _, d in monsters))
        hp, defence = statistics.median(d.max_hp for _, d in monsters), statistics.median(d.defence for _, d in monsters)
        band = band_index(max(1, min(200, level)))
        pb, pa = NORMAL_BANDS[band][2], NORMAL_BANDS[band][3]
        pool_b, pool_a = pool_value(band_pool("B", band)), pool_value(band_pool("A", band))
        for attack in ATTACK_STAGES:
            seconds = hp / max(1.0, model.hit(attack, defence) * ROT)
            kills = 3600 / (seconds + 2.0)
            systems: dict[str, float] = defaultdict(float)
            for system in set(pool_b) | set(pool_a):
                systems[system] += kills * (pb * pool_b.get(system, 0) + pa * pool_a.get(system, 0))
            systems["写轮眼"] += kills * SPIRIT_RATE * SPIRIT_PER_KILL * 100 / needs_spirit * WEIGHT["写轮眼"]
            yuanbao = kills * game.MONSTER_YUANBAO_CHANCE_PER_10K / 10_000 * ((level - 1) // game.MONSTER_YUANBAO_LEVEL_STEP * game.MONSTER_YUANBAO_STEP + 0.5 * game.MONSTER_YUANBAO_STEP + 1)
            rows9.append([map_id, game_map.name, level, len(monsters), attack, round(seconds, 2), round(kills), round(kills * 0.02, 1), 0, round(kills * 6 * level), round(yuanbao),
                          round(kills * SPIRIT_RATE * SPIRIT_PER_KILL), round(kills * CARD_RATE), round(kills * pb, 2), round(kills * pa, 3), *(round(systems.get(s, 0), 3) for s in ("写轮眼", "轮回眼", "尾兽", "装备", "仙术", "通灵"))])
    write("各地图每小时资源收益.csv", ["地图ID", "地图", "怪物等级(中位)", "怪数量", "玩家攻击", "击杀一只秒", "每小时击杀", "每小时精英击杀（估计 2%）", "每小时Boss击杀", "每小时金币", "每小时元宝（仅统计）", "每小时精魄",
                                        "每小时图鉴卡", "每小时B级礼包", "每小时A级礼包", "写轮眼 完成度%/h", "轮回眼 %/h", "尾兽 %/h", "装备 %/h", "仙术 %/h", "通灵 %/h"], rows9)

    # ---- 10 time to finish
    best: dict[tuple[str, int], float] = defaultdict(float)
    for r in rows9:
        for index, system in enumerate(("写轮眼", "轮回眼", "尾兽", "装备", "仙术", "通灵")):
            best[(system, r[4])] = max(best[(system, r[4])], r[15 + index])
    rows10 = []
    for system in ("写轮眼", "轮回眼", "尾兽", "装备", "仙术", "通灵"):
        for attack in ATTACK_STAGES:
            rate = best[(system, attack)]
            rows10.append([system, attack, round(rate, 3), round(100 / rate, 1) if rate > 0.001 else "来源不足", "写轮眼：精魄需求读自 GameData（含 3000 的末阶）" if system == "写轮眼" else "装备：强化灵珠/升阶灵珠/精炼锤需求读自 EquipSystem.strength" if system == "装备" else
                           "通灵：按潜力符 6200 点估算" if system == "通灵" else "该系统的材料需求未读出，本行只表示‘材料供应速度’，不是培养时间"])
    write("各养成系统材料需求及预计培养时间.csv", ["系统", "玩家攻击", "最佳地图每小时完成度%", "预计完成小时（100%÷速度）", "依据"], rows10)

    # ---- 11 infinite growth (pets and 仙术)
    rows11 = []
    c_pet = 0.0
    slope = max(0.0, game.FakeFlashSession._pet_attack_curve(6_201, 180) - game.FakeFlashSession._pet_attack_curve(6_200, 180))
    n_tail, exponent = game.FakeFlashSession.PET_TAIL_N, game.FakeFlashSession.PET_TAIL_EXPONENT
    for hours_with_potential in (10, 100, 1000, 10000):
        potential_points = hours_with_potential * 100          # an assumed 1 通灵潜力符 (+100) per hour of dedicated farming
        pet_gain = slope * n_tail / exponent * ((1 + potential_points / n_tail) ** exponent - 1)
        rows11.append(["宠物潜力（每小时 1 张 +100 符的假设）", hours_with_potential, round(pet_gain), round((pet_gain) / (potential_points) if potential_points else 0, 3), "单属性攻击增量（单只，未乘预算系数）；每点收益随总量下降"])
    for hours_with_essence in (10, 100, 1000, 10000):
        refinements = hours_with_essence * 5                    # an assumed 500,000 essence (one 终极精华露) per hour = 5 refinements
        rows11.append(["仙术精进（每小时 1 个终极精华露的假设）", hours_with_essence, refinements * 100, 100, "攻击增量 = 精进次数×100；固定收益，每单位材料恒定，不递减（需要靠材料获取速度递减来控制）"])
    write("无限成长资源收益模拟.csv", ["系统", "累计投入小时", "累计增量", "平均每点材料收益", "说明"], rows11)
    print("packs", len(pack_ids), {t: len(pools[t]) for t in pools}, "unsuitable", sum(1 for pid in pack_ids if reason_not_to_drop(pid)), "map rows", len(rows9), "anchor", round(anchor, 2))
    for pid, name in REFERENCE.items():
        print(pid, name, round(graded[pid]["value"], 2), tier(pid), graded[pid]["loop"])
    loops = {pid: graded[pid]["loop"] for pid in pack_ids if graded[pid]["loop"]}
    print("loops", loops)
    counts = defaultdict(int)
    for pid in pack_ids:
        counts[tier(pid)] += 1
    print(dict(counts))


if __name__ == "__main__":
    main()
