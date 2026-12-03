"""Adds the monsters this game has and the Godot remake's 数据/怪物.json lacks, in the remake's own row format (the mapping of its 导出游戏数据.mjs).

Rows the remake already has are never touched. Run with --apply to write the file (the remake's path is the argument).
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parent / "content_patches"))
import fake_flash_server as server
from patch_tsuchikage_model import fields, unpack

DEFAULT_WALK_RATE = 5


def plain(value):
    """An AMF object as plain dicts and lists, so it can be written as JSON."""
    if hasattr(value, "dynamic"):
        return {str(key): plain(item) for key, item in value.dynamic}
    return value


def godot_row(template_id: str, name: str, info: dict) -> dict:
    number = lambda key: int(info.get(key) or 0)
    return {
        "id": template_id,
        "name": name,
        "level": number("level") or 1,
        "max_hp": number("maxHP") or 1,
        "max_mp": number("maxMP"),
        "attack": number("atk"),
        "defense": number("def"),
        "critical": number("bsk"),
        "avoidance": number("eva"),
        "exp": number("exp"),
        "speed": number("speed"),
        "move_range": number("area"),
        "first_attack": number("firstAttack") != 0,
        "area_chase": number("areaChase"),
        "area_y": number("areaY"),
        "area_chase_y": number("areaChaseY"),
        "walk_rate": number("walkRate") or DEFAULT_WALK_RATE,
        "can_jump": number("canJump") != 0,
        "boss": number("boss"),
        "ai": number("ai"),
        "skill": plain(info.get("skill")) or {},
        "common_attack": str(info.get("commonAttack") or ""),
        "link": str(info.get("link") or ""),
        "fix_damage": number("fixDamage"),
    }


def missing_rows(existing: dict) -> dict:
    catalog = server.GAME_DATA_CATALOG
    rows = {}
    for template_id, blob in catalog.raw_mobs.items():
        if str(template_id) in existing:
            continue
        info = fields(fields(unpack(blob))["info"])
        rows[str(template_id)] = godot_row(str(template_id), catalog.mob_names.get(int(template_id), str(template_id)), info)
    return rows


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("godot_root", type=Path)
    parser.add_argument("--apply", action="store_true")
    arguments = parser.parse_args()
    path = arguments.godot_root / "数据" / "怪物.json"
    existing = json.loads(path.read_text(encoding="utf-8"))
    rows = missing_rows(existing)
    print("existing", len(existing), "to add", len(rows))
    if not arguments.apply:
        print("validated; use --apply to write")
        return
    existing.update(rows)
    path.write_text(json.dumps(existing, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print("written", len(existing))


if __name__ == "__main__":
    main()
