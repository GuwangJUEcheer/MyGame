"""Give every one of the 72 new ChengJiu nodes its own 称号 (the 107 old nodes that carry one already show in the same list).

Naruto-flavoured names; they replace the first batch of titles on these nodes. They are unique among themselves and do not repeat any title of the 128 original nodes (the client de-duplicates the title list by text).

python add_achievement_titles.py                    validate in memory
python add_achievement_titles.py --copy-to DIR      also write a local copy and read it back
python add_achievement_titles.py --apply            write the live files (a backup must exist)
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import build_fire_temple_gameplay as story  # noqa: E402
from add_achievements_to_200 import node_keys, plain, read_node  # noqa: E402
from patch_tsuchikage_model import fields, put, unpack  # noqa: E402

LIVE = story.LIVE
MARKER = "achievement-titles-v3"
TITLES = {
    (1, 8): "勤勉下忍", (1, 9): "夜战中忍", (1, 10): "不眠上忍", (1, 11): "木叶新芽", (1, 12): "木叶忍者", (1, 13): "木叶的火", (1, 14): "火之意志",
    (2, 36): "云游忍者", (2, 37): "自来也游记", (2, 38): "忍界行者", (2, 39): "忍界漫游者", (2, 40): "踏遍五大国",
    (2, 41): "情报收集者", (2, 42): "情报班精英", (2, 43): "情报大师", (2, 44): "万象图鉴", (2, 45): "忍界百科",
    (2, 46): "大名级富豪",
    (2, 47): "学校毕业", (2, 48): "下忍选拔", (2, 49): "中忍合格", (2, 50): "上忍之资", (2, 51): "五影候选",
    (3, 30): "精英上忍", (3, 31): "暗部精锐", (3, 32): "暗部队长", (3, 33): "影级候选", (3, 34): "影之器", (3, 35): "忍界英雄", (3, 36): "忍界之神", (3, 37): "忍者之神",
    (3, 38): "八门遁甲", (3, 39): "青春爆发", (3, 40): "苍蓝猛兽", (3, 41): "苍红猛兽",
    (3, 42): "须佐之男", (3, 43): "三大瞳术之主", (3, 44): "修罗道", (3, 45): "六道仙人",
    (3, 46): "模仿忍者", (3, 47): "千技忍者",
    (4, 27): "苦无达人", (4, 28): "手里剑名手", (4, 29): "忍刀七人众", (4, 30): "雷神之剑", (4, 31): "神器继承者", (4, 32): "六道神器",
    (4, 33): "忍具大师", (4, 34): "六道之铠",
    (4, 35): "忍具工匠", (4, 36): "忍具名匠", (4, 37): "忍具之神",
    (4, 38): "油女见习", (4, 39): "寄坏虫使", (4, 40): "油女宗家",
    (4, 41): "口寄见习", (4, 42): "口寄之术", (4, 43): "仙人通灵", (4, 44): "妙木山伙伴",
    (4, 45): "犬冢一族", (4, 46): "忍兽之里", (4, 47): "通灵兽伙伴",
    (5, 32): "宿命对决", (5, 33): "中忍考试优胜", (5, 34): "忍界大战英雄",
    (5, 35): "尾兽猎手", (5, 36): "晓之克星", (5, 37): "十尾终结者",
    (5, 38): "森林生还者", (5, 39): "中忍试炼者", (5, 40): "月读之阶", (5, 41): "无限月读",
}


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    root = story.amf.Parser(raw).value()
    chengjiu = fields(root)["ChengJiu"]
    pending = dict(TITLES)
    old_titles = {
        fields(read_node(value))["title"]
        for tab_number in range(1, 6)
        for tab in [unpack(fields(chengjiu)[f"Tab{tab_number}"])]
        for key, value in fields(tab).items()
        if key.startswith("node") and (tab_number, int(key[4:])) not in TITLES
    }
    clash = sorted(set(TITLES.values()) & old_titles)
    if clash or len(set(TITLES.values())) != len(TITLES):
        raise ValueError(f"new titles must be unique and unused: {clash}")
    for tab_number in range(1, 6):
        tab = unpack(fields(chengjiu)[f"Tab{tab_number}"])
        for key in sorted(node_keys(tab), key=lambda value: int(value[4:])):
            node = read_node(fields(tab)[key])
            index = int(key[4:])
            if (tab_number, index) in pending:
                put(node, "title", pending.pop((tab_number, index)))
        put(chengjiu, f"Tab{tab_number}", story.pack(tab))
    if pending:
        raise ValueError(f"nodes not found: {sorted(pending)}")
    data = story.amf.write(root)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result


def read_back_problems(directory: Path, before: bytes) -> list[str]:
    """Only the title field of the nodes in TITLES differs; every other node and section is unchanged."""
    problems = []
    data = (directory / "dat/GameData.dat").read_bytes()
    manifest = json.loads((directory / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
    if hashlib.sha256(data).hexdigest() != manifest["runtimeGameDataSha256"]:
        problems.append("GameData sha256 differs from the manifest")
    old_root, new_root = fields(story.amf.Parser(before).value()), fields(story.amf.Parser(data).value())
    for section in old_root:
        if section != "ChengJiu" and plain(old_root[section]) != plain(new_root[section]):
            problems.append(f"section {section} changed")
    for tab_number in range(1, 6):
        old_tab, new_tab = (unpack(fields(root["ChengJiu"])[f"Tab{tab_number}"]) for root in (old_root, new_root))
        for key in node_keys(old_tab):
            old_node, new_node = plain(read_node(fields(old_tab)[key])), plain(read_node(fields(new_tab)[key]))
            differing = {field for field in old_node if old_node[field] != new_node[field]}
            if differing:
                if differing != {"title"} or (tab_number, int(key[4:])) not in TITLES:
                    problems.append(f"Tab{tab_number}.{key}: unexpected change {sorted(differing)}")
    for (tab_number, index), title in TITLES.items():
        new_tab = unpack(fields(new_root["ChengJiu"])[f"Tab{tab_number}"])
        if fields(read_node(fields(new_tab)[f"node{index}"]))["title"] != title:
            problems.append(f"{tab_number}:{index} does not carry {title!r}")
    return problems


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--copy-to", type=Path)
    parser.add_argument("--apply", action="store_true")
    arguments = parser.parse_args()
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    raw = (LIVE / "dat/GameData.dat").read_bytes()
    data, manifest = patch(raw, json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"])
    if arguments.copy_to:
        target = arguments.copy_to
        (target / "dat").mkdir(parents=True, exist_ok=True)
        (target / "dat/GameData.dat").write_bytes(data)
        (target / "nya211-gamedata-authority.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        problems = read_back_problems(target, raw)
        print("read back:", "no problems" if not problems else "\n  " + "\n  ".join(problems))
    if arguments.apply:
        (LIVE / "dat/GameData.dat").write_bytes(data)
        manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print("applied")
    elif not arguments.copy_to:
        print("validated; use --copy-to DIR for a local copy or --apply to write")


if __name__ == "__main__":
    main()
