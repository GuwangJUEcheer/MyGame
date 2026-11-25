"""Briefs for repainting the 超影 (150) and 六道 (160) equipment icons with the image model (no API calls).

Each of the 27 base pieces gets one reference board: its level-100 and level-120 icons side by side, the style to keep. The look asked
for: simple and beautiful like those two, one single piece (one gauntlet, one boot), a ninja feel, nothing greasy or over-decorated.
"""
import argparse
import json

from PIL import Image

import fake_flash_server as server
from gen_gear_icons import SOURCE_IDS, SWF_DIR, original_icon
from prepare_four_war_zone_art import MODEL, ROOT

ART = ROOT / "output/imagegen/top-tier-gear"
FINAL_ART = ROOT / "output/imagegen/top-tier-gear-180"
TIERS = {
    3: dict(level=150, label="超影", metal="polished silver-steel", look="deep crimson and near-black cloth or lacquer with thin silver trim; a single small restrained ember-red accent",
               look_no_black="rich crimson red with white-silver and thin gold trim; black is NOT a main colour (at most a tiny dark detail), the piece reads as red and silver"),
    4: dict(level=160, label="准六道", metal="bright white-gold and silver", look="clean white and pale gold with a faint cool grey shade; one calm soft glow, a faint ring pattern at most"),
    5: dict(level=180, label="六道", metal="polished gold and white-gold", look="warm white with soft egg-yolk yellow, and fine gold edge lines along every rim and seam; calm, final and quietly supreme. Only white, egg-yolk yellow and gold: NO black, NO dark grey, NO dark red, NO dark body colours; the yellow is a gentle yolk yellow, never harsh or neon"),
}
BLACK_ALLOWED = frozenset({"1030", "1060", "1070", "1110", "1120"})   # clothes, shoes, hat, bag, cloak; every other piece avoids black as its main colour
THIN_RING = "The ring band must be slender and thin: a fine delicate band, never chunky or thick.\n"
THIN_PARTS = {"1090": THIN_RING, "1100": THIN_RING}
METAL_PARTS = frozenset({"1080", "1090", "1100"})      # necklace and the two rings: the references show them as solid metal
METAL_RULE = ("Material: real {metal} metal. The chain links, the ring band, the clasp and the settings must look like solid, weighty metal "
              "with crisp specular highlights, a bright rim light and darker reflected shade, exactly like the metal parts of the references; "
              "never flat paint, cloth, ribbon or paper. Keep it simple: smooth clean metal forms.\n")
SINGLE_PIECE = {"1020": "ONE single gauntlet (a single hand piece, never a pair)", "1060": "ONE single boot (never a pair)"}
BOARD_SCALE = 8

PROMPT = """Use case: stylized-concept
Asset type: a single inventory equipment icon for a classic Chinese ninja fantasy RPG.
Primary request: draw {name} ({label} tier, level {level}) as a new icon of the same kind of object as the references.
Input images: Image 1 is a style and item-lineage reference board only: the older level 100 icon on the left and the level 120 icon on the right. Keep exactly their drawing style: simple, compact, bold clean silhouette, a thin crisp dark contour, a few broad readable colour planes, gentle highlights, the same proportions and level of detail. Do not copy the board, its background or its low resolution.
Subject: the same object type and construction as the level 120 icon on the right, {single}. It must be one object only.
Tier colours: {look}.
Line work: thin and delicate like the references, where chains, cords, straps, rims and trims are drawn as fine slim lines. No thick outlines, no chunky bands, no heavy rims, no bulky plates, no clutter of small parts; few clean lines and calm shapes.
{material}Feel: a ninja's gear: sleek, light, practical, quietly powerful. Simple and elegant; at most one small tasteful fitting more than the references. NOT ornate, NOT greasy or glossy, no heavy gold filigree, no jewels everywhere, no busy patterns, no sparkles, no glow clouds.
Composition/framing: exactly ONE isolated object, centered, entirely visible with a narrow transparent margin, occupying 86 to 92 percent of the square canvas. It must read clearly when reduced to 34 by 34 pixels.
Scene/backdrop: fully transparent alpha background; no floor, shadow, checkerboard or colored tile.
Constraints: no text, no captions, no numbers, no hands or characters, no watermark, no second item, no contact sheet.
"""


def reference_ids(base_id):
    older = [candidate for candidate in (base_id - 20,) if (SWF_DIR / f"ZhuangBei_{candidate:08d}_info.swf").exists()]
    if not older:
        raise ValueError(f"No level 100 icon for {base_id}")
    return older[0], base_id


def board(base_id):
    icons = [original_icon(item_id).resize((34 * BOARD_SCALE,) * 2, Image.NEAREST) for item_id in reference_ids(base_id)]
    sheet = Image.new("RGBA", (34 * BOARD_SCALE * 2 + 24, 34 * BOARD_SCALE + 16), (222, 222, 226, 255))
    for index, icon in enumerate(icons):
        sheet.alpha_composite(icon, (8 + index * (34 * BOARD_SCALE + 8), 8))
    return sheet.convert("RGB")


def main(steps=(3, 4), art=ART):
    for folder in ("prompts", "references", "originals"):
        (art / folder).mkdir(parents=True, exist_ok=True)
    catalog = server.GameDataCatalog(ROOT / "www/act_web_nya_208_isolated/dat/GameData.dat")
    manifest, jobs = [], []
    for base_id in SOURCE_IDS:
        reference = art / "references" / f"{base_id:08d}.png"
        board(base_id).save(reference)
        for step, tier in ((step, TIERS[step]) for step in steps):
            item_id = base_id + 10 * step
            name = catalog.get_item_definition(item_id).name
            prompt = PROMPT.format(name=name, label=tier["label"], level=tier["level"], look=tier["look"] if str(base_id)[:4] in BLACK_ALLOWED else tier.get("look_no_black", tier["look"]),
                                   single=SINGLE_PIECE.get(str(base_id)[:4], "one single piece of equipment"),
                                   material=(METAL_RULE.format(metal=tier["metal"]) if str(base_id)[:4] in METAL_PARTS else "") + THIN_PARTS.get(str(base_id)[:4], ""))
            (art / "prompts" / f"{item_id:08d}.txt").write_text(prompt, encoding="utf-8")
            manifest.append(dict(id=item_id, name=name, base_id=base_id, level=tier["level"],
                                 reference=str(reference.relative_to(ROOT)),
                                 swf=f"www/act_web_nya_208_isolated/swf/ZhuangBei/ZhuangBei_{item_id:08d}_info.swf"))
            jobs.append(dict(id=item_id, model=MODEL, size="1024x1024", quality="high", output_format="png",
                             background="transparent", reference=str(reference), prompt=prompt))
    (art / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (art / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} briefs under {art}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--final", action="store_true", help="the level-180 六道 set, into its own folder")
    main(*((5,), FINAL_ART) if parser.parse_args().final else ())
