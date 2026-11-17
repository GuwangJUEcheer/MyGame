"""Set the first training arena's clear prizes (FuBen row 0).

  进阶符 x99, 手里剑木桩 x99, 柔拳灵符 x90, 手里剑替身木桩 x10

GameData.dat is read by both the client (prize list) and the server (what the claim pays), so
the one file carries the change. usage: patch_copy1_prizes.py <scratch-dir-with-amf3rt> [--apply]
"""
import hashlib
import json
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DAT = ROOT / "www/act_web_nya_208_isolated/dat/GameData.dat"
MANIFEST = ROOT / "www/act_web_nya_208_isolated/nya211-gamedata-authority.json"
OVERLAY_NAME = "training-arena-clear-prizes"
PRIZES = ((16000012, 99), (16000032, 99), (16000057, 90), (16000036, 10))


def main() -> None:
    sys.path.insert(0, sys.argv[1])
    import amf3rt as amf

    apply = "--apply" in sys.argv
    root = amf.Parser(DAT.read_bytes()).value()
    etc = dict(root.dynamic)["Etc"]
    fuben = amf.Parser(zlib.decompress(dict(etc.dynamic)["FuBen"])).value()
    prize = dict(dict(fuben.dynamic)["0"].dynamic)["prize"]
    current = [
        (dict(row.dynamic)["itemid"], dict(row.dynamic)["quantity"]) for _, row in prize.dynamic
    ]
    if tuple(current) == PRIZES:
        print("already patched")
        return
    template = prize.dynamic[0][1]
    rows = []
    for index, (item_id, quantity) in enumerate(PRIZES):
        row = amf.Parser(amf.write(template)).value()
        row.dynamic[:] = [
            (key, item_id if key == "itemid" else quantity if key == "quantity" else value)
            for key, value in row.dynamic
        ]
        rows.append((str(index), row))
    prize.dynamic[:] = rows
    for index, (key, _) in enumerate(etc.dynamic):
        if key == "FuBen":
            etc.dynamic[index] = (key, zlib.compress(amf.write(fuben)))
    data = amf.write(root)
    digest = hashlib.sha256(data).hexdigest()
    print("prizes", PRIZES, "sha256", digest)
    if not apply:
        print("validated; use --apply to write")
        return
    backup = DAT.with_name("GameData.before-copy1-prizes.dat.bak")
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
