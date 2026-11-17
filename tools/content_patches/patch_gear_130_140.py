"""装备 130 / 140: 54 new items cloned from the 27 level-120 pieces, with 2x / 3x base attributes,
seven fixed attribute lines each, and the EquipSystem stage 8 / 9 tables they need.

Run with the project's python:  runtime/python/python.exe -I tools/content_patches/patch_gear_130_140.py <amf3rt dir> [--apply]
(stop the game server first when applying; run gen_gear_icons.py first so the icons exist).
"""
import hashlib
import json
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DAT = ROOT / "www/act_web_nya_208_isolated/dat/GameData.dat"
MANIFEST = ROOT / "www/act_web_nya_208_isolated/nya211-gamedata-authority.json"
SWF_DIR = ROOT / "www/act_web_nya_208_isolated/swf/ZhuangBei"
OVERLAY_NAME = "gear-130-140"

SOURCE_IDS = (
    1010071, 1010072, 1010073, 1010074, 1030071, 1030072, 1030073, 1030074,
    1040071, 1040072, 1040073, 1040074, 1050071, 1050072, 1050073, 1050074,
    1060071, 1060072, 1060073, 1060074, 1020070, 1070070, 1080070, 1090070,
    1100070, 1110070, 1120070,
)
# tier step -> (level, stage, attribute multiplier, price, name prefix, endure)
TIERS = {
    1: (130, 8, 2, 40_000, "神威·", 400),
    2: (140, 9, 3, 80_000, "无上·", 460),
}
# the seven attribute lines: the piece's own four 精炼 lines (stage 7 maximum x multiplier), then
# the first unused ones of these, then the percentage-style extras
GENERAL_LINES = (("maxhp", 374), ("maxmp", 190), ("atk", 81), ("def", 81), ("bsk", 46), ("avd", 190))
EXTRA_LINES = (("ignore_def", 5), ("anqi_trigger", 3), ("damage_reduce", 2))
STAGEUP_COST = {"needItemCnt": 8, "prob": 20}


