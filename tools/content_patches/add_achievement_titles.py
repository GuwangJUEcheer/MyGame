"""Give every one of the 72 new ChengJiu nodes its own 称号 (the 107 old nodes that carry one already show in the same list).

Nodes 1:13, 1:14 and 2:40 already have theirs. Titles are unique across all 200 nodes (the client de-duplicates the title list by text).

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
MARKER = "achievement-titles-v1"
TITLES = {
    (1, 8): "勤勉忍者", (1, 9): "废寝忘食", (1, 10): "不眠忍者", (1, 11): "初出茅庐", (1, 12): "忍界常客",
    (2, 36): "初窥门径", (2, 37): "四海为家", (2, 38): "行者无疆", (2, 39): "万里行者",
    (2, 41): "集卡新秀", (2, 42): "卡片入门", (2, 43): "集卡达人", (2, 44): "集卡大师", (2, 45): "卡片全收集",
    (2, 46): "家财万贯", (2, 47): "百炼学徒", (2, 48): "百炼勇士", (2, 49): "百炼中坚", (2, 50): "百炼高手", (2, 51): "百炼之王",
    (3, 30): "忍界新锐", (3, 31): "忍界精英", (3, 32): "忍界中坚", (3, 33): "忍界豪杰", (3, 34): "忍界宗师", (3, 35): "忍界传说", (3, 36): "忍界神话", (3, 37): "登峰造极",
    (3, 38): "里八门", (3, 39): "魂八门", (3, 40): "印八门", (3, 41): "仙八门",
    (3, 42): "须佐之主", (3, 43): "瞳术大成", (3, 44): "修罗之眼", (3, 45): "轮回之主",
    (3, 46): "忍术初成", (3, 47): "忍术万象",
    (4, 27): "百二披挂", (4, 28): "百三披挂", (4, 29): "百四披挂", (4, 30): "百五披挂", (4, 31): "百六披挂", (4, 32): "百八披挂",
    (4, 33): "整装待发", (4, 34): "全副武装",
    (4, 35): "十五星耀", (4, 36): "二十星辉", (4, 37): "星河铸者",
    (4, 38): "虫师学徒", (4, 39): "虫师高手", (4, 40): "虫师宗师",
    (4, 41): "兽缘初结", (4, 42): "兽缘深厚", (4, 43): "兽缘无双", (4, 44): "兽缘巅峰",
    (4, 45): "通灵收藏家", (4, 46): "通灵牧场主", (4, 47): "通灵满栏",
    (5, 32): "决斗高手", (5, 33): "擂台之星", (5, 34): "战场老兵",
    (5, 35): "Boss猎手", (5, 36): "Boss杀手", (5, 37): "Boss终结者",
    (5, 38): "塔下新人", (5, 39): "塔中勇者", (5, 40): "塔上强者", (5, 41): "塔顶之人",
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
        for key, value in fields(tab).items() if key.startswith("node")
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
                if fields(node)["title"]:
                    raise ValueError(f"{tab_number}:{index} already has a title")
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
    changed_nodes = 0
    for tab_number in range(1, 6):
        old_tab, new_tab = (unpack(fields(root["ChengJiu"])[f"Tab{tab_number}"]) for root in (old_root, new_root))
        for key in node_keys(old_tab):
            old_node, new_node = plain(read_node(fields(old_tab)[key])), plain(read_node(fields(new_tab)[key]))
            differing = {field for field in old_node if old_node[field] != new_node[field]}
            if differing:
                changed_nodes += 1
                if differing != {"title"} or (tab_number, int(key[4:])) not in TITLES:
                    problems.append(f"Tab{tab_number}.{key}: unexpected change {sorted(differing)}")
    if changed_nodes != len(TITLES):
        problems.append(f"{changed_nodes} nodes changed, expected {len(TITLES)}")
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
