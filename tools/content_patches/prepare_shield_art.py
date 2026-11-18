"""Write the image-model briefs for five shield ninjutsu effects (no API calls): one animation sheet per shield."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "output/imagegen/shield-ninjutsu"
MODEL = "gpt-image-2.6-sunburst"
STYLE = ("original Naruto anime ninjutsu effect style: bold clean outline-free glowing cel-shaded energy, saturated colours, "
         "crisp readable shapes, NOT pixel art, NOT 3D render, NOT photoreal")

# stem -> (name, design)
SHIELDS = {
    "fire-ring": ("火遁·炎环盾",
                  "a protective barrier of fire: three concentric rings of orange-red and yellow flame orbiting around an empty centre, "
                  "tongues of fire licking outward, flying embers, a warm glow; it feels hot and punishing to touch"),
    "water-mirror": ("水遁·水镜盾",
                     "a protective barrier of water: a translucent clear-blue water sphere around an empty centre with a smooth glassy "
                     "rippling surface, white highlights, small floating bubbles and a few thin splashing streams; it feels calm and absorbing"),
    "thunder-cage": ("雷遁·雷光盾",
                     "a protective barrier of lightning: a hexagonal lattice cage of crackling blue-white electric arcs around an empty "
                     "centre, bright yellow-white sparks at the joints, snapping branching bolts; it feels fast and dangerous"),
    "wind-vortex": ("风遁·风旋盾",
                    "a protective barrier of wind: a tall swirling vortex of pale cyan and white air currents spiralling around an empty "
                    "centre, thin curved wind blades, drifting green leaves and dust; it feels light and slippery"),
    "rock-wall": ("土遁·岩壁盾",
                  "a protective barrier of earth: six angular sandstone-brown rock slabs rising and orbiting around an empty centre, "
                  "forming a rough protective shell, golden-brown dust and small pebbles; it feels heavy and solid"),
}


def main():
    (ART / "prompts").mkdir(parents=True, exist_ok=True)
    jobs, assets = [], []
    for stem, (name, design) in SHIELDS.items():
        prompt = f"""Use case: stylized-concept
Asset type: production 2D side-scrolling game skill effect animation sheet, genuine alpha transparency.
Primary request: newly draw the effect of the ninjutsu {name}: {design}. The effect surrounds an invisible character standing in the middle of each cell, so the centre of every frame stays empty and transparent (no person, no body, no face). The effect is about 190 pixels wide and 200 pixels tall in a 256 pixel cell.
Style: {STYLE}.
Layout: exactly FOUR equal columns by FOUR equal rows. Every cell exactly 256x256 pixels. EXACTLY one complete effect frame per cell; 16 frames total. Strict regular invisible grid. Keep every pixel of the effect within x=20..236 and y=14..242 of its cell. The effect is horizontally centred at x=128 in every cell and its lowest point is at about y=236. Animation read left-to-right, top-to-bottom. Row 1: four frames where the barrier forms and grows from small sparks into the full barrier. Row 2 and row 3: eight frames of the full barrier at the same size, each frame clearly different (rotating, pulsing, flickering) so it loops smoothly. Row 4: four frames where the barrier thins out, shrinks and fades away into a few sparks.
Constraints: same barrier design, size and palette in every cell. Pure transparent background between frames, no grid lines, no frame labels, no text, no borders, no floor, no cast shadow, no watermark, no characters. No clipping, nothing crossing into a neighbouring cell. Transparent empty pixels must have zero alpha, no coloured fog or vignette.
"""
        (ART / "prompts" / f"{stem}.txt").write_text(prompt, encoding="utf-8")
        jobs.append(dict(prompt=prompt, model=MODEL, size="1024x1024", quality="high", output_format="png",
                         background="transparent", out=f"{stem}.png"))
        assets.append(dict(stem=stem, name=name))
    (ART / "manifest.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
