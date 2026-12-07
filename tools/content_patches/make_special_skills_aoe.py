"""Eighteen of the 特别忍术 page's attack skills become area attacks; the other eighteen stay single-target.

Left alone: the friendly-target skills (9030 9031 9033), the five shields (9301-9305), 9521 木遁·木枪 (its effect origin is off; decide after that is fixed) and the 17 skills
not in AOE below.

How the game decides (read from the server and the client before this patch was written):

  target   desc.target: 1 single enemy, 2 every enemy in reach, 3 friendly. The server's `multi_target` is `target > 1` and its cast-time expansion (all living monsters within the
           skill's radius of the caster, one snapshot, no cap on their number) only runs for target == 2. Damage, element factor and the skill's debuff (poison, stun, slow, ...)
           are settled once per resolved target, so each hit monster takes the skill's full damage and effect.
  radius   SkillDefinition.effect_range: rangeBase/rangeLevel/rangeMax, else desc.maxRange, else the table of desc.range (1: 150, 2: 350, 3: 250, 4: 500); capped at 500 unless
           maxRange itself asks for more. The client's hit box takes desc.maxRange as its reach (the box is drawn in front of the caster) in place of its table.
  patch    desc.target = 2 and desc.maxRange = the radius below. Nothing else of the skill is touched (damage, effect, cooldown, consume, effect frames, fireLocal).

  python make_special_skills_aoe.py --copy-to DIR     write the patched GameData into DIR/dat and print the before/after table (the live files stay as they are)
  python make_special_skills_aoe.py --apply           write the live GameData and manifest (stop the server first and keep a backup)
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "special-skills-aoe-v1"
AOE_RADIUS = {
    9029: 500,
    9451: 350, 9454: 350, 9458: 350,
    9503: 500, 9504: 500, 9505: 350, 9507: 350, 9508: 500, 9510: 500,
    9511: 350, 9512: 500, 9513: 500, 9514: 350, 9517: 500, 9519: 350, 9520: 500, 9526: 700,
}
SKILL_GROUP = "000"


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root["Skill"])[SKILL_GROUP])
    table = fields(skills)["skill"]
    for skill_id, radius in AOE_RADIUS.items():
        stored = fields(table)[f"{skill_id:07d}"]
        record = unpack(stored) if isinstance(stored, bytes) else stored
        description = fields(fields(record)["info"])["desc"]
        if int(fields(description)["target"]) != 1:
            raise ValueError(f"{skill_id} is not a single-target skill")
        put(description, "target", 2)
        put(description, "maxRange", radius)
        if isinstance(stored, bytes):
            put(table, f"{skill_id:07d}", story.pack(record))
    put(root["Skill"], SKILL_GROUP, story.pack(skills))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result


def readback(before_path: Path, after_path: Path) -> list[str]:
    import fake_flash_server as game
    before, after = game.GameDataCatalog(before_path), game.GameDataCatalog(after_path)
    lines = ["skill  name              target  multi  radius       damage%  effect"]
    for skill_id in sorted(AOE_RADIUS):
        old, new = before.get_skill_definition(skill_id), after.get_skill_definition(skill_id)
        lines.append(
            f"{skill_id}  {before.skill_names.get(skill_id, '?'):<12} {old.target_type}->{new.target_type}   {int(old.multi_target)}->{int(new.multi_target)}   "
            f"{old.effect_range(1):.0f}->{new.effect_range(1):.0f}   {old.damage_percent(1)}->{new.damage_percent(1)}  {old.effect_type}->{new.effect_type}")
    return lines


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--copy-to", type=Path)
    parser.add_argument("--apply", action="store_true")
    arguments = parser.parse_args()
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"])
    if arguments.copy_to:
        target = arguments.copy_to / "dat"
        target.mkdir(parents=True, exist_ok=True)
        (target / "GameData.dat").write_bytes(data)
        print("\n".join(readback(LIVE / "dat/GameData.dat", target / "GameData.dat")))
    if arguments.apply:
        (LIVE / "dat/GameData.dat").write_bytes(data)
        manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print("applied")
    elif not arguments.copy_to:
        print("validated; use --copy-to DIR for a local copy or --apply to write")


if __name__ == "__main__":
    sys.exit(main())
