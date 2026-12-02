#!/usr/bin/env python3
"""Writes docs/掉落池与礼包总览.md, 礼包一览.csv and 物品用途表.csv from the live GameData and the server's own drop rules. Read-only."""
from __future__ import annotations

import csv
import json
import sys
from collections import defaultdict
from pathlib import Path

TOOLS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOLS))
import fake_flash_server as game  # noqa: E402

DOCS = TOOLS.parent / "docs"
C = game.GAME_DATA_CATALOG
SECTION_NAME = {"XiaoHao": "消耗品", "BuffWuPin": "Buff 道具", "JiNengShu": "技能书", "JiNengCanJuan": "技能残卷", "LiBao": "礼包", "CaiLiao": "材料", "FuZhuWuPin": "辅助物品",
                "TeShuWuPin": "特殊物品", "RenWuWuPin": "任务物品", "BaoShi": "宝石", "ZhuangBei": "装备", "ShenQi": "神器", "LingQi": "灵器", "HunJie": "婚戒", "RenJu": "忍具"}
PACK_KIND = {"libao": "固定（全部给）", "libao_fufei": "付费固定", "libao_rand": "随机（按权重抽一件）", "libao_select": "自选（选一件）"}
JOB_NAME = {"0": "通用", "100": "职业100", "200": "职业200", "300": "职业300", "400": "职业400"}


def name(item_id: int) -> str:
    definition = C.get_item_definition(item_id)
    return definition.name if definition else f"物品{item_id}"


def table(headers, rows) -> str:
    return "| " + " | ".join(headers) + " |\n|" + "---|" * len(headers) + "\n" + "\n".join("| " + " | ".join(str(c) for c in row) + " |" for row in rows) + "\n"


def names(ids, limit=12) -> str:
    ids = list(ids)
    shown = "、".join(name(i) for i in ids[:limit])
    return shown + (f" 等 {len(ids)} 种" if len(ids) > limit else f"（{len(ids)} 种）" if ids else "（无）")


def pack_rows() -> list[dict]:
    rows = []
    for item_id in sorted(C.shop_item_ids_by_section().get("LiBao", ())):
        d = C.get_item_definition(item_id)
        groups = d.parameters.get("items") if isinstance(d.parameters.get("items"), dict) else {}
        contents = {}
        for group, entries in groups.items():
            if not isinstance(entries, dict):
                continue
            total = sum(max(0, int(e.get("weight", 0) or 0)) for e in entries.values() if isinstance(e, dict))
            parts = []
            for key in sorted(entries, key=lambda k: (0, int(k)) if str(k).lstrip("-").isdigit() else (1, str(k))):
                e = entries[key]
                if not isinstance(e, dict) or int(e.get("id", 0) or 0) <= 0:
                    continue
                share = f"［{100 * int(e.get('weight', 0) or 0) / total:.1f}%］" if d.use_type.lower() == "libao_rand" and total else ""
                parts.append(f"{name(int(e['id']))}×{int(e.get('count', 1) or 1)}{share}")
            contents[JOB_NAME.get(str(group), str(group))] = "；".join(parts)
        if not contents and d.contents:
            contents["通用"] = "；".join(f"{name(i)}×{q}" for i, q in d.contents)
        rows.append(dict(id=item_id, name=d.name, kind=PACK_KIND.get(d.use_type.lower(), d.use_type), level=d.required_level, contents=contents, description=d.description))
    return rows


def pack_category(pack_name: str) -> str:
    for label, words in (("平台特权/媒体礼包", ("特权", "媒体", "合辑")), ("点券", ("点券", "点卷")), ("成长礼包（5～100 级，互相串联）", ("成长礼包",)), ("变身卡/卡片", ("卡片", "变身卡", "通灵")),
                         ("宝石/勾玉", ("宝石", "勾玉")), ("宝箱", ("宝箱",)), ("节日/促销/周环", ("节", "促销", "周环", "春", "圣诞", "中秋", "国庆")), ("宠物/忍犬/昆虫", ("忍犬", "昆虫", "宠物", "忍蛇")), ("家族", ("家族",))):
        if any(w in pack_name for w in words):
            return label
    return "其他（多为“超值 X 包”）"


