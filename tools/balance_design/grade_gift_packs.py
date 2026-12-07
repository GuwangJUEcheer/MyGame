#!/usr/bin/env python3
"""Reads all gift packs, expands nested packs, and writes docs/掉落池与礼包整理/礼包价值分级.csv and 礼包价值分级.md. Read-only.

The score is a rough count of "growth value points" of what a pack really gives (its expected contents with nested packs opened), by the kind of each item: this is a heuristic
for ordering the packs, NOT a measured training cost. The tiers are cut relative to the packs the brief names as references.
"""
from __future__ import annotations

import csv
import sys
from collections import defaultdict
from pathlib import Path

TOOLS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOLS))
import fake_flash_server as game  # noqa: E402

C = game.GAME_DATA_CATALOG
OUT = TOOLS.parent / "docs" / "掉落池与礼包整理"
PACK_SECTION = "LiBao"
KINDS = {"libao": "固定", "libao_fufei": "付费固定", "libao_rand": "随机", "libao_select": "自选"}
REFERENCES = {11010014: "纲手礼包", 11010002: "风影礼包", 11010007: "风影礼包（珍）", 11010101: "水影礼包", 11010100: "融魂礼包", 11010091: "尾兽残魂宝箱", 11010077: "精炼礼包"}
CURRENCY_WORDS = ("元宝", "点券", "点卷", "金币袋", "金币")
GROWTH_KEYWORDS = (("残魂", 30), ("精魄", 25), ("灵符", 25), ("灵珠", 20), ("精炼锤", 40), ("潜力", 25), ("勾玉", 20), ("残卷", 30), ("秘籍", 30), ("秘笈", 30), ("进阶符", 20), ("幸运符", 12), ("千纸鹤", 6),
                   ("记忆符", 12), ("培养", 15), ("经验符", 10), ("宝石", 8), ("卡", 25))
BASE_VALUE = {"XiaoHao": 1, "BuffWuPin": 3, "JiNengShu": 25, "JiNengCanJuan": 30, "CaiLiao": 4, "FuZhuWuPin": 6, "TeShuWuPin": 10, "RenWuWuPin": 0, "BaoShi": 8, "ZhuangBei": 4,
              "ShenQi": 80, "LingQi": 80, "HunJie": 5, "RenJu": 10}


def item_value(item_id: int) -> float:
    d = C.get_item_definition(item_id)
    if d is None:
        return 0.0
    value = float(BASE_VALUE.get(d.section, 2))
    for word, points in GROWTH_KEYWORDS:
        if word in d.name:
            value = max(value, float(points))
    if d.section == "ZhuangBei":
        value = max(value, d.required_level / 20)
    if d.section == "BaoShi":
        value = max(value, d.required_level / 5)
    return value


def is_currency(item_id: int) -> bool:
    d = C.get_item_definition(item_id)
    return d is not None and (d.coupon_reward > 0 or d.money_reward > 0 or any(w in d.name for w in CURRENCY_WORDS))


def rows_of(pack_id: int) -> list[tuple[int, float, float, str]]:
    """(item id, quantity, probability weight share of ONE opening, group) with the job groups averaged over the four jobs."""
    d = C.get_item_definition(pack_id)
    groups = d.parameters.get("items") if d and isinstance(d.parameters.get("items"), dict) else {}
    kind = d.use_type.lower() if d else ""
    result = []
    for group, entries in groups.items():
        if not isinstance(entries, dict):
            continue
        valid = [e for e in entries.values() if isinstance(e, dict) and int(e.get("id", 0) or 0) > 0]
        total_weight = sum(max(0, int(e.get("weight", 0) or 0)) for e in valid)
        job_share = 1.0 if str(group) == "0" else 0.25                      # a job's own rows count for a quarter of the players
        for e in valid:
            quantity = float(int(e.get("count", 1) or 1))
            if kind == "libao_rand":
                share = (int(e.get("weight", 0) or 0) / total_weight) if total_weight else 0.0
            elif kind == "libao_select":
                share = 1.0 / len(valid)                                  # one chosen: the mean of the choices
            else:
                share = 1.0
            result.append((int(e["id"]), quantity, share * job_share, str(group)))
    if not result and d and d.contents:
        result = [(i, float(q), 1.0, "0") for i, q in d.contents]
    return result


