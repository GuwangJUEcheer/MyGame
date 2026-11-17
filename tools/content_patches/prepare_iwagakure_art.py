"""Write the image-model briefs for the Land of Earth redraw (no API calls)."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "output/imagegen/iwagakure"
MODEL = "gpt-image-2.6-sunburst"  # Same model as the installed equipment redraw.
MOBS = [
    (1000049, 1000019, "岩甲土蛊", "earth-beetle", "A squat armored earth beetle, heavy interlocking sandstone carapace, small black legs, reddish stone horn, subtle amber chakra seams. A believable summoned Earth Release insect, not a mechanical robot.", 112),
    (1000050, 1000020, "磐岩之蝎", "rock-scorpion", "A low broad rock scorpion, two chiselled sandstone pincers, segmented tail curling above its back, dark rust plates, small ochre chakra seal on its forehead. Keep its claws and tail readable in silhouette.", 118),
    (1000051, 1000022, "岩犬傀儡", "stone-hound", "A lean canine ninja puppet carved from angular reddish stone, exposed dark joints, Hidden Stone forehead protector, thick rope collar, small scroll strapped to its back, pointed ears. Four canine legs, a canine face and tail.", 132),
    (1000052, 1000023, "石镜傀儡", "mirror-golem", "A compact humanoid stone guardian assembled from layered sandstone slabs, broad shoulders, carved Iwagakure ninja forehead protector, a smoky polished mirror-like chest plate surrounded by sealing marks, heavy stone fists. Two arms and two legs, distinctive bulky outline.", 138),
    (1000053, 1000025, "熔岩蜘蛛", "lava-spider", "A low eight-legged volcanic spider, black basalt abdomen with fine orange magma cracks, rust-red armored head, short sharp fangs, subtle lava chakra glow. Eight clearly separated legs, no oversized fire cloud.", 123),
    (1000054, 1000026, "炎岩雷鸟", "ember-thunderbird", "A summoned rock-plumed hawk, angular sandstone feathers, russet wings with amber tips and restrained yellow lightning chakra, fierce dark eyes, small Iwagakure forehead protector. Hovering in profile with wings that articulate clearly.", 138),
    (2100024, 2100023, "土影·大野木", "onoki", "Onoki, the Third Tsuchikage from Naruto: very short elderly man, bald crown, wispy white hair at the sides, long white moustache, large rounded red nose, stern face, dark red-brown tunic, greenish-grey sleeveless stone-village flak jacket, dark trousers and shinobi sandals. No Kage hat. Hunched but powerful, floating slightly; recognizable original anime proportions adapted to a small side-scrolling game sprite. Dust Release: a small brilliant white translucent cube between both hands in attack2; Earth Release stone strike in attack1.", 158),
]
MAPS = [
    (113010000, "土之国大门", "earth-gate", "A monumental Iwagakure village entrance carved into rust-red cliffs, cylindrical terraced rock buildings set into mountains, a broad stone arch with the Hidden Stone double-rock emblem, hanging ochre ninja banners, narrow high rope bridges, warm distant settlement, pale blue sky and wispy clouds. The monumental gate is distant scenery, not a walkable foreground obstacle."),
    (113020000, "岩隐边境", "stone-border", "A Hidden Stone frontier outpost among steep sandstone columns, small stone watchtowers, rope bridges between the distant spires, red-brown cloth flags with the Hidden Stone double-rock emblem, supply scrolls and training poles only in the far distance, golden afternoon haze. Far cliffs and a distant protected ninja settlement."),
    (113030000, "砂岩峡谷", "sandstone-canyon", "An imposing terraced sandstone canyon of the Land of Earth, layered red ochre cliffs, angular weathered stone arches, deep cool shadowed ravines, ancient ninja sealing marks discreetly carved into distant rock, sparse dry grass, one ruined Hidden Stone lookout, warm sunbeams and suspended fine dust. No waterfall or forest."),
    (113040000, "土影之殿", "tsuchikage-hall", "The exterior approach to the Tsuchikage residence in Iwagakure: a grand cylindrical stone tower built into a rust-red mountain, terraced carved stone balconies, ceremonial ochre cloth banners bearing the Hidden Stone double-rock emblem, large recessed round entrance in the distance, monumental layered cliffs, serene late-afternoon golden light. Heroic boss-arena backdrop, restrained sacred atmosphere without glowing magical portals."),
]


def main():
    (ART / "prompts").mkdir(parents=True, exist_ok=True)
    (ART / "originals").mkdir(exist_ok=True)
    jobs, assets = [], []

    def add(stem, name, prompt, size, transparent=False, **extra):
        (ART / "prompts" / f"{stem}.txt").write_text(prompt + "\n", encoding="utf-8")
        job = dict(prompt=prompt, model=MODEL, size=size, quality="high", output_format="png",
                   background="transparent" if transparent else "opaque", out=f"{stem}.png")
        jobs.append(job)
        assets.append(dict(stem=stem, name=name, size=size, transparent=transparent, **extra))

    for mob, source, name, stem, design, height in MOBS:
        boss = mob == 2100024
        rows = 6 if boss else 4
        poses = (
            "Row 1: four consecutive idle/breathing frames. Row 2: four consecutive movement frames, "
            + ("a complete wing-flap cycle while hovering. " if mob == 1000054 else "legs alternating, a complete readable looping walk/run. ") +
            "Row 3: four consecutive attack1 frames: anticipation, wind-up, forward strike, recovery. "
        )
        poses += (
            "Row 4: four consecutive attack2 frames, form Dust Release white cube, hold, project, recover. "
            "Row 5: first TWO cells are consecutive hit-reaction frames; last TWO cells are jump/rising frames. "
            "Row 6: four consecutive defeat frames, recoil, lose balance, fall, lie defeated; keep entire body in cell. "
            if boss else
            "Row 4: cell 1 is hit reaction; cells 2,3,4 are consecutive defeat frames: recoil, collapse, completely defeated. "
        )
        add(stem, name, f"""Use case: stylized-concept
