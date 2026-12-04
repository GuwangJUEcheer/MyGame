"""The 忍术教授榜 (menu 29 of Etc.PaiHangBang): top ten by number of 特别技能 learned, with its bronze-cloud title badge Effect_PaiHangBang_31.

Run with --apply to write the live GameData and swf (back both up first).
"""
from __future__ import annotations

import argparse
import hashlib
import json

from PIL import Image

import build_byakugan_rank_title as base
import build_fire_temple_gameplay as story
import build_title_badges as badges
from add_milestone_rankings import Ranking, ranking_entry
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "special-skill-ranking-v1"
RANKING = Ranking("29", "忍术教授榜", "忍术教授", "学会特别技能", "SPECIAL_SKILLS", 1, "学会特别技能最多的前十名玩家，获得“忍术教授”称号。")
BADGE = badges.Badge("忍术教授", 73, (240, 96, 20))   # bronze cloud of 结印宗师


def patch_game_data(raw: bytes, manifest: dict) -> tuple[bytes, dict]:
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    etc = fields(node)["Etc"]
    table = unpack(fields(etc)["PaiHangBang"])
    if RANKING.menu_id in fields(table):
        raise ValueError("menu 29 is already occupied")
    put(table, RANKING.menu_id, ranking_entry(RANKING))
    put(etc, "PaiHangBang", story.pack(table))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result


def badge_image() -> Image.Image:
    canvas = Image.new("RGBA", (141, 26), (0, 0, 0, 0))
    canvas.paste(badges.build(BADGE, badges.FONT_KEY), (0, 0))
    return canvas


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest = patch_game_data((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    swf = base.add_symbol(base.SWF.read_bytes(), badge_image(), RANKING.icon)
    print("sha256", manifest["runtimeGameDataSha256"], "| swf symbols", len(base.symbols(base.read_swf(swf)[1])))
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    base.SWF.write_bytes(swf)
    print("applied")


if __name__ == "__main__":
    main()
