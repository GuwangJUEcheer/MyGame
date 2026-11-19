"""Write the image-model briefs for the 四战 zone beyond the Kage arenas (no API calls):
three backgrounds, five level-170 monsters and the two skill effects of 宇智波带土."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "output/imagegen/four-war-zone"
MODEL = "gpt-image-2.6-sunburst"

BACKGROUND_PROMPT = """Use case: stylized-concept
Asset type: newly painted background plate for a 2D side-scrolling Naruto ninja RPG.
Primary request: {scene}
Style: original Naruto anime environmental background style, hand-painted cel-animation setting, soft gouache surfaces, clear separation of distant planes, atmospheric depth. Match a side-view game rather than a perspective action illustration.
Composition: broad panoramic landscape, distant scenery fills the ENTIRE image edge to edge, including the lower half. Small-scale architecture so it stays distant behind gameplay platforms. Soft contrast and low detail in the lower foreground. Keep the top 20 percent airy; never place a horizontal foreground ground plane, ledge, road, staircase, floating platform or playable floor into this image. Functional game platforms are a separate overlay.
Constraints: no people, no monsters, no text, no captions, no UI, no watermark, no scene border, no large foreground object. Full opaque painted background.
"""

MONSTER_PROMPT = """Use case: stylized-concept
Asset type: production 2D side-scrolling game animation sprite sheet, genuine alpha transparency.
Primary request: newly draw {name}; an original Naruto-anime-inspired enemy of the Fourth Great Ninja War. {design}
Style: clean hand-drawn cel animation in the original Naruto anime style, clear dark ink outline, simple two-tone cel shading, {palette}. Crisp readable small game sprites, NOT pixel art, NOT 3D, NOT photoreal, NOT a character concept poster.
Layout: exactly FOUR equal columns by FOUR equal rows. Every cell exactly 256x256 pixels. EXACTLY one complete full-body pose per cell; 16 poses total. Strict regular invisible grid. Keep all pixels of each pose within x=24..232 and y=20..232 of its cell, including effects. Same character size and same ground anchor in every cell. All poses face LEFT in side view, slightly three-quarter only to show the face. Feet (or the lowest point of the body) at cell y=230. Animation sequence read left-to-right, top-to-bottom. Row 1: four consecutive idle/breathing frames. Row 2: four consecutive movement frames, a complete readable looping walk or float cycle. Row 3: four consecutive attack frames: anticipation, wind-up, strike, recovery. Row 4: cell 1 is a hit reaction; cells 2, 3, 4 are consecutive defeat frames: recoil, collapse, completely defeated.
Constraints: retain identity, clothing, anatomy and palette in all cells; show real pose changes, not identical copies. Pure transparent background between sprites, no grid lines, no frame labels, no text, no borders, no cast ground shadows, no floor, no watermark. No clipping, no overlapping adjacent cells, no multiple characters in one cell. Transparent empty pixels must have zero alpha, no colored fog or vignette behind sprites.
"""

EFFECT_PROMPT = """Use case: stylized-concept
Asset type: production 2D side-scrolling game skill effect animation sheet, genuine alpha transparency.
Primary request: newly draw the effect of the ninjutsu {name}: {design}. No character, no person, no body, no face in any frame.
Style: original Naruto anime ninjutsu effect style: bold glowing cel-shaded energy, saturated colours, crisp readable shapes, NOT pixel art, NOT 3D render, NOT photoreal.
Layout: exactly FOUR equal columns by FOUR equal rows. Every cell exactly 256x256 pixels. EXACTLY one complete effect frame per cell; 16 frames total. Strict regular invisible grid. Keep every pixel of the effect within x=20..236 and y=14..242 of its cell. The effect is horizontally centred at x=128 in every cell and its lowest point is at about y=236. Animation read left-to-right, top-to-bottom. Row 1: four frames where the effect starts and grows. Row 2 and row 3: eight frames at full size, each frame clearly different so it loops. Row 4: four frames where it thins out, shrinks and fades away.
Constraints: same design, size and palette in every cell. Pure transparent background between frames, no grid lines, no frame labels, no text, no borders, no floor, no cast shadow, no watermark. No clipping, nothing crossing into a neighbouring cell. Transparent empty pixels must have zero alpha, no coloured fog or vignette.
"""

# stem -> (map id, name, scene)
MAPS = {
    "front-line": (115080000, "联军前线",
        "The front line of the Fourth Great Ninja War: churned-up earth with huge craters, burning wrecked wooden barricades, torn banners of "
        "the five nations lying in the mud, thick black smoke rising, a heavy grey-orange sky, a bleak ruined plain."),
    "tree-roots": (115090000, "神树之根",
        "The roots of the Divine Tree: colossal pale grey-violet roots as thick as hills sprawling across a dark plain under a cold moonlit "
        "sky, glowing violet spores drifting upward, twisted bark textures, an eerie silent atmosphere."),
    "kamui-space": (115100000, "神威空间",
        "The Kamui dimension: a vast surreal space of huge floating cracked grey stone blocks and ruined walls in a violet-black void, "
        "faint swirling spiral patterns in the dark, thin red and violet light leaking between the blocks, an unreal lonely atmosphere."),
}

# stem -> (monster id, name, palette, design, runtime sprite height)
MONSTERS = {
    "white-zetsu": (1000062, "白绝", "pale white and soft green palette",
        "A White Zetsu clone soldier: a pale white plant-like humanoid with smooth featureless skin, hollow black eyes, a leaf-like hood "
        "opening around the head, slim strong arms. Its attack lunges and slashes with clawed arm blades.", 118),
    "tree-root-beast": (1000063, "神树根兽", "ash grey and violet palette",
        "A beast woven from the roots of the Divine Tree: gnarled pale grey-violet roots coiling into a hunched creature with a glowing "
        "violet bulb eye in its chest and several thick root tentacles. Its attack slams the root tentacles down and bursts spores.", 126),
    "edo-tensei-ninja": (1000064, "秽土转生忍者", "dull grey and dark navy palette",
        "A revived ninja of the Edo Tensei: grey skin with fine dark cracks, black eyes with small white pupils, a tattered shinobi outfit "
        "and a scratched forehead protector, calm and lifeless. Its attack forms hand seals and breathes a Fire Release fireball.", 118),
    "spiral-mask-soldier": (1000065, "漩涡面具兵", "black and orange palette",
        "A masked soldier: a black hooded cloak, an orange spiral-patterned mask with a single eye hole, a long chain with a kunai. Its "
        "attack flickers out and in as if warping through space and slashes with the kunai.", 116),
    "truth-seeking-orb": (1000066, "求道玉", "glossy black and violet palette",
        "A Truth-Seeking Orb: a floating glossy pure-black sphere with a faint violet glow and ripples across its surface, two small "
        "satellite orbs circling it. Its attack swells and fires a black beam.", 96),
}

EFFECTS = {
    "kamui": ("神威",
        "a swirling spiral vortex of violet-black dimensional energy with thin red-violet streaks, wrapping around an empty centre where a "
        "body would stand, bits of space warping and tearing; about 200 pixels wide and 210 tall"),
    "truth-seeking-orbs": ("求道玉",
        "five glossy black truth-seeking orbs flying in and bursting into an expanding violet-black shockwave with a dark glowing core and "
        "flying fragments; about 220 pixels across, centred in the cell"),
}


def main():
    (ART / "prompts").mkdir(parents=True, exist_ok=True)
    (ART / "originals").mkdir(exist_ok=True)
    jobs, assets = [], []

    def add(stem, name, prompt, size, transparent, **extra):
        (ART / "prompts" / f"{stem}.txt").write_text(prompt, encoding="utf-8")
        jobs.append(dict(prompt=prompt, model=MODEL, size=size, quality="high", output_format="png",
                         background="transparent" if transparent else "opaque", out=f"{stem}.png"))
        assets.append(dict(stem=stem, name=name, size=size, transparent=transparent, **extra))

    for stem, (map_id, name, scene) in MAPS.items():
        add(stem, name, BACKGROUND_PROMPT.format(scene=scene), "1536x1024", False, kind="map", id=map_id)
    for stem, (mob_id, name, palette, design, height) in MONSTERS.items():
        add(stem, name, MONSTER_PROMPT.format(name=name, design=design, palette=palette), "1024x1024", True,
            kind="mob", id=mob_id, runtime_height=height)
    for stem, (name, design) in EFFECTS.items():
        add(stem, name, EFFECT_PROMPT.format(name=name, design=design), "1024x1024", True, kind="effect")

    (ART / "manifest.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
