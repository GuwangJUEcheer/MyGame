"""写轮眼: hp/mp/atk/def x100 (spirit gain per item unchanged), 须佐之男 split into 3 stages, 14 stages in total."""
import hashlib
import json
import sys
import zlib
from pathlib import Path

ROOT = Path(r"C:/Users/tani/gameProject/一键端2.2.3")
DAT = ROOT / "www/act_web_nya_208_isolated/dat/GameData.dat"
MANIFEST = ROOT / "www/act_web_nya_208_isolated/nya211-gamedata-authority.json"
OVERLAY_NAME = "xielunyan-14-stages-x100"

HP = [20_000, 50_000, 100_000, 200_000, 350_000, 600_000, 1_000_000, 1_600_000, 2_200_000,
      3_000_000, 3_800_000, 4_600_000, 5_400_000]
MP = [1_500, 4_500, 10_000, 20_000, 37_500, 65_000, 105_000, 150_000, 200_000,
      255_000, 315_000, 345_000, 365_000]
ATK = [6_000, 18_000, 40_000, 80_000, 150_000, 260_000, 420_000, 600_000, 800_000,
       1_000_000, 1_200_000, 1_350_000, 1_450_000]
REQUIREMENT = [20_000, 25_000, 30_000, 35_000, 40_000, 45_000, 50_000, 55_000, 60_000,
               65_000, 70_000, 75_000, 80_000]
# new stage 7 (须佐二阶段) and 8 (完全体须佐能乎): speeds, reflect/reduce, anqi between 须佐一阶段 and 伊邪那歧
NEW_STAGE_SPEEDS = {
    7: {"atkspeed": 120, "wlkspeed": 60, "damage_reflect": 5, "damage_reduce": 4, "anqi_trigger": 7},
    8: {"atkspeed": 140, "wlkspeed": 70, "damage_reflect": 6, "damage_reduce": 6, "anqi_trigger": 10},
}
NAMES = {
    6: "万花筒写轮眼-须佐之男一阶段",
    7: "万花筒写轮眼-须佐之男二阶段",
    8: "万花筒写轮眼-完全体须佐能乎",
}
SUSANOO_SPIRIT_ITEM = 15_022_006
# new stage number -> (old stage it is built from, copy of its structure?)
SOURCE = {1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 6: 6, 7: 6, 8: 7, 9: 7, 10: 8, 11: 9, 12: 10, 13: 11, 14: 12}
SKILL_REQUIREMENT_REMAP = {"0004009": (9, 11)}  # 轮回眼 moved from stage 9 to 11


def main() -> None:
    sys.path.insert(0, sys.argv[1])
    import amf3rt as amf

    apply = "--apply" in sys.argv
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    if OVERLAY_NAME in manifest["projectOverlays"]:
        print("already patched")
        return

    def clone(value):
        return amf.Parser(amf.write(value)).value()

    def set_field(node, key, value):
        node.dynamic[:] = [(k, value if k == key else v) for k, v in node.dynamic]

    def set_attr_values(stage, values):
        for _, attr in dict(stage.dynamic)["attrs"].dynamic:
            kind = dict(attr.dynamic)["type"]
            if kind in values:
                set_field(attr, "value", values[kind])

    root = amf.Parser(DAT.read_bytes()).value()
    etc = dict(root.dynamic)["Etc"]
    config = amf.Parser(zlib.decompress(dict(etc.dynamic)["XieLunYan"])).value()
    old = dict(config.dynamic)
    new_stages = []
    for number in range(1, 15):
        stage = clone(old[f"stage{SOURCE[number]}"])
        fields = dict(stage.dynamic)
        if number <= 13:
            index = number - 1
            set_attr_values(stage, {"maxhp": HP[index], "maxmp": MP[index], "atk": ATK[index], "def": ATK[index] // 2})
            set_field(fields["levelUp"], "maxItemCnt", REQUIREMENT[index])
        if number in NEW_STAGE_SPEEDS:
            set_attr_values(stage, NEW_STAGE_SPEEDS[number])
        if number in NAMES:
            set_field(stage, "name", NAMES[number])
        if number in (6, 7, 8):
            set_field(fields["levelUp"], "itemId", SUSANOO_SPIRIT_ITEM)
        new_stages.append((f"stage{number}", stage))
    config.dynamic[:] = new_stages
    for number, (key, stage) in enumerate(new_stages, 1):
        fields = dict(stage.dynamic)
        print(number, fields["name"], {dict(a.dynamic)["type"]: dict(a.dynamic)["value"] for _, a in dict(fields["attrs"].dynamic).items()
                                      } if False else {dict(a.dynamic)["type"]: dict(a.dynamic)["value"] for _, a in fields["attrs"].dynamic},
              dict(fields["levelUp"].dynamic)["maxItemCnt"], dict(fields["levelUp"].dynamic)["itemId"])
    for index, (key, _) in enumerate(etc.dynamic):
        if key == "XieLunYan":
            etc.dynamic[index] = (key, zlib.compress(amf.write(config)))

    # skills that require a 写轮眼 stage by number
    skills_root = dict(root.dynamic).get("Skill")
    remapped = []
    if skills_root is not None:
        for index, (section, blob) in enumerate(skills_root.dynamic):
            if not isinstance(blob, (bytes, bytearray)):
                continue
            try:
                parsed = amf.Parser(zlib.decompress(blob)).value()
            except Exception:
                continue
            changed = False
            skill_table = dict(parsed.dynamic).get("skill") if hasattr(parsed, "dynamic") else None
            if skill_table is None:
                continue
            for skill_id, row in skill_table.dynamic:
                if skill_id not in SKILL_REQUIREMENT_REMAP:
                    continue
                open_info = dict(dict(row.dynamic)["info"].dynamic).get("open")
                if open_info is None:
                    continue
                before, after = SKILL_REQUIREMENT_REMAP[skill_id]
                if dict(open_info.dynamic).get("reqXielunyan") == before:
                    set_field(open_info, "reqXielunyan", after)
                    changed = True
                    remapped.append((section, skill_id, before, after))
            if changed:
                skills_root.dynamic[index] = (section, zlib.compress(amf.write(parsed)))
    print("skill requirements remapped:", remapped)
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


main()
