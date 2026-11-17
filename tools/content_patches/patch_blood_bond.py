"""Stage Blood Bond monster levels through 150 without changing player saves."""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import sys
import zlib

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amf3rt as amf

ROOT = Path(__file__).resolve().parents[2] / "www/act_web_nya_208_isolated"
OVERLAY = "blood-bond-mizuki-levels-111-through-150"


def fields(node):
    return dict(node.dynamic)


def put(node, key, value):
    for index, (name, _) in enumerate(node.dynamic):
        if name == key:
            node.dynamic[index] = (key, value)
            return
    node.dynamic.append((key, value))


def unpack(blob):
    return amf.Parser(zlib.decompress(blob)).value()


def patch(data: bytes) -> bytes:
    root = amf.Parser(data).value()
    sections = fields(root)
    mobs = sections["Mob"]
    names = unpack(fields(sections["String"])["Mob"])
    copies = unpack(fields(sections["Etc"])["FuBen"])
    roster = fields(fields(copies)["6"])["mobs"]
    for base, category in ((5_800_000, "common"), (5_900_000, "boss")):
        source = fields(mobs)[str(base + 60)]
        for level in range(50, 151):
            key = str(base + level - 50)
            if level > 110:
                row = unpack(source)
                put(fields(row)["info"], "level", level)
                put(names, key, amf.Parser(amf.write(fields(names)[str(base + 60)])).value())
                put(fields(roster)[category], f"level{level}", int(key))
            else:
                row = unpack(fields(mobs)[key])
            # Keep all actors on their platform, including the waiting Boss upstairs.
            put(fields(row)["info"], "canJump", 0)
            put(mobs, key, zlib.compress(amf.write(row)))
    put(sections["String"], "Mob", zlib.compress(amf.write(names)))
    put(sections["Etc"], "FuBen", zlib.compress(amf.write(copies)))
    return amf.write(root)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    data = patch((ROOT / "dat/GameData.dat").read_bytes())
    args.output.mkdir(parents=True, exist_ok=True)
    (args.output / "GameData.dat").write_bytes(data)
    manifest = json.loads((ROOT / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
    manifest["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    if OVERLAY not in manifest["projectOverlays"]:
        manifest["projectOverlays"].append(OVERLAY)
    (args.output / "nya211-gamedata-authority.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("Candidate generated:", manifest["runtimeGameDataSha256"])


if __name__ == "__main__":
    main()
