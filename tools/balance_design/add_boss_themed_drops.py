#!/usr/bin/env python3
"""Adds each named Boss's own training materials and packs to the editor's specialDrops (additive rows tagged designed-boss-theme-v1; rerunning replaces them).

A Boss that is short of one material is where the player goes for it: 纲手 -> 纲手礼包, 我爱罗 -> 风影礼包, 水影 -> 水影礼包, 佩恩/长门 -> 融魂礼包 and 轮回灵符, 鼬 -> 写轮眼灵符 and 祝福丹 ...
Row = (item id, min count, max count, chance per 10000). Boss ids and items are real GameData ids.
"""
from __future__ import annotations

import json
from pathlib import Path

PROJECT = Path(__file__).resolve().parents[2] / "www" / "editor_workspace" / "project.json"
SOURCE = "designed-boss-theme-v1"
GANG_SHOU, FENG_YING, FENG_YING_ZHEN, SHUI_YING, RONG_HUN, JING_LIAN, GOU_YU_27 = 11_010_014, 11_010_002, 11_010_007, 11_010_101, 11_010_100, 11_010_077, 11_020_004
SHARINGAN_TALISMAN, RINNEGAN_TALISMAN, ADVANCE_TALISMAN = 16_000_037, 16_000_062, 16_000_012
SHARINGAN_BLESSING, PET_BLESSING_LARGE, FORGING_STONE, REFINING_HAMMER, ENHANCE_BEAD = 15_025_004, 15_010_004, 15_029_001, 15_028_002, 16_000_016

THEMES = {
    2_100_001: [(ENHANCE_BEAD, 3, 6, 6000)],                                                         # 水木: basic enhancing
    2_100_002: [(ENHANCE_BEAD, 3, 8, 6000)],                                                         # 再不斩
    2_100_003: [(ADVANCE_TALISMAN, 1, 2, 5000)],                                                     # 白: basic training
    2_100_004: [(REFINING_HAMMER, 1, 1, 800), (ENHANCE_BEAD, 5, 10, 7000)],                          # 君麻吕: weapon refining
    2_100_005: [(JING_LIAN, 1, 1, 2000), (FORGING_STONE, 1, 2, 3000)],                               # 蝎: forging
    2_100_006: [(GOU_YU_27, 1, 1, 2500), (ENHANCE_BEAD, 8, 15, 7000)],                              # 迪达拉: stones
    2_100_007: [(ADVANCE_TALISMAN, 5, 10, 8000), (PET_BLESSING_LARGE, 1, 1, 3000), (SHARINGAN_TALISMAN, 10, 20, 6000)],   # 大蛇丸
    2_100_008: [(SHARINGAN_TALISMAN, 20, 40, 9000)],                                                  # 宇智波鼬 (his one 写轮眼祝福丹 is already certain, by the world-Boss rule)
    2_100_009: [(RONG_HUN, 1, 1, 2500), (RINNEGAN_TALISMAN, 3, 6, 8000)],                           # 佩恩六道
    5_200_009: [(RONG_HUN, 1, 1, 1500), (RINNEGAN_TALISMAN, 2, 4, 6000)],
    5_200_046: [(RONG_HUN, 1, 1, 2500), (RINNEGAN_TALISMAN, 3, 6, 8000)],                           # 长门
    2_100_022: [(JING_LIAN, 1, 1, 4000), (ENHANCE_BEAD, 15, 30, 9000)],                              # 雷影
    2_100_023: [(SHUI_YING, 1, 1, 3000)],                                                            # 水影
    2_100_024: [(FORGING_STONE, 2, 4, 6000), (JING_LIAN, 1, 1, 2500)],                              # 土影
    2_100_073: [(FENG_YING, 1, 1, 3000), (FENG_YING_ZHEN, 1, 1, 800)],                              # 我爱罗
}


def main() -> None:
    project = json.loads(PROJECT.read_text(encoding="utf-8"))
    special = project["overrides"]["balance_rules"]["monster_drops"]["specialDrops"]
    for template_id in list(special):
        special[template_id] = [row for row in special[template_id] if row.get("source") != SOURCE]
    for template_id, rows in THEMES.items():
        special[str(template_id)] = special.get(str(template_id), []) + [
            {"itemId": item, "minCount": low, "maxCount": high, "prob10000": chance, "bind": False, "source": SOURCE}
            for item, low, high, chance in rows]
    project["revision"] += 1
    with PROJECT.open("w", encoding="utf-8", newline="\n") as handle:
        handle.write(json.dumps(project, ensure_ascii=False, indent=2) + "\n")
    print("revision", project["revision"], "bosses", len(THEMES))


if __name__ == "__main__":
    main()
