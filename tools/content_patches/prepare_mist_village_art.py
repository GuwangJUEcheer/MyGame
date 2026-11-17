"""Write the image-model briefs for 雾隐村 (Hidden Mist Village): three new monsters and one background (no API calls)."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "output/imagegen/mist-village"
MODEL = "gpt-image-2.6-sunburst"   # the model of the earlier redraws
STYLE = ("clean hand-drawn cel animation in the original Naruto anime style, clear dark ink outline, simple two-tone cel "
         "shading, cool blue-grey and teal Hidden Mist palette. Crisp readable small game sprites, NOT pixel art, NOT 3D, "
         "NOT photoreal, NOT a character concept poster.")

# (template id, name, stem, design, runtime sprite height)
MOBS = [
    (1000059, "雾隐刀客", "mist-swordsman",
     "A Hidden Mist swordsman: stocky ninja with a lower-face bandage, Kirigakure forehead protector with the four-wave village "
     "emblem, grey-blue flak jacket, bare bandaged forearms, a huge cleaver-like sword carried in both hands. Water Release: his "
     "attack swings the sword and throws a crescent blade of water.", 118),
    (1000060, "雾隐幻术师", "mist-illusionist",
     "A Hidden Mist ninja in a hooded grey-blue cloak with Kirigakure forehead protector, thin and agile, hands held in hand "
     "seals. Water Release: his attack forms seals and sends out a coiling water dragon of clear blue water; a faint mist swirls "
     "around his feet.", 112),
    (1000061, "鲛弹鲨", "bullet-shark",
     "A Water Release shark bullet in the manner of Kisame's technique: a compact sleek blue-grey shark with a pale belly, rows of "
     "sharp teeth, small fins, a body that ripples like living water, floating in the air in side profile. It has no ninja "
     "equipment. Its attack lunges forward with its jaws open, trailing water.", 96),
]
MAP = (112050000, "雾隐村", "mist-village",
       "Kirigakure, the Village Hidden in the Mist, in the Land of Water: a calm grey-green bay wrapped in thick white mist, "
       "wooden stilt houses and docks with blue-grey tiled roofs, tall narrow watch towers hung with banners bearing the four-wave "
       "Hidden Mist emblem, small ninja boats moored far away, dark pine-covered islands fading into fog, pale silver-blue sky.")


def main():
    (ART / "prompts").mkdir(parents=True, exist_ok=True)
    jobs, assets = [], []

    def add(stem, name, prompt, size, transparent, **extra):
        (ART / "prompts" / f"{stem}.txt").write_text(prompt + "\n", encoding="utf-8")
        jobs.append(dict(prompt=prompt, model=MODEL, size=size, quality="high", output_format="png",
                         background="transparent" if transparent else "opaque", out=f"{stem}.png"))
        assets.append(dict(stem=stem, name=name, size=size, transparent=transparent, **extra))

    for mob, name, stem, design, height in MOBS:
        add(stem, name, f"""Use case: stylized-concept
Asset type: production 2D side-scrolling game animation sprite sheet, genuine alpha transparency.
Primary request: newly draw {name}; an original Naruto-anime-inspired Hidden Mist enemy. {design}
Style: {STYLE}
Layout: exactly FOUR equal columns by FOUR equal rows. Every cell exactly 256x256 pixels. EXACTLY one complete full-body pose per cell; 16 poses total. Strict regular invisible grid. Keep all pixels of each pose within x=24..232 and y=20..232 of its cell, including effects. Same character size and same ground anchor in every cell. All poses face LEFT in side view, slightly three-quarter only to show the face. Feet (or the lowest point of the body) at cell y=230. Animation sequence read left-to-right, top-to-bottom. Row 1: four consecutive idle/breathing frames. Row 2: four consecutive movement frames, a complete readable looping walk or swim cycle. Row 3: four consecutive attack frames: anticipation, wind-up, strike with the water technique, recovery. Row 4: cell 1 is a hit reaction; cells 2, 3, 4 are consecutive defeat frames: recoil, collapse, completely defeated.
Constraints: retain identity, clothing, anatomy and palette in all cells; show real pose changes, not identical copies. Pure transparent background between sprites, no grid lines, no frame labels, no text, no borders, no cast ground shadows, no floor, no watermark. No clipping, no overlapping adjacent cells, no multiple characters in one cell. Transparent empty pixels must have zero alpha, no colored fog or vignette behind sprites.
""", "1024x1024", True, kind="mob", id=mob, runtime_height=height)

    map_id, name, stem, scene = MAP
    add(stem, name, f"""Use case: stylized-concept
Asset type: newly painted background plate for a 2D side-scrolling Naruto ninja RPG.
Primary request: {scene}
Style: original Naruto anime environmental background style, hand-painted cel-animation setting, inked architectural detail, soft watercolor/gouache surfaces, cool blue-grey and teal Hidden Mist palette, clear separation of distant planes, atmospheric fog layers. Match a side-view game rather than a perspective action illustration.
Composition: broad panoramic landscape, distant scenery fills the ENTIRE image edge to edge, including the lower half. Small-scale architecture so it stays distant behind gameplay platforms. Soft atmospheric contrast and low detail in the lower foreground. Keep the top 20 percent airy, the middle layered stilt village and islands, the lower 40 percent calm misty water; never place a horizontal foreground ground plane, ledge, road, staircase, floating platform or playable floor into this image. Functional game platforms are a separate overlay.
Constraints: no people, no monsters, no text, no captions, no UI, no watermark, no scene border, no large foreground object. Distinct Naruto Hidden Mist visual vocabulary; do not include Leaf Village symbols, modern vehicles or skyscrapers. Full opaque painted background.
""", "1536x1024", False, kind="map", id=map_id)

    (ART / "manifest.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
