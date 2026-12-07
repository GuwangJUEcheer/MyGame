"""Three more 柔拳 stages after 空天: 八卦空掌, 八卦空壁掌 and 八卦掌回天, each raised with its own secret scroll.

  Etc.RouQuan stage9-11   生命, 查克拉, 攻击, 防御 are 1.5 / 3 / 8 times the 空天 stage's; 攻速, 移速 and 暗器触发 grow by a fixed step (they are not
                          multiplied: eight times the 攻速 would be absurd); 反弹 and 减免 reach the cap of 20 (空天 has 10)
  TeShuWuPin 15033009-11  八卦空掌秘笈 (200 to fill the stage), 八卦空壁掌秘笈 (300), 八卦掌回天秘笈 (500): clones of the 空天秘笈 record,
                          the icons painted by movie_expansion/tools/scroll_icons.py (movie_expansion/scroll_icons/<id>.png)

Normal monsters drop the scrolls by level band (see the server: SOFT_FIST_BAND_DROPS). Run with --apply to write the live files (a backup must exist).
"""
from __future__ import annotations

import argparse
import copy
import hashlib
import json
import sys
from pathlib import Path

from PIL import Image

import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from patch_tsuchikage_model import fields, obj, put, unpack

LIVE = story.LIVE
GAME = Path(__file__).resolve().parents[2]
ICONS = GAME / "movie_expansion" / "scroll_icons"
MARKER = "soft-fist-stages-v1"
TEMPLATE_STAGE, TEMPLATE_ITEM = "stage8", "15033008"


class NewStage:
    def __init__(self, number: int, name: str, scroll_id: int, scroll_name: str, scrolls_to_fill: int, multiplier: float, speed_step: int, cap_value: int,
                 talisman_count: int, band: tuple[int, int]):
        self.number, self.name, self.scroll_id, self.scroll_name = number, name, scroll_id, scroll_name
        self.scrolls_to_fill, self.multiplier, self.speed_step, self.cap_value = scrolls_to_fill, multiplier, speed_step, cap_value
        self.talisman_count, self.band = talisman_count, band


STAGES = (
    NewStage(9, "柔拳-八卦空掌", 15_033_009, "八卦空掌秘笈", 200, 1.5, 1, 15, 25, (100, 120)),
    NewStage(10, "柔拳-八卦空壁掌", 15_033_010, "八卦空壁掌秘笈", 300, 3, 2, 18, 30, (121, 140)),
    NewStage(11, "柔拳-八卦掌回天", 15_033_011, "八卦掌回天秘笈", 500, 8, 4, 20, 40, (141, 180)),
)
SOFT_FIST_DROP_PERCENT = 6                    # the server: SOFT_FIST_BAND_DROP_PER_10K = 600
MULTIPLIED = frozenset({"maxhp", "maxmp", "atk", "def"})
STEPPED = {"atkspeed": 50, "wlkspeed": 25, "anqi_trigger": 5}           # the 空天 value plus this times the stage's speed_step (1, 2, 4)
CAPPED = frozenset({"damage_reflect", "damage_reduce"})


def stage_record(template, new: NewStage):
    record = copy.deepcopy(template)
    put(record, "name", new.name)
    for attribute in fields(fields(record)["attrs"]).values():
        kind, value = fields(attribute)["type"], int(fields(attribute)["value"])
        if kind in MULTIPLIED:
            put(attribute, "value", round(value * new.multiplier))
        elif kind in STEPPED:
            put(attribute, "value", value + STEPPED[kind] * new.speed_step)
        elif kind in CAPPED:
            put(attribute, "value", new.cap_value)
    put(fields(record)["levelUp"], "itemId", new.scroll_id)
    put(fields(record)["levelUp"], "maxItemCnt", new.scrolls_to_fill)
    put(fields(record)["levelUp"], "gain", band_label(new))
    put(fields(record)["stageUp"], "needItemCnt", new.talisman_count)
    return record


def band_label(new: NewStage) -> str:
    """The monster levels the panel names ("可通过击杀【100-120级】的怪物获得…"): the levels at which the scroll really drops."""
    low, high = new.band
    return f"{low}-{high}"


def scroll_strings(new: NewStage) -> dict:
    return dict(name=new.scroll_name, desc=f"击杀{band_label(new)}级的怪物（Boss除外），每只有{SOFT_FIST_DROP_PERCENT}%几率获得，使用后可以提升{new.name}的实力", detaildesc="")


def icon_swf(new: NewStage, name: str) -> bytes:
    return art.single_swf(Image.open(ICONS / f"{new.scroll_id}.png").convert("RGBA"), f"{name}_icon")


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    etc = fields(root["Etc"])
    config = unpack(etc["RouQuan"])
    scrolls = root["TeShuWuPin"]
    template_item = unpack(fields(scrolls)[TEMPLATE_ITEM])
    swfs, names = {}, {}
    for new in STAGES:
        if f"stage{new.number}" in fields(config) or str(new.scroll_id) in fields(scrolls):
            raise ValueError(f"stage or scroll {new.number}/{new.scroll_id} already exists")
        put(config, f"stage{new.number}", stage_record(fields(config)[TEMPLATE_STAGE], new))
        item = story.clone(template_item)
        swf = f"TeShuWuPin_{new.scroll_id}_info"
        put(fields(item)["info"], "icon", obj(value=obj(swfName=swf, className=f"{swf}_icon"), origin=obj(x=17, y=17), size=obj(height=34, width=34)))
        put(scrolls, str(new.scroll_id), story.pack(item))
        swfs[f"swf/TeShuWuPin/{swf}.swf"] = icon_swf(new, swf)
        names[new.scroll_id] = scroll_strings(new)
    put(root["Etc"], "RouQuan", story.pack(config))
    story.add_names(root, "TeShuWuPin", names)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, swfs


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, swfs = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"], sorted(swfs))
    if not apply:
        print("validated; use --apply to write")
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    sys.exit(main())