Asset type: production 2D side-scrolling game animation sprite sheet, genuine alpha transparency.
Primary request: newly draw {name}; a cohesive Naruto original-anime-inspired Iwagakure enemy set. {design}
Style: clean hand-drawn cel animation, clear dark ink outline, simple two-tone cel shading, warm sandstone and rust palette. Crisp readable small game sprites, NOT pixel art, NOT 3D, NOT photoreal, NOT a character concept poster.
Layout: exactly FOUR equal columns by {rows} equal rows. Every cell exactly 256x256 pixels. EXACTLY one complete full-body pose per cell; {4 * rows} poses total. Strict regular invisible grid. Keep all pixels of each pose within x=24..232 and y=20..232 of its cell, including effects. Same character size and same ground/hover anchor in every cell; body mass stays consistent. All poses face LEFT in side view, slightly three-quarter only to show face. Feet at cell y=230; hawk floats centered above this baseline. Animation sequence read left-to-right, top-to-bottom. {poses}
Constraints: retain identity, clothing, anatomy and palette in all cells; show real pose changes, not identical copies. Pure transparent background between sprites, no grid lines, no frame labels, no text, no borders, no cast ground shadows, no floor, no watermark. No clipping, no overlapping adjacent cells, no multiple characters in one cell. No companion birds or pets, no unrelated extra creatures. Transparent empty pixels must have zero alpha, no colored fog or vignette behind sprites.
""", "1024x1536" if boss else "1024x1024", True,
            kind="mob", id=mob, source=source, rows=rows, runtime_height=height)

    for map_id, name, stem, scene in MAPS:
        add(stem, name, f"""Use case: stylized-concept
