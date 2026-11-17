"""Card album (鹿丸): every node's displayed 获得属性点 x10000."""
import hashlib, json, sys, zlib
from pathlib import Path

ROOT = Path(r"C:/Users/tani/gameProject/一键端2.2.3")
DAT = ROOT / "www/act_web_nya_208_isolated/dat/GameData.dat"
MANIFEST = ROOT / "www/act_web_nya_208_isolated/nya211-gamedata-authority.json"
OVERLAY_NAME = "card-album-gain-ap-x10000"
MULTIPLIER = 10_000


def main() -> None:
    sys.path.insert(0, sys.argv[1])
    import amf3rt as amf

    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    if OVERLAY_NAME in manifest["projectOverlays"]:
        print("already patched")
        return
    root = amf.Parser(DAT.read_bytes()).value()
    card = dict(root.dynamic)["Card"]
    nodes_patched = 0
    for index, (level, blob) in enumerate(card.dynamic):
        config = amf.Parser(zlib.decompress(blob)).value()
        for _, node in config.dynamic:
            if not hasattr(node, "dynamic"):
                continue
            node.dynamic[:] = [(k, v * MULTIPLIER if k == "gainAp" else v) for k, v in node.dynamic]
            nodes_patched += 1
        card.dynamic[index] = (level, zlib.compress(amf.write(config)))
    data = amf.write(root)
    digest = hashlib.sha256(data).hexdigest()
    DAT.write_bytes(data)
    manifest["runtimeGameDataSha256"] = digest
    manifest["projectOverlays"].append(OVERLAY_NAME)
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("patched nodes", nodes_patched, digest)


main()