def main() -> None:
    bm = C._balance_monster_drops()
    packs = pack_rows()
    # ---- every item that appears in a pack or a pool, for the purpose table
    sources: dict[int, set[str]] = defaultdict(set)
    for p in packs:
        for entries in (C.get_item_definition(p["id"]).parameters.get("items") or {}).values():
            for e in (entries.values() if isinstance(entries, dict) else ()):
                if isinstance(e, dict) and int(e.get("id", 0) or 0) > 0:
                    sources[int(e["id"])].add(f"礼包：{p['name']}")
    ordinary = {}
    for map_id in C.map_ids:
        for m in C.get_map(map_id).monsters:
            d = C.get_monster_definition(m.template_id)
            if d and not d.boss:
                ordinary[m.template_id] = d
    kinds: dict[str, set[int]] = {k: set() for k in ("spirit", "card", "food", "skill", "rouquan", "fragment")}
    for template_id, d in ordinary.items():
        for kind in kinds:
            kinds[kind].update(C.normal_rare_drop_candidates(kind, d.name, d.level, monster_template_id=template_id))
    for kind, ids in kinds.items():
        for i in ids:
            sources[i].add({"spirit": "普通怪·精魄", "card": "普通怪·图鉴卡片", "food": "普通怪·食材", "skill": "普通怪·技能书", "rouquan": "普通怪·柔拳秘籍", "fragment": "普通怪·残卷碎片"}[kind])
    levels = (10, 30, 50, 70, 90, 110, 130, 150, 170, 190)
    pool_rows = []
    for level in levels:
        for boss in (False, True):
            pools = C.drop_candidates_by_kind(level, boss)
            for kind, label in (("consumable", "消耗品（回血回蓝）"), ("equipment", "装备"), ("skill", "技能书")):
                ids = pools.get(kind, ())
                for i in ids:
                    sources[i].add(f"{'Boss' if boss else '普通怪'}通用池·{label}")
                if ids:
                    pool_rows.append([level, "Boss" if boss else "普通怪", label, len(ids), names(ids, 6)])
    special_pools = ("collection_card", "copy_boss_equipment", "event_gem_bag", "hero_gem_level1", "hero_skill_book", "boss_jade_level1", "boss_jade_chain",
                     "boss_world_skill_fragment", "boss_summon_scroll", "boss_forging_material")
    pool_summary = []
    for pool in special_pools:
        union: set[int] = set()
        for template_id in (2_100_009, 2_100_022, 2_100_098, 2_100_113, 2_100_132):
            try:
                union.update(C.special_drop_candidates(pool, template_id))
            except Exception:
                pass
        for i in union:
            sources[i].add(f"Boss 专属池·{pool}")
        pool_summary.append([pool, len(union), names(sorted(union), 8)])

    # ---- csv files
    with (DOCS / "礼包一览.csv").open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["礼包ID", "名称", "类别", "开启方式", "需要等级", "通用内容", "各职业专属内容", "说明"])
        for p in packs:
            common = p["contents"].get("通用", "")
            jobs = "｜".join(f"{k}：{v}" for k, v in p["contents"].items() if k != "通用")
            writer.writerow([p["id"], p["name"], pack_category(p["name"]), p["kind"], p["level"], common, jobs, p["description"]])
    all_items = sorted(sources)
    with (DOCS / "物品用途表.csv").open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["物品ID", "名称", "类别", "使用方式", "需要等级", "用途说明", "从哪里来（礼包/掉落池）"])
        for i in all_items:
            d = C.get_item_definition(i)
            if d is None:
                continue
            use = d.use_type or ("回复生命" if d.hp_restore else "回复查克拉" if d.mp_restore else "")
            writer.writerow([i, d.name, SECTION_NAME.get(d.section, d.section), use, d.required_level, d.description.replace("\n", " "), "；".join(sorted(sources[i]))[:300]])

    # ---- the markdown
    out = ["# 掉落池与礼包总览（2026-12-02，只读整理，按当前代码和数据）\n",
           "配套文件：**`礼包一览.csv`**（全部 %d 个礼包逐个列出：开启方式、等级、能开出什么）、**`物品用途表.csv`**（%d 种在礼包或掉落池里出现的物品：做什么用、从哪来）。\n" % (len(packs), len(all_items)),
           "> 说明：本文按**服务端代码的真实掉落流程**写，不是旧文档。上一份《礼包宠物掉落池梳理》里“卡片 0.3%”不对——代码里普通怪的图鉴卡片是固定 25%（`NORMAL_CARD_DROP_PPM`），配置里的 `cardRatePerMillion` 没有被普通怪用到。\n",
           "## 一、普通怪每次被击杀会发生什么（按代码顺序）\n"]
    out.append(table(["顺序", "项目", "概率 / 规则", "说明"], [
        ["1", "金币", "必掉；`max(10, 等级×4)` 到 ×2 随机", "Boss：等级 × 15,000 的 ±20%"],
        ["2", "元宝", f"{game.MONSTER_YUANBAO_CHANCE_PER_10K / 100:.0f}%；数量 = 随机 (档×5 … 档×5+5)，档 = (等级−1)//15", "直接进元宝，不掉在地上；精英词条怪 ×5；雪姬副本 ×2"],
        ["3", "精魄", f"**{bm.get('spiritRatePerMillion', 0) / 10_000:.0f}%**（配置 `spiritRatePerMillion`，允许范围 1%～20%；双倍活动时 ×2）；每次 1～5 个", "按怪物名字和等级选哪一级精魄（共 14 级，叛忍精魄 → 岩甲精魄）；用来升写轮眼"],
        ["4", "图鉴卡片", "**25%**（代码常量；雪姬副本 ×2）", "和精魄各自独立掷骰，一次击杀两样都可能掉"],
        ["5", "稀有书类（一次击杀只会命中其中一种）", f"柔拳秘籍 {bm.get('rouquanBookRatePerMillion', 0) / 10_000:.2f}%；技能书 {bm.get('skillBookRatePerMillion', 0) / 10_000:.2f}%；残卷碎片 {bm.get('fragmentRatePerMillion', 0) / 10_000:.2f}%；食材 {bm.get('foodMaterialRatePerMillion', 0) / 10_000:.0f}%", "按怪物名字限定可掉的具体品种（见第三节）"],
        ["6", "普通道具", f"{bm.get('normalItemRatePerMillion', 0) / 10_000:.0f}%（周五六日 10:00～20:00 双倍）", "命中后 56% 是消耗品（本等级最高档的回血回蓝药）、44% 是装备（价格大于 0 的 1,000,000～1,199,999 号装备，等级不超过怪物）"],
        ["7", "精英词条怪额外", f"材料 {bm.get('eliteMaterialRatePer10000', 0) / 100:.0f}%、卡片 {bm.get('eliteCardRatePer10000', 0) / 100:.1f}%；词条怪出现概率 ×5（`ELITE_CHANCE_MULTIPLIER`）", "词条（生命/攻击/防御/暴击/闪避/金币）各 ×倍数，经验按词条值相加"],
        ["8", "特殊掉落", f"{len(bm.get('specialDrops', {}))} 种怪各有一个 0.5% 的指定道具", "来源标记 `designed-grind-v1`，见第四节"],
    ]))
    out.append("\n**活动倍率**：周五、六、日 10:00～20:00 掉落与经验各 ×2；雪姬忍法帖副本内掉落率与经验 ×2，另有强化灵珠、礼包、修炼灵符（大）和随机商城道具；晓组织副本（地图 110010000～110030000）8% 掉八门神符；所有等级 ≥ 60 的世界 Boss 掉一张八门神符。\n")

    out.append("\n## 二、通用掉落池（普通怪与 Boss）：每个等级段里有什么\n\n每个等级取一个样本。Boss 的通用池：35% 消耗品、55% 装备、10% 技能书；普通怪只有消耗品和装备。\n\n")
    out.append(table(["怪物等级", "对象", "池", "候选数", "举例"], pool_rows))

    out.append("\n## 三、普通怪的稀有掉落：能掉的具体物品（对全部普通怪取并集）\n\n")
    labels = {"spirit": "精魄（写轮眼升级材料）", "card": "图鉴卡片（收集册）", "food": "食材（烹饪）", "skill": "技能书", "rouquan": "柔拳秘籍", "fragment": "残卷碎片"}
    out.append(table(["类别", "品种数", "物品"], [[labels[k], len(v), names(sorted(v), 14)] for k, v in kinds.items()]))

    out.append("\n## 四、Boss 与特殊掉落\n\n### 4.1 Boss 专属池（按 Boss 的等级和类型挑选合法物品）\n\n" + table(["池名", "品种数（取 5 个样本 Boss 的并集）", "物品举例"], pool_summary))
    special = bm.get("specialDrops", {})
    out.append("\n### 4.2 指定怪物的 0.5% 掉落（`specialDrops`）\n\n" + table(["怪物", "掉落", "概率"], [
        [C.get_monster_definition(int(k)).name if C.get_monster_definition(int(k)) else k, "、".join(name(int(e["itemId"])) for e in v if e.get("itemId")), "、".join(f"{e.get('prob10000', 0) / 100:.2f}%" for e in v)]
        for k, v in special.items()]))
    out.append("\n### 4.3 完全替换掉落表的怪物（`dropOverrides`，%d 个；空列表 = 不掉任何普通物品）\n\n" % len(bm.get("dropOverrides", {})) + table(["怪物", "掉落（概率万分比）"], [
        [C.get_monster_definition(int(k)).name if C.get_monster_definition(int(k)) else k,
         "（不掉普通物品）" if not v else "；".join(f"{name(int(e['itemId'])) if e.get('itemId') else '池:' + str(e.get('pool'))}×{e.get('count', 1)}（{e.get('prob10000', 0) / 100:.0f}%）" for e in v)] for k, v in bm.get("dropOverrides", {}).items()]))
    out.append("\n### 4.4 英雄副本 Boss 与宝藏 Boss\n\n- 英雄副本通用：" + "；".join(f"{('池:' + e['pool']) if e.get('pool') else name(int(e['itemId']))}×{e.get('count', 1)}（{e.get('prob10000', 0) / 100:.1f}%）" for e in bm.get("heroBossDrops", [])) +
               "\n- 英雄副本最终 Boss（鼬·痛）：" + "；".join(f"{('池:' + e['pool']) if e.get('pool') else name(int(e['itemId']))}×{e.get('count', 1)}（{e.get('prob10000', 0) / 100:.1f}%）" for e in bm.get("heroBossRewards", {}).get("5200009", {}).get("drops", [])) +
               "；另掉 8 个金币袋（每袋 10,000 金币）。\n- 宝藏洞穴 Boss：" + "；".join(f"{C.get_monster_definition(int(k)).name if C.get_monster_definition(int(k)) else k}→{('池:' + v[0]['pool']) if v[0].get('pool') else name(int(v[0]['itemId']))}" for k, v in bm.get("treasureBossDrops", {}).items()) +
               "；宝藏 Boss 经验 ×%s。\n" % bm.get("treasureBossExperienceMultiplier"))
    out.append("\n### 4.5 世界 Boss 击杀后 5% 出现的五倍变异 Boss，击杀奖励\n\n" + table(["奖励", "数量"], [
        [name(game.FakeFlashSession.MUTANT_LUNHUI_SPIRIT_BOX[0]), game.FakeFlashSession.MUTANT_LUNHUI_SPIRIT_BOX[1]], ["14 种写轮眼精魄各 1 个", 14], ["灵珠（%d 种，每种）" % len(game.FakeFlashSession.MUTANT_BEAD_ITEM_IDS), 10],
        [name(game.FakeFlashSession.MUTANT_LUCKY_CHARM[0]), game.FakeFlashSession.MUTANT_LUCKY_CHARM[1]], ["月读/天照/神罗天征残卷", 2], ["图鉴卡片", game.FakeFlashSession.MUTANT_CARD_COUNT]]))

    out.append("\n## 五、礼包一览（%d 个）\n\n逐个明细在 `礼包一览.csv`。开启方式：固定 = 全部给；随机 = 按权重抽一件（CSV 里括号是概率）；自选 = 玩家选一件；各职业有各自的专属行。\n\n" % len(packs))
    counts: dict[str, list] = defaultdict(list)
    for p in packs:
        counts[pack_category(p["name"])].append(p)
    out.append(table(["类别", "数量", "代表礼包与内容"], [[cat, len(items), "；".join(f"{p['name']}：{(next(iter(p['contents'].values()), '') or '—')[:60]}" for p in items[:2])] for cat, items in sorted(counts.items(), key=lambda kv: -len(kv[1]))]))
    kinds_count = defaultdict(int)
    for p in packs:
        kinds_count[p["kind"]] += 1
    out.append("\n开启方式统计：" + "、".join(f"{k} {v} 个" for k, v in kinds_count.items()) + "。\n")
    out.append("\n### 成长礼包链（5～100 级）\n\n" + table(["礼包", "等级", "内容"], [[p["name"], p["level"], (p["contents"].get("通用", "") or "；".join(p["contents"].values()))[:110]] for p in packs if "成长礼包" in p["name"]]))
    out.append("\n## 六、物品是做什么的\n\n`物品用途表.csv` 列出了所有在礼包或掉落池里出现的物品：类别、使用方式（回复药、技能书、礼包、变身卡等）、需要等级、游戏里的说明文字，以及它从哪个礼包或哪个池里来。按类别看：\n\n")
    by_section: dict[str, list[int]] = defaultdict(list)
    for i in all_items:
        d = C.get_item_definition(i)
        if d:
            by_section[SECTION_NAME.get(d.section, d.section)].append(i)
    out.append(table(["类别", "数量", "举例"], [[s, len(v), names(v, 6)] for s, v in sorted(by_section.items(), key=lambda kv: -len(kv[1]))]))
    (DOCS / "掉落池与礼包总览.md").write_text("\n".join(out), encoding="utf-8")
    print("packs", len(packs), "items", len(all_items), "md chars", sum(len(x) for x in out))


if __name__ == "__main__":
    main()
