"""白眼 gets a second stage, 转生眼, and the item that fills it, 六道精华.

  Etc.Byakugan stage2   attributes as the last 轮回眼 stage (life 1,800,000, attack 1,200,000, defence 550,000), 反弹 and 减免 at the cap of 20, dodge, crit and
                        attack speed twice the 白眼's. Breaking through from a full 白眼 is a 轮回眼-style stage-up: 10 轮回灵符 a try, the luck (祝福值) grows 1-3 with
                        every failure, no success below 900 and a certain one from 1000. The stage's bar then takes 700 六道精华.
  TeShuWuPin 15022015   六道精华, a plain material (use type empty), icon painted by movie_expansion/tools/essence_icon.py
  UISwf_BaiYan2.swf     the 转生眼 page's banner, from the supplied close-up (movie_expansion/tenseigan/eye.png)

World Bosses (level 80 and up) and 日向宁次 drop the essence (see the server: SIX_PATHS_ESSENCE_*). Run with --apply to write the live files (a backup must exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct
import sys
import zlib
from pathlib import Path

from PIL import Image

import build_byakugan_banner as banner_builder
import build_fire_temple_gameplay as story
import build_iwagakure_art as art
from gen_gear_icons import JPEG3, write_tags
from build_purple_susanoo import encode_jpeg3
from patch_tsuchikage_model import fields, obj, put, read_swf, unpack

LIVE = story.LIVE
GAME = Path(__file__).resolve().parents[2]
MARKER = "tenseigan-stage-v1"
CONFIG, STAGE, NAME = "Byakugan", "stage2", "转生眼"
RINNEGAN_TALISMAN, TALISMANS_PER_TRY = 16_000_062, 10
BLESSING = dict(zhufu_show=1000, zhufu_min=900, zhufu_max=1000, prob=1)
ESSENCE_ID, ESSENCE_TEMPLATE, ESSENCE_TO_FILL = 15_022_015, "15029001", 700
ATTRIBUTES = (
    ("maxhp", 1_800_000), ("atk", 1_200_000), ("def", 550_000),
    ("damage_reduce", 20), ("damage_reflect", 20),
    ("avd", 400), ("bsk", 200), ("atkspeed", 600),
)
ICON = GAME / "movie_expansion" / "essence_icon" / f"{ESSENCE_ID}.png"
EYE = GAME / "movie_expansion" / "tenseigan" / "eye.png"
BANNER_SWF = "swf/UISwf/UISwf_BaiYan2.swf"
BANNER_NAME = b"UISwf_BaiYan2"


def stage_config():
    return obj(
        name=NAME,
        attrs=obj(**{str(index): obj(type=kind, value=value) for index, (kind, value) in enumerate(ATTRIBUTES)}),
        stageUp=obj(needItemId=RINNEGAN_TALISMAN, needItemCnt=TALISMANS_PER_TRY, **BLESSING),
        levelUp=obj(itemId=ESSENCE_ID, maxItemCnt=ESSENCE_TO_FILL, gain="1"),
    )


def banner_swf() -> bytes:
    data = banner_builder.TEMPLATE.read_bytes()
    header, tags = read_swf(data)
    picture = banner_builder.build_banner(EYE)
    rebuilt = [(code, encode_jpeg3(struct.unpack_from("<H", payload)[0], picture) if code == JPEG3 else payload) for code, payload in tags]
    body = write_tags(header, rebuilt).replace(banner_builder.TEMPLATE_NAME, BANNER_NAME)
    return b"CWS" + data[3:4] + struct.pack("<I", len(body) + 8) + zlib.compress(body, 9)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    etc = fields(root["Etc"])
    byakugan = unpack(etc[CONFIG])
    materials = root["TeShuWuPin"]
    if STAGE in fields(byakugan) or str(ESSENCE_ID) in fields(materials):
        raise ValueError("stage or item already exists")
    put(byakugan, STAGE, stage_config())
    put(root["Etc"], CONFIG, story.pack(byakugan))
    essence = story.clone(unpack(fields(materials)[ESSENCE_TEMPLATE]))
    swf = f"TeShuWuPin_{ESSENCE_ID}_info"
    put(fields(essence)["info"], "icon", obj(value=obj(swfName=swf, className=f"{swf}_icon"), origin=obj(x=17, y=17), size=obj(height=34, width=34)))
    put(fields(essence)["info"], "slotMax", 32_767)
    put(materials, str(ESSENCE_ID), story.pack(essence))
    story.add_names(root, "TeShuWuPin", {ESSENCE_ID: dict(name="六道精华", desc="白眼突破到转生眼之后，用它来修炼转生眼。世界首领和日向宁次有几率掉落。", detaildesc="")})
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    swfs = {f"swf/TeShuWuPin/{swf}.swf": art.single_swf(Image.open(ICON).convert("RGBA"), f"{swf}_icon"), BANNER_SWF: banner_swf()}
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
