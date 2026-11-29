"""Briefs for repainting the 准六道 (160) and 六道 (180) equipment icons with the image model (no API calls).

The first painted set gave every piece of a tier one colour and the pieces looked alike. The look asked for now is simple:
  weapons, necklace, ring, bracelet   real polished metal with a mirror-like luster and crisp white highlights
  everything worn                      a holy, sacred feel: pearl-white cloth with soft luminous folds and fine gold trim
  every piece                          its own small accent colour (the four class variants of a slot differ by it), minimal design

Same reference boards as prepare_top_tier_gear_art.py (the level 100 and 120 icons of the piece). Output: output/imagegen/six-paths-metal-holy.
Paint with generate_top_tier_gear_art.py --art-dir <that folder>; install with install_ai_gear_icons.py --art-dir <that folder> --steps 4 5.
"""
import json

import fake_flash_server as server
from gen_gear_icons import SOURCE_IDS
from prepare_four_war_zone_art import MODEL, ROOT
from prepare_top_tier_gear_art import SINGLE_PIECE, THIN_PARTS, board

ART = ROOT / "output/imagegen/six-paths-metal-holy"
TIERS = {
    4: dict(level=160, label="准六道", metal="cool polished silver-steel", cloth="cool pearl white with a faint ice-blue shade in the folds",
            trim="fine pale-silver and soft gold"),
    5: dict(level=180, label="六道", metal="bright polished white-gold", cloth="warm pearl white and ivory with a faint warm-gold glow in the folds",
            trim="fine bright gold"),
}
METAL_PARTS = frozenset({"1010", "1080", "1090", "1100"})           # weapons, necklace, ring, bracelet
ACCENTS = {                                                           # the small accent colour of a piece, by the last digit of its base id
    "1010": {1: "pale gold", 2: "sky blue", 3: "jade green", 4: "soft violet"},
    "1030": {1: "pale gold", 2: "sky blue", 3: "jade green", 4: "soft rose"},
    "1040": {1: "pale gold", 2: "sky blue", 3: "jade green", 4: "soft rose"},
    "1050": {1: "pale gold", 2: "sky blue", 3: "jade green", 4: "soft rose"},
    "1060": {1: "pale gold", 2: "sky blue", 3: "jade green", 4: "soft rose"},
}
SINGLE_ACCENT = {"1020": "sky blue", "1070": "jade green", "1080": "sapphire blue", "1090": "emerald green", "1100": "ruby red",
                 "1110": "soft rose", "1120": "sky blue"}
THIN_PARTS = {**THIN_PARTS}

METAL_RULE = ("Material: {metal}. The whole object (blade, shaft, chain, ring band, clasp, setting) must look like real solid polished metal with a "
              "mirror-like luster: crisp white specular highlights, a bright rim light, darker reflected shade, clean smooth forms. "
              "Never flat paint, cloth or paper.\n")
HOLY_RULE = ("Material and feel: sacred and pure. {cloth}; {trim} trim lines. Soft luminous folds, calm and holy like vestments of a "
             "sage, with at most one faint soft glow at the edge. Clean and minimal.\n")

PROMPT = """Use case: stylized-concept
Asset type: a single inventory equipment icon for a classic Chinese ninja fantasy RPG.
Primary request: draw {name} ({label} tier, level {level}) as a new icon of the same kind of object as the references.
Input images: Image 1 is a style and item-lineage reference board only: the older level 100 icon on the left and the level 120 icon on the right. Keep exactly their drawing style: simple, compact, bold clean silhouette, a thin crisp dark contour, a few broad readable colour planes, the same proportions. Do not copy the board, its background or its low resolution.
Subject: keep the design of the level 120 icon on the right as faithfully as possible: the same shape, silhouette, construction and details, drawn in the same style. Change only its material and colours as described below. {single}. It must be one object only.
{material}Accent: one small accent colour, {accent}, on a gem, a cord, a tassel or a trim line only; everything else stays in the metal or the pearl white. Do NOT paint the whole piece in the accent colour.
{thin}Design: minimal and elegant. Few clean shapes, no clutter, no ornate filigree, no jewels everywhere, no busy patterns, no sparkles, no glow clouds, nothing greasy.
Composition/framing: exactly ONE isolated object, centered, entirely visible with a narrow transparent margin, occupying 86 to 92 percent of the square canvas. It must read clearly when reduced to 34 by 34 pixels.
Scene/backdrop: fully transparent alpha background; no floor, shadow, checkerboard or colored tile.
Constraints: no text, no captions, no numbers, no hands or characters, no watermark, no second item, no contact sheet.
"""


def accent_of(base_id: int) -> str:
    slot = str(base_id)[:4]
    return ACCENTS[slot][base_id % 10] if slot in ACCENTS else SINGLE_ACCENT[slot]


def main() -> None:
    for folder in ("prompts", "references", "originals"):
        (ART / folder).mkdir(parents=True, exist_ok=True)
    catalog = server.GameDataCatalog(ROOT / "www/act_web_nya_208_isolated/dat/GameData.dat")
    manifest, jobs = [], []
    for base_id in SOURCE_IDS:
        reference = ART / "references" / f"{base_id:08d}.png"
        board(base_id).save(reference)
        slot = str(base_id)[:4]
        for step, tier in TIERS.items():
            item_id = base_id + 10 * step
            name = catalog.get_item_definition(item_id).name
            material = (METAL_RULE.format(metal=tier["metal"]) if slot in METAL_PARTS
                        else HOLY_RULE.format(cloth=tier["cloth"], trim=tier["trim"]))
            prompt = PROMPT.format(name=name, label=tier["label"], level=tier["level"], material=material, accent=accent_of(base_id),
                                   single=SINGLE_PIECE.get(slot, "one single piece of equipment"), thin=THIN_PARTS.get(slot, ""))
            (ART / "prompts" / f"{item_id:08d}.txt").write_text(prompt, encoding="utf-8")
            manifest.append(dict(id=item_id, name=name, base_id=base_id, level=tier["level"],
                                 reference=str(reference.relative_to(ROOT)),
                                 swf=f"www/act_web_nya_208_isolated/swf/ZhuangBei/ZhuangBei_{item_id:08d}_info.swf"))
            jobs.append(dict(id=item_id, model=MODEL, size="1024x1024", quality="medium", output_format="png",
                             background="transparent", reference=str(reference), prompt=prompt))
    (ART / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} briefs under {ART}")


if __name__ == "__main__":
    main()
