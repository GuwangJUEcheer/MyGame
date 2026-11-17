"""Card album (鹿丸): every required card quantity x5."""
import hashlib, json, sys, zlib
from pathlib import Path

ROOT = Path(r"C:/Users/tani/gameProject/一键端2.2.3")
DAT = ROOT / "www/act_web_nya_208_isolated/dat/GameData.dat"
MANIFEST = ROOT / "www/act_web_nya_208_isolated/nya211-gamedata-authority.json"
OVERLAY_NAME = "card-album-required-count-x5"
MULTIPLIER = 5


def main() -> None:
    sys.path.insert(0, sys.argv[1])
    import amf3rt as amf

    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    if OVERLAY_NAME in manifest["projectOverlays"]:
        print("already patched")
        return
    root = amf.Parser(DAT.read_bytes()).value()
    card = dict(root.dynamic)["Card"]
    requirements = 0
    for index, (level, blob) in enumerate(card.dynamic):
        config = amf.Parser(zlib.decompress(blob)).value()
        for _, node in config.dynamic:
            items = dict(node.dynamic).get("items") if hasattr(node, "dynamic") else None
            if items is None or not hasattr(items, "dynamic"):
                continue
            for _, requirement in items.dynamic:
                requirement.dynamic[:] = [(k, v * MULTIPLIER if k == "count" else v) for k, v in requirement.dynamic]
                requirements += 1
        card.dynamic[index] = (level, zlib.compress(amf.write(config)))
    data = amf.write(root)
    digest = hashlib.sha256(data).hexdigest()
    DAT.write_bytes(data)
    manifest["runtimeGameDataSha256"] = digest
    manifest["projectOverlays"].append(OVERLAY_NAME)
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("patched requirements", requirements, digest)


main()