Asset type: newly painted background plate for a 2D side-scrolling Naruto ninja RPG.
Primary request: {scene}
Style: original Naruto anime environmental background style, hand-painted cel-animation setting, inked architectural detail, natural watercolor/gouache-like rock surfaces, warm red-brown Iwagakure palette, clear separation of distant planes. Match a side-view game rather than a perspective action illustration.
Composition: broad panoramic landscape, distant scenery fills the ENTIRE image edge to edge, including the lower half. Small-scale architecture so it remains distant behind gameplay platforms. Soft atmospheric contrast and low detail in the lower foreground. Keep top 20 percent airy, middle layered cliffs and village, lower 40 percent quiet distant rock walls/ravine; never place a horizontal foreground ground plane, ledge, road, staircase, floating platform or playable floor into this image. Functional game platforms are a separate overlay.
Constraints: no people, no monsters, no text, no captions, no UI, no watermark, no scene border, no large foreground object, no huge foreground gates that block gameplay. Distinct Naruto Hidden Stone visual vocabulary; do not include Leaf Village symbols, modern vehicles or skyscrapers. Full opaque painted background.
""", "1536x1024", kind="map", id=map_id)

    add("stone-props", "岩隐装饰素材", """Use case: stylized-concept
Asset type: transparent 2D side-scrolling game environment props atlas.
Primary request: newly hand-draw sixteen distinct Naruto Iwagakure environment props in the same original anime cel-shaded style, red ochre sandstone, cream stone, restrained dark outlines.
Layout: exactly 4 columns by 4 rows, equal 256x256 cells, one isolated full prop in every cell, bottom-center anchored y=232, transparent padding on all sides, no overlapping cells.
Row1 left to right: small irregular sandstone boulder pile; narrow tall layered sandstone pillar; low broken stone slab; tiny dry ochre grass and stones.
Row2: weathered stone ninja lantern; narrow brown banner on pole bearing the Hidden Stone two-rock emblem; medium carved stone marker with a simple abstract sealing symbol; small ceramic scroll storage jar with rolled scrolls.
Row3: squat angular stone outcrop; sharp basalt crystal cluster; low red stone cairn; eroded stone arch ruin.
Row4: tied bundle of large ninja scrolls; angular stone training dummy; low stone retaining wall fragment; old round carved rock seal.
Constraints: side-on 2D props, modest readable detail at small scale, coherent anime-game art, genuine alpha transparency, no ground shadow, no text, no cell labels, no grid lines, no scenery or characters, no watermarks. All props completely inside their individual cells with 20px clear padding.
""", "1024x1024", True, kind="props")
    add("sandstone-material", "砂岩平台材质", """Use case: stylized-concept
Asset type: seamless surface texture for 2D side-scrolling game rock platforms.
Primary request: newly paint one continuous tileable warm ochre/red sandstone wall surface from Naruto Iwagakure, angular interlocking rock strata, thin dark crevices, a few worn cream edges, hand-painted cel-animation background texture. Small-scale stone blocks: about 8 to 12 blocks across the entire image. Even soft light, subtly lighter top-facing worn edges. Match red canyon environments and dark outlined anime sprites.
Composition: orthographic flat FRONT VIEW rock SURFACE filling image edge-to-edge, no perspective, no horizon, no ground, no objects, no vegetation, no writing. Seamless left/right and top/bottom texture. Medium low contrast readable platform material, no black holes or glowing lava. Full opaque image.
""", "1024x1024", kind="material")

    (ART / "manifest.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(j, ensure_ascii=False) for j in jobs) + "\n", encoding="utf-8")
    samples = [job for job in jobs if job["out"] in ("onoki.png", "earth-gate.png")]
    (ART / "sample-jobs.jsonl").write_text("\n".join(json.dumps(j, ensure_ascii=False) for j in samples) + "\n", encoding="utf-8")
    remaining = [job for job in jobs if job["out"] != "earth-gate.png"]
    (ART / "remaining-jobs.jsonl").write_text("\n".join(json.dumps(j, ensure_ascii=False) for j in remaining) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
