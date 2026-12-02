"""Second-round numbers for the bosses above level 100 and the ordinary monsters from level 100 up (docs/数值方案2-评审版.md and 附录 A).

  bosses     every boss of level 101 and up gets the attack, defence and life of its rating (tools/balance_design/round2_model.py: the brief's anchors, log-log
             between them, plus the character tilts). Not touched: bosses of level 100 and below (they only have a label), the 【精英】 monsters, and the bosses whose
             rating contradicts their level (the 7 listed in 附录 A, waiting for the owner's answer).
  monsters   ordinary monsters of level 100 and up: the reference curve (100/120/140/160/180/200) times the monster's own strength relative to its ten-level band.

Experience, gold, drops, skills, speed, critical and evasion stay as they are. Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import statistics
import sys
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import add_five_kage_battlefield  # noqa: F401  (puts the shared helpers on the path)
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "balance_design"))
import build_candidate_design as design  # noqa: E402
import round2_model as ratings  # noqa: E402

LIVE = story.LIVE
MARKER = "balance-r2-boss-monster-v1"
ELITE_PREFIX = "【精英】"


def boss_targets() -> dict[int, tuple[int, int, int]]:
    """Raw GameData values: the server cuts every boss to BOSS_STAT_PERCENT of what is authored, so the raw value is the wanted one divided by that."""
    game = ratings.game
    cut = game.BOSS_STAT_PERCENT / 100
    wanted = {row["id"]: (row["attack"], row["defence"], row["hp"])
              for row in ratings.all_bosses() if row["changed"] and not row["name"].startswith(ELITE_PREFIX)}
    water_shadow = wanted.get(2_100_023)
    if water_shadow is not None:                       # 角都, his four hearts and 飞段 are authored "as strong as the water shadow"
        for template_id in (game.KAKUZU_BOSS_ID, *game.KAKUZU_HEART_IDS, 2_100_026):       # 2100026 is 飞段, "at kage strength like 角都"
            wanted[template_id] = water_shadow
    return {template_id: tuple(round(value / cut) for value in values) for template_id, values in wanted.items()}


def monster_targets() -> dict[int, tuple[int, int, int]]:
    catalog = ratings.CATALOG
    found = {}
    for map_id in catalog.map_ids:
        for monster in catalog.get_map(map_id).monsters:
            definition = catalog.get_monster_definition(monster.template_id)
            if definition and not definition.boss and not definition.name.startswith(ELITE_PREFIX) and definition.level >= 100:
                found[monster.template_id] = definition
    elite_bases = {d.name.removeprefix(ELITE_PREFIX) for map_id in catalog.map_ids for m in catalog.get_map(map_id).monsters
                   if (d := catalog.get_monster_definition(m.template_id)) and d.name.startswith(ELITE_PREFIX)}
    found = {template_id: d for template_id, d in found.items() if d.name not in elite_bases}      # the plain monster an elite is built from stays as it is
    bands = defaultdict(list)
    for definition in found.values():
        bands[definition.level // 10].append(definition)
    medians = {band: tuple(statistics.median(getattr(d, key) for d in items) for key in ("attack", "defence", "max_hp")) for band, items in bands.items()}
    result = {}
    for template_id, definition in found.items():
        curve = design.monster_curve(definition.level)
        values = []
        for own, middle, target in zip((definition.attack, definition.defence, definition.max_hp), medians[definition.level // 10], curve):
            values.append(round(target * min(2.0, max(0.5, own / middle if middle else 1.0))))
        result[template_id] = tuple(values)
    return result


def apply_stats(root, targets: dict[int, tuple[int, int, int]]) -> int:
    mobs = root["Mob"]
    changed = 0
    for template_id, (attack, defence, hp) in targets.items():
        key = str(template_id)
        if key not in fields(mobs):
            continue
        record = unpack(fields(mobs)[key])
        info = fields(record)["info"]
        put(info, "atk", attack)
        put(info, "def", defence)
        put(info, "maxHP", hp)
        put(mobs, key, story.pack(record))
        changed += 1
    return changed


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    bosses, monsters = apply_stats(root, boss_targets()), apply_stats(root, monster_targets())
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, bosses, monsters


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, bosses, monsters = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("bosses", bosses, "ordinary monsters", monsters, "sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
