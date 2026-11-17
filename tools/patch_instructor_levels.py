"""Extend the first training arena's instructor (训练教官) past level 115.

The authored boss table stops at level 115 (Mob 5100100). Levels 116-150 are added as new Mob
entries 5100101-5100135 cloned from it (they share its artwork through `link`), each level
above 115 adding HP +200,000, attack +2,000, defence +2,000 and evasion +1,000. The arena's
boss table (Etc/FuBen/0/mobs/boss) and the boss names (String/Mob) get the matching rows.

usage: patch_instructor_levels.py <scratch-dir-with-amf3rt> [--apply]
Writes a new GameData.dat, a one-time backup, and updates the authority manifest hash.
"""
import hashlib
import json
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DAT = ROOT / "www/act_web_nya_208_isolated/dat/GameData.dat"
MANIFEST = ROOT / "www/act_web_nya_208_isolated/nya211-gamedata-authority.json"
BASE_ID, BASE_LEVEL, MAX_LEVEL = 5_100_100, 115, 150
PER_LEVEL = {"maxHP": 200_000, "atk": 2_000, "def": 2_000, "eva": 1_000}
OVERLAY_NAME = "training-instructor-levels-116-150"


def entry_for_level(amf, base_blob: bytes, level: int):
    entry = amf.Parser(zlib.decompress(base_blob)).value()
    info = dict(entry.dynamic)["info"]
    steps = level - BASE_LEVEL
    for index, (key, value) in enumerate(info.dynamic):
        if key in PER_LEVEL:
            info.dynamic[index] = (key, int(value) + PER_LEVEL[key] * steps)
        elif key == "level":
            info.dynamic[index] = (key, level)
    skills = dict(info.dynamic)["skill"]
    for _, skill in skills.dynamic:
        values = dict(skill.dynamic)
        if values.get("skill") != 8000:  # every jutsu runs at the instructor's own level
            for index, (key, value) in enumerate(skill.dynamic):
                if key == "level":
                    skill.dynamic[index] = (key, level)
    return entry


def main() -> None:
    sys.path.insert(0, sys.argv[1])
    import amf3rt as amf

    apply = "--apply" in sys.argv
    root = amf.Parser(DAT.read_bytes()).value()
    sections = dict(root.dynamic)
    mob_section = sections["Mob"]
    keys = {key for key, _ in mob_section.dynamic}
    new_ids = {level: BASE_ID + (level - BASE_LEVEL) for level in range(BASE_LEVEL + 1, MAX_LEVEL + 1)}
    if any(str(new_id) in keys for new_id in new_ids.values()):
        print("already patched")
        return
    base_blob = dict(mob_section.dynamic)[str(BASE_ID)]
    for level, new_id in new_ids.items():
        entry = entry_for_level(amf, base_blob, level)
        mob_section.dynamic.append((str(new_id), zlib.compress(amf.write(entry))))

    string_mob = dict(sections["String"].dynamic)["Mob"]
    names = amf.Parser(zlib.decompress(string_mob)).value()
    base_name = dict(names.dynamic)[str(BASE_ID)]
    for new_id in new_ids.values():
        copy = amf.Parser(zlib.decompress(string_mob)).value()
        names.dynamic.append((str(new_id), dict(copy.dynamic)[str(BASE_ID)]))
    string_parent = sections["String"]
    for index, (key, _) in enumerate(string_parent.dynamic):
        if key == "Mob":
            string_parent.dynamic[index] = (key, zlib.compress(amf.write(names)))

    etc = sections["Etc"]
    fuben = amf.Parser(zlib.decompress(dict(etc.dynamic)["FuBen"])).value()
    boss_rows = dict(dict(dict(fuben.dynamic)["0"].dynamic)["mobs"].dynamic)["boss"]
    for level, new_id in new_ids.items():
        boss_rows.dynamic.append((f"level{level}", new_id))
    for index, (key, _) in enumerate(etc.dynamic):
        if key == "FuBen":
            etc.dynamic[index] = (key, zlib.compress(amf.write(fuben)))

    data = amf.write(root)
    digest = hashlib.sha256(data).hexdigest()
    print("new levels", len(new_ids), "sha256", digest)
    if not apply:
        print("validated; use --apply to write")
        return
    backup = DAT.with_name("GameData.before-instructor-levels.dat.bak")
    if not backup.exists():
        backup.write_bytes(DAT.read_bytes())
    DAT.write_bytes(data)
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    manifest["runtimeGameDataSha256"] = digest
    if OVERLAY_NAME not in manifest["projectOverlays"]:
        manifest["projectOverlays"].append(OVERLAY_NAME)
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("patched")


main()
