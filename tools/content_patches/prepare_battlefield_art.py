"""Write the image-model briefs for the 四战战场 (no API calls): six backgrounds and eight skill effect sheets."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "output/imagegen/five-kage-battlefield"
MODEL = "gpt-image-2.6-sunburst"

BACKGROUND_STYLE = (
    "original Naruto anime environmental background style, hand-painted cel-animation setting, inked architectural detail, "
    "soft gouache surfaces, clear separation of distant planes, atmospheric depth. Match a side-view game rather than a "
    "perspective action illustration.")
BACKGROUND_COMPOSITION = (
    "broad panoramic landscape, distant scenery fills the ENTIRE image edge to edge, including the lower half. Small-scale "
    "architecture so it stays distant behind gameplay platforms. Soft contrast and low detail in the lower foreground. Keep the "
    "top 20 percent airy; never place a horizontal foreground ground plane, ledge, road, staircase, floating platform or playable "
    "floor into this image. Functional game platforms are a separate overlay.")
BACKGROUND_CONSTRAINTS = (
    "no people, no monsters, no text, no captions, no UI, no watermark, no scene border, no large foreground object. "
    "Full opaque painted background.")

# stem -> (map id, name, scene)
MAPS = {
    "allied-camp": (115010000, "联军营地",
        "The Allied Shinobi Forces camp of the Fourth Great Ninja War: a wide encampment of cream and blue canvas tents, tall poles with "
        "banners bearing the symbols of the five great nations (fire, water, lightning, wind, earth), wooden watchtowers, stacked supply "
        "crates and scroll racks, small campfires, a rocky plain with distant mountains under a pale dawn sky, solemn heroic mood."),
    "mizukage-field": (115020000, "水影战场",
        "A Land of Water battlefield: thick white mist rolling over a shallow grey-green marsh, broken stone walls and a ruined wooden pier "
        "half sunk in the water, drifting fog banks, a few dead trees, a pale silver sun, a cold quiet dangerous atmosphere."),
    "raikage-field": (115030000, "雷影战场",
        "A Land of Lightning battlefield: dark towering storm clouds with bright lightning bolts crackling across the sky, jagged black-blue "
        "cliffs, a bare cracked rocky plateau wet with rain, flashes of white light on the rocks, a violent electric atmosphere."),
    "hokage-field": (115040000, "火影战场",
        "A Land of Fire battlefield: an ancient giant forest of colossal moss-covered tree trunks and huge roots in the manner of the First "
        "Hokage Wood Release, shafts of green-gold sunlight through the canopy, ruined pieces of a village gate half overgrown, drifting leaves."),
    "kazekage-field": (115050000, "风影战场",
        "A Land of Wind battlefield: vast golden desert dunes with wind-blown sand streaming off the ridges, rocky mesas, a ruined "
        "sand-coloured fort far away, warm dusty haze under a bleached sky, a harsh dry atmosphere."),
    "tsuchikage-field": (115060000, "土影战场",
        "A Land of Earth battlefield: a red-brown rocky wasteland of terraced cliffs and shattered stone pillars, thick dust clouds drifting "
        "across the ground, distant Hidden Stone cylindrical towers carved into the mountains, a heavy amber light."),
}

EFFECT_STYLE = ("original Naruto anime ninjutsu effect style: bold glowing cel-shaded energy, saturated colours, crisp readable shapes, "
                "NOT pixel art, NOT 3D render, NOT photoreal")
# stem -> (skill name, design)
EFFECTS = {
    "sand-burial": ("砂瀑送葬",
        "a huge wave of golden-brown sand rising from the ground, curling up like a tidal wave and crashing down, grains flying; the "
        "wave is about 220 pixels wide and 230 tall, centred in the cell"),
    "sand-shield": ("砂之盾",
        "a protective dome of swirling golden sand around an empty centre, sand streams orbiting and a thick layered shell, drifting "
        "grains; about 200 pixels wide and 200 tall"),
    "sand-shuriken": ("砂手里剑",
        "a large four-bladed shuriken made of compressed golden sand spinning in place, a trail of sand grains behind it; about 190 "
        "pixels across, centred in the cell"),
    "dust-shield": ("尘盾",
        "a protective cube-shaped barrier of pale white-beige translucent dust energy around an empty centre, faceted glowing edges, "
        "fine dust particles drifting; about 200 pixels wide and 200 tall"),
    "dust-cube": ("尘遁·原界剥离",
        "three glowing translucent white cubes of Dust Release energy forming a triangle formation and expanding into one larger cube "
        "that pulses with bright light, fine particles disintegrating at the edges; about 210 pixels across, centred in the cell"),
    "titan-fist": ("怪力拳",
        "a shockwave of a monstrous-strength punch: a bright impact burst with radiating cracks and flying rock debris, a golden-white "
        "shock ring expanding outward; about 220 pixels across, centred in the cell"),
    "lightning-armor": ("雷遁铠",
        "a body-hugging armour of crackling blue-white lightning around an empty centre, bright jagged bolts running along a rounded "
        "shell, yellow-white sparks; about 190 pixels wide and 210 tall"),
    "acid-mist": ("溶遁雾",
        "a cloud of translucent pink-violet acid mist with bubbling droplets and dissolving wisps rising and spreading, faint skull-like "
        "swirls in the vapour; about 220 pixels wide and 200 tall"),
}

EFFECT_PROMPT = """Use case: stylized-concept
Asset type: production 2D side-scrolling game skill effect animation sheet, genuine alpha transparency.
Primary request: newly draw the effect of the ninjutsu {name}: {design}. No character, no person, no body, no face in any frame.
Style: {style}.
Layout: exactly FOUR equal columns by FOUR equal rows. Every cell exactly 256x256 pixels. EXACTLY one complete effect frame per cell; 16 frames total. Strict regular invisible grid. Keep every pixel of the effect within x=20..236 and y=14..242 of its cell. The effect is horizontally centred at x=128 in every cell and its lowest point is at about y=236. Animation read left-to-right, top-to-bottom. Row 1: four frames where the effect starts and grows. Row 2 and row 3: eight frames at full size, each frame clearly different so it loops. Row 4: four frames where it thins out, shrinks and fades away.
Constraints: same design, size and palette in every cell. Pure transparent background between frames, no grid lines, no frame labels, no text, no borders, no floor, no cast shadow, no watermark. No clipping, nothing crossing into a neighbouring cell. Transparent empty pixels must have zero alpha, no coloured fog or vignette.
"""

BACKGROUND_PROMPT = """Use case: stylized-concept
Asset type: newly painted background plate for a 2D side-scrolling Naruto ninja RPG.
Primary request: {scene}
Style: {style}
Composition: {composition}
Constraints: {constraints}
"""


def main():
    (ART / "prompts").mkdir(parents=True, exist_ok=True)
    jobs, assets = [], []

    def add(stem, name, prompt, size, transparent):
        (ART / "prompts" / f"{stem}.txt").write_text(prompt, encoding="utf-8")
        jobs.append(dict(prompt=prompt, model=MODEL, size=size, quality="high", output_format="png",
                         background="transparent" if transparent else "opaque", out=f"{stem}.png"))
        assets.append(dict(stem=stem, name=name, size=size, transparent=transparent))

    for stem, (map_id, name, scene) in MAPS.items():
        add(stem, name, BACKGROUND_PROMPT.format(scene=scene, style=BACKGROUND_STYLE, composition=BACKGROUND_COMPOSITION,
                                                 constraints=BACKGROUND_CONSTRAINTS), "1536x1024", False)
    for stem, (name, design) in EFFECTS.items():
        add(stem, name, EFFECT_PROMPT.format(name=name, design=design, style=EFFECT_STYLE), "1024x1024", True)

    (ART / "manifest.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