def expand(pack_id: int, stack: tuple[int, ...] = (), memo: dict | None = None, cycles: set | None = None) -> dict[int, float]:
    """Expected number of every non-pack item one opening gives, with nested packs opened (a cycle is cut and recorded)."""
    memo = {} if memo is None else memo
    cycles = set() if cycles is None else cycles
    if pack_id in memo:
        return memo[pack_id]
    if pack_id in stack:
        cycles.add(tuple(stack[stack.index(pack_id):] + (pack_id,)))
        return {}
    total: dict[int, float] = defaultdict(float)
    for item_id, quantity, share, _ in rows_of(pack_id):
        d = C.get_item_definition(item_id)
        if d is not None and d.section == PACK_SECTION:
            for inner, amount in expand(item_id, stack + (pack_id,), memo, cycles).items():
                total[inner] += amount * quantity * share
        else:
            total[item_id] += quantity * share
    memo[pack_id] = dict(total)
    return memo[pack_id]


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    pack_ids = sorted(C.shop_item_ids_by_section().get(PACK_SECTION, ()))
    memo: dict = {}
    cycles: set = set()
    info = {}
    for pack_id in pack_ids:
        contents = expand(pack_id, (), memo, cycles)
        d = C.get_item_definition(pack_id)
        score = sum(item_value(i) * n for i, n in contents.items())
        currency = {i: n for i, n in contents.items() if is_currency(i)}
        nested = sorted({i for i, _, _, _ in rows_of(pack_id) if C.get_item_definition(i) and C.get_item_definition(i).section == PACK_SECTION})
        modelless = sorted(i for i in contents if i in game.MODELLESS_TRANSFORM_CARD_IDS)
        info[pack_id] = dict(d=d, contents=contents, score=score, currency=currency, nested=nested, modelless=modelless)
    reference_scores = {pid: info[pid]["score"] for pid in REFERENCES if pid in info}
    anchor = reference_scores.get(11010014) or 1.0
    thresholds = (("SS", 8 * anchor), ("S", 3 * anchor), ("A", 1.0 * anchor), ("B", 0.2 * anchor), ("C", 0.0))

    def tier(score: float, pack_name: str = "") -> str:
        if "成长礼包" in pack_name:
            return "成长（保护）"                      # the level-growth chain: not a drop, not graded
        return next(label for label, limit in thresholds if score >= limit)

    id_of_name = defaultdict(list)
    for pid in pack_ids:
        id_of_name[info[pid]["d"].name].append(pid)
    with (OUT / "礼包价值分级.csv").open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["礼包ID", "名称", "开启方式", "需要等级", "价值分", "建议评级", "含货币（元宝/点券/金币等）", "嵌套礼包数", "含无模型变身卡（服务端会过滤）", "同名礼包数", "展开后期望内容（前 10 项）", "是否参考礼包"])
        for pid in pack_ids:
            p = info[pid]
            top = sorted(p["contents"].items(), key=lambda kv: -item_value(kv[0]) * kv[1])[:10]
            writer.writerow([pid, p["d"].name, KINDS.get(p["d"].use_type.lower(), p["d"].use_type), p["d"].required_level, round(p["score"], 1), tier(p["score"], p["d"].name),
                             "；".join(f"{C.get_item_definition(i).name}×{n:g}" for i, n in p["currency"].items()) or "", len(p["nested"]),
                             "；".join(str(i) for i in p["modelless"]), len(id_of_name[p["d"].name]),
                             "；".join(f"{C.get_item_definition(i).name}×{n:.3g}" for i, n in top), REFERENCES.get(pid, "")])
    counts = defaultdict(int)
    for pid in pack_ids:
        counts[tier(info[pid]["score"], info[pid]["d"].name)] += 1
    with_currency = [pid for pid in pack_ids if info[pid]["currency"]]
    same_name = {n: ids for n, ids in id_of_name.items() if len(ids) > 1}
    md = ["# 礼包价值分级（初稿，只读）\n",
          "配套逐个明细：`礼包价值分级.csv`（652 个礼包，含递归展开后的期望内容、评级、货币标记）。\n",
          "**价值分是启发式的**：按展开后每件物品的种类（精魄、灵符、灵珠、潜力符、勾玉、残卷、技能书、宝石、变身卡、装备、药品等）给固定分数再按期望数量相加，只用来给礼包排序，**不是真实培养成本**。评级的刻度取“纲手礼包”的分数为 A 级线：B ≥ 0.2 倍，A ≥ 1 倍，S ≥ 3 倍，SS ≥ 8 倍。\n",
          "## 参考礼包（你点名的）\n", "| 礼包 | ID | 开启方式 | 价值分 | 评级 | 含货币 | 嵌套礼包 |\n|---|---|---|---|---|---|---|\n" +
          "\n".join(f"| {name} | {pid} | {KINDS.get(info[pid]['d'].use_type.lower(), info[pid]['d'].use_type)} | {info[pid]['score']:.0f} | {tier(info[pid]['score'], info[pid]['d'].name)} | {'是' if info[pid]['currency'] else ''} | {len(info[pid]['nested'])} |"
                    for pid, name in REFERENCES.items() if pid in info),
          "\n## 全部礼包的分布\n", "| 评级 | 数量 |\n|---|---|\n" + "\n".join(f"| {label} | {counts[label]} |" for label, _ in thresholds),
          f"\n- 含货币（元宝、点券、金币袋等）的礼包：**{len(with_currency)}** 个，这些按你的要求不进任何掉落池（元宝逻辑不动，也不通过礼包间接增加元宝）；\n"
          f"- 嵌套礼包：{sum(1 for pid in pack_ids if info[pid]['nested'])} 个礼包里含别的礼包；循环引用：{len(cycles)} 处{'（已在展开时截断）' if cycles else '（没有）'}；\n"
          f"- 含服务端会过滤掉的“无模型变身卡”的礼包：{sum(1 for pid in pack_ids if info[pid]['modelless'])} 个；\n"
          f"- 同名但不同 ID 的礼包：{len(same_name)} 组，共 {sum(len(v) for v in same_name.values())} 个（名字相同不代表内容相同，CSV 里“同名礼包数”可以筛）；\n"
          "- 成长礼包（5～100 级）及其串联领取链按你的要求**不进任何掉落池，也不改**。\n"]
    if cycles:
        md.append("\n循环引用：\n" + "\n".join("- " + " → ".join(str(i) for i in cycle) for cycle in sorted(cycles)) + "\n")
    (OUT / "礼包价值分级.md").write_text("\n".join(md), encoding="utf-8")
    print({label: counts[label] for label, _ in thresholds}, "currency", len(with_currency), "cycles", len(cycles), "anchor", round(anchor))
    for pid, name in REFERENCES.items():
        if pid in info:
            print(pid, name, round(info[pid]["score"]), tier(info[pid]["score"]), bool(info[pid]["currency"]))


if __name__ == "__main__":
    main()
