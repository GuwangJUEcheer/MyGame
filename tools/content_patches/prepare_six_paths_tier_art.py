"""Image-model briefs for the 27 level-160 六道 equipment icons, the tier above 超影 (no API calls):
three 3 x 3 sheets of nine icons each.

The look asked for: mysterious and powerful, simple and elegant, pleasing to a human eye, in LIGHT colours only: soft sky
blue, white, light grey and pale gold / yellow. The four class variants differ by a small accent colour inside that palette.
"""
import json

from prepare_four_war_zone_art import MODEL, ROOT

ART = ROOT / "output/imagegen/six-paths-tier"

ACCENTS = {1: "pale gold", 2: "sky blue", 3: "light silver-grey", 4: "ice white-blue"}      # the four class variants

# One entry per icon, in row-major order of its sheet: (stem, what it is)
SHEETS = {
    "tier-sheet-1": [
        ("weapon-1", f"a Six Paths monk staff, a slim white shaft with a floating luminous orb above its head, {ACCENTS[1]} light"),
        ("weapon-2", f"a Six Paths blowgun tube, slender and pearl white with fine ring lines, {ACCENTS[2]} glow"),
        ("weapon-3", f"a Six Paths katana, a clean white-silver blade with a slim hilt, {ACCENTS[3]} tassel"),
        ("weapon-4", f"a Six Paths folding war fan, white feather ribs with a single soft ring mark, {ACCENTS[4]} edge"),
        ("gloves", "a pair of Six Paths gauntlets in white and light grey with thin pale-gold lines"),
        ("hat", "a Six Paths ninja straw hat in white with a pale-gold rim and one soft glowing ring mark"),
        ("necklace", "a Six Paths necklace: a fine pale-gold chain holding nine tiny floating pearls around a white pendant"),
        ("ring", "a Six Paths ring in white gold with one calm sky-blue gem carrying a faint ripple pattern"),
        ("bracelet", "a Six Paths bracelet of white gold and pearl with a soft glowing pale-blue ripple stone"),
    ],
    "tier-sheet-2": [
        ("bag", "a Six Paths ninja pouch bag in soft white leather with a pale-gold clasp"),
        ("cloak", "a flowing white Six Paths sage cloak with a high collar, light grey shading and a pale-gold inner lining"),
        ("clothes-1", f"a Six Paths ninja tunic in white with a faint ring pattern, {ACCENTS[1]} trim"),
        ("clothes-2", f"a Six Paths ninja tunic in white with a faint ring pattern, {ACCENTS[2]} trim"),
        ("clothes-3", f"a Six Paths ninja tunic in white with a faint ring pattern, {ACCENTS[3]} trim"),
        ("clothes-4", f"a Six Paths ninja tunic in white with a faint ring pattern, {ACCENTS[4]} trim"),
        ("headband-1", f"a Six Paths forehead protector with a clean white metal plate, {ACCENTS[1]} cloth band"),
        ("headband-2", f"a Six Paths forehead protector with a clean white metal plate, {ACCENTS[2]} cloth band"),
        ("headband-3", f"a Six Paths forehead protector with a clean white metal plate, {ACCENTS[3]} cloth band"),
    ],
    "tier-sheet-3": [
        ("headband-4", f"a Six Paths forehead protector with a clean white metal plate, {ACCENTS[4]} cloth band"),
        ("belt-1", f"a Six Paths belt with a round white-gold buckle holding a small pearl, {ACCENTS[1]} leather"),
        ("belt-2", f"a Six Paths belt with a round white-gold buckle holding a small pearl, {ACCENTS[2]} leather"),
        ("belt-3", f"a Six Paths belt with a round white-gold buckle holding a small pearl, {ACCENTS[3]} leather"),
        ("belt-4", f"a Six Paths belt with a round white-gold buckle holding a small pearl, {ACCENTS[4]} leather"),
        ("shoes-1", f"a pair of Six Paths ninja boots in white with pale-gold trim, {ACCENTS[1]} soles"),
        ("shoes-2", f"a pair of Six Paths ninja boots in white with pale-gold trim, {ACCENTS[2]} soles"),
        ("shoes-3", f"a pair of Six Paths ninja boots in white with pale-gold trim, {ACCENTS[3]} soles"),
        ("shoes-4", f"a pair of Six Paths ninja boots in white with pale-gold trim, {ACCENTS[4]} soles"),
    ],
}

PROMPT = """Use case: stylized-concept
Asset type: a sheet of nine fantasy RPG equipment icons for a 2D ninja game, genuine alpha transparency.
Primary request: draw nine DIFFERENT game item icons arranged in a strict 3 columns by 3 rows grid. Theme: the legendary, mysterious "Six Paths" top tier of Naruto-inspired ninja equipment. The mood is calm, powerful and mysterious, with simple elegant design: few clean shapes, graceful curves, a single soft glow per item, and tiny floating orbs or a faint ring ripple as the only decoration.
Colour: LIGHT colours only: soft sky blue, white, light grey and pale gold / yellow. No black, no dark red, no dark purple, no heavy dark areas; shading is done with light grey and pale blue so every icon looks bright and airy.
{items}
Style: polished painted game-item icon style like a mobile RPG inventory icon: glossy highlights, a thin soft grey-blue outline, a gentle inner glow, a clean readable silhouette, pleasing to the human eye, not busy, not cluttered. Each item is drawn large, centered in its cell.
Constraints: pure transparent background between and behind the items, no grid lines, no cell borders, no frames, no text, no labels, no numbers, no characters or hands, no cast shadows, no watermark. Transparent empty pixels must stay fully transparent (alpha 0), no haze, no glow spilling across the cells.
"""


def main():
    (ART / "prompts").mkdir(parents=True, exist_ok=True)
    (ART / "originals").mkdir(exist_ok=True)
    jobs, assets = [], []
    for stem, items in SHEETS.items():
        listing = "\n".join(f"{index}. {text}" for index, (_, text) in enumerate(items, 1))
        prompt = PROMPT.format(items=listing)
        (ART / "prompts" / f"{stem}.txt").write_text(prompt, encoding="utf-8")
        jobs.append(dict(prompt=prompt, model=MODEL, size="1024x1024", quality="high", output_format="png",
                         background="transparent", out=f"{stem}.png"))
        assets.append(dict(sheet=stem, icons=[name for name, _ in items]))
    (ART / "manifest.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