def main() -> None:
    sys.path.insert(0, sys.argv[1])
    import amf3rt as amf

    apply = "--apply" in sys.argv
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    if OVERLAY_NAME in manifest["projectOverlays"]:
        print("already patched")
        return

    def parse(blob):
        return amf.Parser(zlib.decompress(blob)).value()

    def pack(obj):
        return zlib.compress(amf.write(obj))

    def clone(obj):
        return amf.Parser(amf.write(obj)).value()

    def get(node, key):
        return dict(node.dynamic)[key]

    def set_field(node, key, value):
        if key in dict(node.dynamic):
            node.dynamic[:] = [(k, value if k == key else v) for k, v in node.dynamic]
        else:
            node.dynamic.append((key, value))

    root = amf.Parser(DAT.read_bytes()).value()
    sections = dict(root.dynamic)
    gear = sections["ZhuangBei"]
    gear_blobs = dict(gear.dynamic)
    names_blob = dict(sections["String"].dynamic)["ZhuangBei"]
    names = parse(names_blob)
    name_table = dict(names.dynamic)

    etc = sections["Etc"]
    equip_system = parse(dict(etc.dynamic)["EquipSystem"])
    basic = get(equip_system, "basic")
    plus = get(equip_system, "plus")
    plus_stage7 = get(plus, "stage7")
    type_of = {}
    plus_lines = {}

    # --- EquipSystem tables -------------------------------------------------------------
    for tier_step, (level, stage, multiplier, _, _, endure) in TIERS.items():
        for type_name, type_node in basic.dynamic:
            if not hasattr(type_node, "dynamic") or "stage7" not in dict(type_node.dynamic):
                continue
            entry = clone(get(type_node, "stage7"))
            set_field(entry, "attribute", round(get(get(type_node, "stage7"), "attribute") * multiplier))
            set_field(entry, "endure", endure)
            type_node.dynamic.append((f"stage{stage}", entry))
        stage_node = clone(plus_stage7)
        for type_name, lines in stage_node.dynamic:
            for _, line in lines.dynamic:
                set_field(line, "valueFrom", round(get(line, "valueFrom") * multiplier))
                set_field(line, "valueTo", round(get(line, "valueTo") * multiplier))
        plus.dynamic.append((f"stage{stage}", stage_node))
    # reset-strength costs follow the stage as well
    reset = get(equip_system, "resetStrength")
    if "stage7" in dict(reset.dynamic):
        for stage in (8, 9):
            reset.dynamic.append((f"stage{stage}", clone(get(reset, "stage7"))))
    stageup = get(equip_system, "stageup")
    for stage in (8, 9):
        entry = clone(get(stageup, "stage6"))
        for key, value in STAGEUP_COST.items():
            set_field(entry, key, value)
        stageup.dynamic.append((f"stage{stage}", entry))
    # quick stage-up: eight 升阶灵石 fill the bar (13 percent each), for 6->7, 7->8 and 8->9
    quick = get(get(equip_system, "stageup120"), "stage")
    set_field(get(quick, "needItem"), "upPercent", 13)

    etc.dynamic[:] = [(k, pack(equip_system) if k == "EquipSystem" else v) for k, v in etc.dynamic]
    print("EquipSystem: stage 8/9 added to basic/plus/resetStrength/stageup; quick stage-up needs 8 stones")

    # --- items -----------------------------------------------------------------------------
    def fixed_lines(type_name, multiplier):
        own = [
            (get(line, "type"), get(line, "valueTo") * multiplier)
            for _, line in get(plus_stage7, type_name).dynamic
        ]
        used = {name for name, _ in own}
        lines = list(own)
        for name, value in (*GENERAL_LINES, *EXTRA_LINES):
            if len(lines) >= 7:
                break
            if name not in used:
                lines.append((name, round(value * multiplier)))
                used.add(name)
        assert len(lines) == 7, (type_name, lines)
        return ";".join(f"{name}:{value}" for name, value in lines)

    new_names = {}
    created = []
    for source_id in SOURCE_IDS:
        source_key = f"{source_id:08d}"
        source = parse(gear_blobs[source_key])
        source_info = get(source, "info")
        source_name = get(name_table[str(source_id)], "name")
        # the first line of the 精炼 stage-7 table gives the equipment type of this piece
        # (the type letter is part of the item's own info through the server's type table)
        type_name = TYPE_OF[source_id // 10_000]
        for tier_step, (level, stage, multiplier, price, prefix, _) in TIERS.items():
            new_id = source_id + 10 * tier_step
            new_key = f"{new_id:08d}"
            assert new_key not in gear_blobs, new_key
            item = clone(source)
            info = get(item, "info")
            set_field(info, "reqLevel", level)
            set_field(info, "stage", stage)
            set_field(info, "price", price)
            set_field(info, "next", new_id + 10 if tier_step == 1 else 0)
            set_field(info, "addAttr", fixed_lines(type_name, multiplier))
            icon_value = get(get(info, "icon"), "value")
            set_field(icon_value, "swfName", f"ZhuangBei_{new_key}_info")
            set_field(icon_value, "className", f"ZhuangBei_{new_key}_info_icon")
            assert (SWF_DIR / f"ZhuangBei_{new_key}_info.swf").exists(), new_key
            gear.dynamic.append((new_key, pack(item)))
            entry = clone(name_table[str(source_id)])
            set_field(entry, "name", prefix + source_name)
            new_names[str(new_id)] = entry
            created.append((new_id, prefix + source_name, level, stage, type_name))
        # the 120 piece now upgrades into its 130 version
        set_field(source_info, "next", source_id + 10)
        gear.dynamic[:] = [(k, pack(source) if k == source_key else v) for k, v in gear.dynamic]
    names.dynamic.extend(new_names.items())
    strings = sections["String"]
    strings.dynamic[:] = [(k, pack(names) if k == "ZhuangBei" else v) for k, v in strings.dynamic]
    for row in created[:4] + created[-2:]:
        print(row)
    print("items created:", len(created))

    data = amf.write(root)
    digest = hashlib.sha256(data).hexdigest()
    print("sha256", digest)
    if not apply:
        print("validated; use --apply to write")
        return
    DAT.write_bytes(data)
    manifest["runtimeGameDataSha256"] = digest
    manifest["projectOverlays"].append(OVERLAY_NAME)
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("patched")


# EquipmentPosition type (first three digits after the leading 1) -> EquipSystem type name
TYPE_OF = {101: "EquipA", 102: "EquipB", 103: "EquipC", 104: "EquipD", 105: "EquipE", 106: "EquipF",
           107: "EquipG", 108: "EquipH", 109: "EquipI", 110: "EquipJ", 111: "EquipK", 112: "EquipL"}

main()
