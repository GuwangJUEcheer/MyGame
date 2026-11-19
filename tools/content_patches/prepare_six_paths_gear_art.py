"""Image-model briefs for the 27 level-150 六道 equipment icons (no API calls): three 3 x 3 sheets of nine icons each."""
import json

from prepare_four_war_zone_art import MODEL, ROOT

ART = ROOT / "output/imagegen/six-paths-gear"

ACCENTS = {1: "crimson red", 2: "azure blue", 3: "royal violet", 4: "jade green"}      # the four class variants

# One entry per icon, in row-major order of its sheet: (stem, what it is)
SHEETS = {
    "gear-sheet-1": [
        ("weapon-1", f"a Six Paths monk staff (magic-breaking rod) with a glowing orb head, {ACCENTS[1]} gems"),
        ("weapon-2", f"a Six Paths blowgun tube with ornate rings, {ACCENTS[2]} gems"),
        ("weapon-3", f"a Six Paths katana with a pearl-white blade and black-and-gold hilt, {ACCENTS[3]} glow"),
        ("weapon-4", f"a Six Paths folding war fan, white feathered ribs with black tomoe, {ACCENTS[4]} edge"),
        ("gloves", "a pair of Six Paths gauntlets in pearl white with black orb studs and orange-red ripple lines"),
        ("hat", "a Six Paths ninja straw hat in pearl white with gold trim and a black orb crest"),
        ("necklace", "a Six Paths necklace of nine black truth-seeking beads on a gold chain with a white pendant"),
        ("ring", "a Six Paths ring with an orange-red ripple-patterned gem set in white gold"),
        ("bracelet", "a Six Paths bracelet of white gold with black orb studs and a glowing orange ripple stone"),
    ],
    "gear-sheet-2": [
        ("bag", "a Six Paths ninja pouch bag in pearl white leather with a black orb clasp and gold trim"),
        ("cloak", "a flowing pearl-white Six Paths sage cloak with a high collar, black tomoe markings and an orange-red lining"),
        ("clothes-1", f"a Six Paths ninja tunic in pearl white with black orb patterns, {ACCENTS[1]} trim"),
        ("clothes-2", f"a Six Paths ninja tunic in pearl white with black orb patterns, {ACCENTS[2]} trim"),
        ("clothes-3", f"a Six Paths ninja tunic in pearl white with black orb patterns, {ACCENTS[3]} trim"),
        ("clothes-4", f"a Six Paths ninja tunic in pearl white with black orb patterns, {ACCENTS[4]} trim"),
        ("headband-1", f"a Six Paths forehead protector with a white metal plate and a black orb, {ACCENTS[1]} cloth band"),
        ("headband-2", f"a Six Paths forehead protector with a white metal plate and a black orb, {ACCENTS[2]} cloth band"),
        ("headband-3", f"a Six Paths forehead protector with a white metal plate and a black orb, {ACCENTS[3]} cloth band"),
    ],
    "gear-sheet-3": [
        ("headband-4", f"a Six Paths forehead protector with a white metal plate and a black orb, {ACCENTS[4]} cloth band"),
        ("belt-1", f"a Six Paths belt with a round white-gold buckle holding a black orb, {ACCENTS[1]} leather"),
        ("belt-2", f"a Six Paths belt with a round white-gold buckle holding a black orb, {ACCENTS[2]} leather"),
        ("belt-3", f"a Six Paths belt with a round white-gold buckle holding a black orb, {ACCENTS[3]} leather"),
        ("belt-4", f"a Six Paths belt with a round white-gold buckle holding a black orb, {ACCENTS[4]} leather"),
        ("shoes-1", f"a pair of Six Paths ninja boots in pearl white with gold trim, {ACCENTS[1]} soles"),
        ("shoes-2", f"a pair of Six Paths ninja boots in pearl white with gold trim, {ACCENTS[2]} soles"),
        ("shoes-3", f"a pair of Six Paths ninja boots in pearl white with gold trim, {ACCENTS[3]} soles"),
        ("shoes-4", f"a pair of Six Paths ninja boots in pearl white with gold trim, {ACCENTS[4]} soles"),
    ],
}

PROMPT = """Use case: stylized-concept
Asset type: a sheet of nine fantasy RPG equipment icons for a 2D ninja game, genuine alpha transparency.
Primary request: draw nine DIFFERENT game item icons arranged in a strict 3 columns by 3 rows grid. Theme: the legendary "Six Paths Sage" tier of Naruto-inspired ninja equipment: pearl white and silver with gold trim, black truth-seeking orb motifs, subtle orange-red ripple (Rinnegan) patterns and a soft sacred glow. Items in row-major order (left to right, top to bottom):
{items}
Style: polished painted game-item icon style like a mobile RPG inventory icon: rich colours, glossy highlights, a thin dark outline, a soft inner glow, high detail but a clean readable silhouette. Each item is drawn large, centered in its own equal cell (each cell about 341x341 pixels), fully inside its cell with an equal margin, all nine at the same visual scale.
Constraints: pure transparent background between and behind the items, no grid lines, no cell borders, no frames, no text, no labels, no numbers, no characters or hands, no cast shadows, no watermark. Transparent empty pixels must have zero alpha.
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
