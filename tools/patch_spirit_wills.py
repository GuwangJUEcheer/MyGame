"""Make three Wills (意志) best-quality with stronger values.

  504 镜花水月  shuriken trigger chance (anqi_trigger)  +5 per level, 100 at level 20
  703 蹑影追风  move speed (wlkspeed)                   +15 per level, 300 at level 20
  505 铁壁守护  defence (def)                           3x its authored curve, 300,333 at level 20

All three become light-pink (lpink), the highest Will colour. GameData.dat is used by both the
client (tooltips) and the server (stats), so the one file carries the change.

usage: patch_spirit_wills.py <scratch-dir-with-amf3rt> [--apply]
Writes a one-time backup, the new GameData.dat, and the authority manifest hash.
"""
import hashlib
import json
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DAT = ROOT / "www/act_web_nya_208_isolated/dat/GameData.dat"
MANIFEST = ROOT / "www/act_web_nya_208_isolated/nya211-gamedata-authority.json"
OVERLAY_NAME = "spirit-wills-best-quality-shuriken-speed-defence"
BEST_COLOR = "lpink"


def new_values(spirit_id: int, old_values: dict) -> dict:
    if spirit_id == 504:
        return {f"level{level}": 5 * level for level in range(1, 21)}
    if spirit_id == 703:
        return {f"level{level}": 15 * level for level in range(1, 21)}
    return {key: int(value) * 3 for key, value in old_values.items()}  # 505


def main() -> None:
    sys.path.insert(0, sys.argv[1])
    import amf3rt as amf

    apply = "--apply" in sys.argv
    root = amf.Parser(DAT.read_bytes()).value()
    spirit = dict(root.dynamic)["Spirit"]
    items_blob = dict(spirit.dynamic)["items"]
    items = amf.Parser(zlib.decompress(items_blob)).value()
    changed = []
    for key, entry in items.dynamic:
        if int(key) not in (504, 703, 505):
            continue
        spec = dict(entry.dynamic)["spec"]
        if dict(spec.dynamic).get("color") == BEST_COLOR:
            continue
        values = dict(spec.dynamic)["attrValues"]
        old = {k: v for k, v in values.dynamic}
        fresh = new_values(int(key), old)
        values.dynamic[:] = [(k, fresh[k]) for k, _ in values.dynamic]
        for index, (k, _) in enumerate(spec.dynamic):
            if k == "color":
                spec.dynamic[index] = (k, BEST_COLOR)
        changed.append(int(key))
    if not changed:
        print("already patched")
        return
    for index, (key, _) in enumerate(spirit.dynamic):
        if key == "items":
            spirit.dynamic[index] = (key, zlib.compress(amf.write(items)))
    data = amf.write(root)
    digest = hashlib.sha256(data).hexdigest()
    print("changed", sorted(changed), "sha256", digest)
    if not apply:
        print("validated; use --apply to write")
        return
    backup = DAT.with_name("GameData.before-spirit-wills.dat.bak")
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
