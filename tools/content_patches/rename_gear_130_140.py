"""Rename the 130/140 gear to '<120 name>(仙)' / '<120 name>(神)'.  Usage: python.exe -I rename_gear_130_140.py <amf3rt dir> [--apply]"""
import hashlib
import json
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DAT = ROOT / "www/act_web_nya_208_isolated/dat/GameData.dat"
MANIFEST = ROOT / "www/act_web_nya_208_isolated/nya211-gamedata-authority.json"
OVERLAY_NAME = "gear-130-140-rename"
SOURCE_IDS = (
    1010071, 1010072, 1010073, 1010074, 1030071, 1030072, 1030073, 1030074,
    1040071, 1040072, 1040073, 1040074, 1050071, 1050072, 1050073, 1050074,
    1060071, 1060072, 1060073, 1060074, 1020070, 1070070, 1080070, 1090070,
    1100070, 1110070, 1120070,
)
SUFFIX_BY_STEP = {1: "(仙)", 2: "(神)"}


def main() -> None:
    sys.path.insert(0, sys.argv[1])
    import amf3rt as amf

    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    if OVERLAY_NAME in manifest["projectOverlays"]:
        print("already patched")
        return
    root = amf.Parser(DAT.read_bytes()).value()
    strings = dict(root.dynamic)["String"]
    names = amf.Parser(zlib.decompress(dict(strings.dynamic)["ZhuangBei"])).value()
    table = dict(names.dynamic)

    def name_of(item_id):
        return dict(table[str(item_id)].dynamic)

    for source_id in SOURCE_IDS:
        base = name_of(source_id)["name"]
        for step, suffix in SUFFIX_BY_STEP.items():
            entry = table[str(source_id + 10 * step)]
            entry.dynamic[:] = [(k, base + suffix if k == "name" else v) for k, v in entry.dynamic]
    strings.dynamic[:] = [(k, zlib.compress(amf.write(names)) if k == "ZhuangBei" else v) for k, v in strings.dynamic]
    data = amf.write(root)
    print(name_of(1080070 + 10)["name"], name_of(1070070 + 20)["name"])
    if "--apply" not in sys.argv:
        return
    DAT.write_bytes(data)
    manifest["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    manifest["projectOverlays"].append(OVERLAY_NAME)
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("patched")


main()
