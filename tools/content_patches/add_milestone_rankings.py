"""Five ranking tabs (and their cloud title badges) for the progress counters the server keeps: menus 24-28 of Etc.PaiHangBang.

Badge art is Effect_PaiHangBang_26..30 (build_milestone_rank_titles.py). Run with --apply to write the live GameData (back it up first).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import dataclass

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
MARKER = "milestone-rankings-v1"


@dataclass(frozen=True)
class Ranking:
    menu_id: str
    name: str
    title: str
    value_name: str
    value_type: str
    minimum: int
    description: str

    @property
    def icon(self) -> str:
        return f"Effect_PaiHangBang_{int(self.menu_id) + 2}"


RANKINGS = (
    Ranking("24", "精魄吞噬榜", "宇智波斑", "吞噬精魄", "SPIRIT_EATEN", 100, "吞噬精魄最多的前十名玩家，获得“宇智波斑”称号。"),
    Ranking("25", "元宝消耗榜", "千两豪掷", "消耗元宝", "YUANBAO_SPENT", 10_000, "累计消耗元宝最多的前十名玩家，获得“千两豪掷”称号。"),
    Ranking("26", "击杀排行榜", "青春之忍", "击杀怪物", "MONSTER_KILLS", 3_000, "累计击杀怪物最多的前十名玩家，获得“青春之忍”称号。"),
    Ranking("27", "通天塔榜", "登峰仙忍", "最高层数", "TOWER_TOP", 10, "通天塔登得最高的前十名玩家，获得“登峰仙忍”称号。"),
    Ranking("28", "黄粱一梦榜", "黄粱一梦", "击败隐藏Boss", "HIDDEN_BOSS", 5, "击败隐藏地图Boss最多的前十名玩家，获得“黄粱一梦”称号。"),
)


def ranking_entry(ranking: Ranking):
    return obj(
        name=ranking.name, desc=ranking.description, title=ranking.title, valueName=ranking.value_name,
        valueType=ranking.value_type, showType=0, tongDesc=ranking.description,
        req=obj(type=ranking.value_type, value=ranking.minimum), iconLink=ranking.icon,
    )


def patch(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    etc = fields(node)["Etc"]
    table = unpack(fields(etc)["PaiHangBang"])
    for ranking in RANKINGS:
        if ranking.menu_id in fields(table):
            raise ValueError(f"PaiHangBang {ranking.menu_id} is already occupied")
        put(table, ranking.menu_id, ranking_entry(ranking))
    put(etc, "PaiHangBang", story.pack(table))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    raw = (LIVE / "dat/GameData.dat").read_bytes()
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest = patch(raw, json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
