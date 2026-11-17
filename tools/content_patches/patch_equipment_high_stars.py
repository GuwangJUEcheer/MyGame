"""Build the shared 120+ equipment star rules; --output stages a candidate safely."""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import sys
import zlib

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amf3rt as amf

OVERLAY = "equipment-120-plus-strength-20-refine-21"
ROOT = Path(__file__).resolve().parents[2]
ASSET_ROOT = ROOT / "www/act_web_nya_208_isolated"


def fields(node):
    return dict(node.dynamic)


def set_field(node, key, value):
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
    etc = sections["Etc"]
    equip = unpack(fields(etc)["EquipSystem"])
    strength = fields(equip)["strength"]
    baseline = fields(strength)["level11"]
    baseline_ratio = int(fields(baseline)["addRatio"])
    for target in range(12, 22):
        row = amf.Parser(amf.write(baseline)).value()
        set_field(row, "addRatio", (100 + baseline_ratio) * (target - 10) - 100)
        set_field(row, "minEquipLevel", 120)
        if target <= 20:
            set_field(row, "needItemId", 16_000_016)
            set_field(row, "needItemCnt", 180 + (target - 12) * 15)
            set_field(row, "prob", 30)
            set_field(row, "stageItemId", 16_000_019)
            set_field(row, "stageItemCnt", 4)
        set_field(strength, f"level{target}", row)
    packed_equip = zlib.compress(amf.write(equip))
    set_field(etc, "EquipSystem", packed_equip)
    strings = sections["String"]
    special = unpack(fields(strings)["TeShuWuPin"])
    hammer = fields(special)["15028002"]
    set_field(hammer, "desc", "双击打开精炼面板，可将紫色及以上品质的10星装备精炼到11星；"
              "120级及以上的20星装备可精炼到21星。星级精炼每次消耗1个精炼锤，"
              "成功率3%，失败保留星级；也可用于精炼附加属性。")
    set_field(strings, "TeShuWuPin", zlib.compress(amf.write(special)))
    return amf.write(root)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    data = patch((ASSET_ROOT / "dat/GameData.dat").read_bytes())
    args.output.mkdir(parents=True, exist_ok=True)
    (args.output / "GameData.dat").write_bytes(data)
    manifest = json.loads((ASSET_ROOT / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
    manifest["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    if OVERLAY not in manifest["projectOverlays"]:
        manifest["projectOverlays"].append(OVERLAY)
    (args.output / "nya211-gamedata-authority.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("Candidate generated:", manifest["runtimeGameDataSha256"])


if __name__ == "__main__":
    main()
