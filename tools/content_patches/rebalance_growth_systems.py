"""结印, 柔拳, 白眼, 八门, 装备强化, 装备附加属性 and the 珍藏版 transform card on the 800万 budget (docs/数值方案2, the owner's budget table).

  结印 (12 stages)   totals per stage on the shared curve: attack 15万, defence 5万, life 20万, chakra 5.6万 at the last stage
  柔拳 (8 stages)    the stages are added up by the server, so each holds the step of the same curve: attack 15万, defence 15万, life 30万, chakra 5.6万 in all
  白眼 (1 stage)     attack 20万, defence 10万, life 30万; evasion 200 and critical 100 (per mille, the game's cap is 500)
  八门               every gate and point value of attack, defence, life and chakra is scaled by one factor per attribute so the full set gives 30万 / 5万 / 30万 / 11.25万
  装备强化            addRatio of +1..+25 = 100 x (star/25)^1.6 per cent: +25 doubles the base value (it was x69.75)
  装备附加属性        the attack, defence, life and chakra lines of stages 11 and 12 are scaled by 0.2 (a full body of 六道 pieces gave about 5x the budget)
  珍藏版鼬变身卡      999,999 attack / 9,999,999 life become 100,000 / 300,000: still far above any other card (15,000 at most), as a rare card should be

Everything else of these systems (counters, costs, names, the number of stages) is left as it is. Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "balance_design"))
import build_candidate_design as design
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = "balance-r2-growth-v1"
CHAKRA = 56_250                      # 15 / 800 of the 300万 chakra budget (结印, 柔拳)
JIE_YIN = {"atk": 150_000, "def": 50_000, "maxhp": 200_000, "maxmp": CHAKRA}
ROU_QUAN = {"atk": 150_000, "def": 150_000, "maxhp": 300_000, "maxmp": CHAKRA}
BYAKUGAN = {"atk": 200_000, "def": 100_000, "maxhp": 300_000, "avd": 200, "bsk": 100}
EIGHT_GATES = {"atk": 300_000, "def": 50_000, "maxhp": 300_000, "maxmp": 112_500}
EXTRA_LINES_SCALE = 0.2
SCALED_LINE_TYPES = ("atk", "def", "maxhp", "maxmp")
STRENGTH_STARS, STRENGTH_EXPONENT = 25, 1.6
KEEPSAKE_ITEM, KEEPSAKE_ATTACK, KEEPSAKE_LIFE = "01210444", 100_000, 300_000


def stage_attributes(config, names) -> list[dict]:
    """The attribute objects of the stages 1..n, in order, as {type: object}."""
    result, number = [], 1
    holder = fields(config)["stages"] if "stages" in fields(config) else config      # 结印 keeps its stages in a "stages" object
    while f"stage{number}" in fields(holder):
        stage = fields(holder)[f"stage{number}"]
        result.append({fields(a)["type"]: a for a in fields(fields(stage)["attrs"]).values() if fields(a)["type"] in names})
        number += 1
    return result


def set_totals(config, budget: dict[str, int]) -> int:
    stages = stage_attributes(config, budget)
    for name, total in budget.items():
        curve = design.stage_curve(total, len(stages))
        for index, attributes in enumerate(stages):
            if name in attributes:
                put(attributes[name], "value", max(round(total * 0.0005), round(curve[index])))
    return len(stages)


def set_steps(config, budget: dict[str, int]) -> int:
    """Stage k holds the step of the curve (the server adds the completed stages up)."""
    stages = stage_attributes(config, budget)
    for name, total in budget.items():
        curve = [max(round(total * 0.0005), round(v)) for v in design.stage_curve(total, len(stages))]
        for index, attributes in enumerate(stages):
            if name in attributes:
                put(attributes[name], "value", curve[index] - (curve[index - 1] if index else 0) if index else curve[0])
    return len(stages)


def patch_byakugan(config) -> None:
    for attribute in fields(fields(fields(config)["stage1"])["attrs"]).values():
        name = fields(attribute)["type"]
        if name in BYAKUGAN:
            put(attribute, "value", BYAKUGAN[name])


def scale_eight_gates(root, factors: dict[str, float]) -> int:
    """Scale every gate and point value of the listed attributes; returns how many values changed."""
    mai_section, changed = root["Mai"], 0
    for list_id in list(fields(mai_section)):
        if not str(list_id).isdigit():
            continue
        lst = unpack(fields(mai_section)[list_id])
        mai = fields(lst).get("mai")
        if mai is None:
            continue
        for gate in fields(mai).values():
            gate_fields = fields(gate)
            holders = [gate] + list(fields(gate_fields["pts"]).values()) if "pts" in gate_fields else [gate]
            for holder in holders:
                values = fields(holder)
                factor = factors.get(str(values.get("attr")))
                if factor and isinstance(values.get("value"), (int, float)):
                    put(holder, "value", max(1, round(values["value"] * factor)))
                    changed += 1
        put(mai_section, list_id, story.pack(lst))
    return changed


def patch_strength(equip) -> None:
    strength = fields(equip)["strength"]
    for star in range(1, STRENGTH_STARS + 1):
        row = fields(strength).get(f"level{star}")
        if row is not None:
            put(row, "addRatio", round(100 * (star / STRENGTH_STARS) ** STRENGTH_EXPONENT))


def patch_extra_lines(equip) -> int:
    changed, plus = 0, fields(equip)["plus"]
    for stage_name in ("stage11", "stage12"):
        for part in fields(fields(plus)[stage_name]).values():
            for entry in fields(part).values():
                if fields(entry).get("type") in SCALED_LINE_TYPES:
                    put(entry, "valueFrom", round(fields(entry)["valueFrom"] * EXTRA_LINES_SCALE))
                    put(entry, "valueTo", round(fields(entry)["valueTo"] * EXTRA_LINES_SCALE))
                    changed += 1
    return changed


def patch_keepsake(root) -> None:
    cards = root["ZhuangBei"]
    record = unpack(fields(cards)[KEEPSAKE_ITEM])
    info = fields(record)["info"]
    values = dict(part.split(":") for part in str(fields(info)["addAttr"]).split(";") if ":" in part)
    values["atk"], values["maxhp"] = str(KEEPSAKE_ATTACK), str(KEEPSAKE_LIFE)
    put(info, "addAttr", ";".join(f"{name}:{value}" for name, value in values.items()))
    put(cards, KEEPSAKE_ITEM, story.pack(record))


def patch(raw: bytes, manifest: dict, gate_factors: dict[str, float]):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already applied")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    etc = fields(root["Etc"])
    report = {}
    for name, budget, setter in (("JieYin", JIE_YIN, set_totals), ("RouQuan", ROU_QUAN, set_steps)):
        config = unpack(etc[name])
        report[name] = setter(config, budget)
        put(root["Etc"], name, story.pack(config))
    byakugan = unpack(etc["Byakugan"])
    patch_byakugan(byakugan)
    put(root["Etc"], "Byakugan", story.pack(byakugan))
    report["八门"] = scale_eight_gates(root, gate_factors)
    equip = unpack(etc["EquipSystem"])
    patch_strength(equip)
    report["附加属性行"] = patch_extra_lines(equip)
    put(root["Etc"], "EquipSystem", story.pack(equip))
    patch_keepsake(root)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, report


def current_gate_totals() -> dict[str, int]:
    """What a full set of the eight gates gives now, by attribute (summing the point values)."""
    import fake_flash_server as game
    catalog, totals = game.GAME_DATA_CATALOG, {}
    for list_id in range(1, catalog.mai_max_list_id() + 1):
        mai = catalog.get_mai_list(list_id).get("mai")
        for gate in (mai.values() if isinstance(mai, dict) else ()):
            for point in (gate.get("pts") or {}).values():
                totals[point["attr"]] = totals.get(point["attr"], 0) + point["value"]
    return totals


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    totals = current_gate_totals()
    factors = {name: EIGHT_GATES[name] / totals[name] for name in EIGHT_GATES if totals.get(name)}
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, report = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")), factors)
    print("gate totals now", totals, "factors", {k: round(v, 2) for k, v in factors.items()}, report, "sha256", manifest["runtimeGameDataSha256"])
    if not apply:
        print("validated; use --apply to write")
        return
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
