"""Image-model briefs for 仙人兜 and the four Edo Tensei Kage he raises (no API calls):
a 16-pose sprite sheet for each of the five, and the world-Boss panel portrait of 仙人兜 with the four behind him."""
import json

from prepare_four_war_zone_art import MODEL, MONSTER_PROMPT, ROOT

ART = ROOT / "output/imagegen/sage-kabuto"
EDO_LOOK = ("a revived corpse of the Edo Tensei: grey ashen skin with fine dark cracks around the eyes, black sclera with small white pupils, "
            "a calm lifeless face, a faint pale-violet haze at the hem of the clothes")
PORTRAIT_STYLE = ("Anime screenshot style group portrait, like the Naruto Shippuden TV anime, dramatic cold lighting, 3:2 landscape, "
                  "clean cel shading, detailed eyes. No text, no logo, no watermark, no border, no gore.")

# stem -> (name, palette, design, runtime sprite height)
SHEETS = {
    "sage-kabuto": ("Sage Kabuto Yakushi", "pale cream, soft grey and muted orange palette",
        "Kabuto Yakushi in Sage Mode, the final form of the Fourth Great Ninja War: pale skin, long grey-white hair tied back, narrow yellow snake eyes "
        "with orange pigment around them, a faint snake-scale pattern on the cheeks, a loose white-grey sage robe over a dark ninja outfit, a Leaf-less plain "
        "forehead protector, calm and scheming. His attack: he forms a hand seal and slams a palm to the ground, white snakes of light rushing out.", 128),
    "edo-third-raikage": ("Third Raikage, Edo Tensei", "dark brown skin, off-white and grey palette",
        f"The Third Raikage of the Hidden Cloud Village as {EDO_LOOK}: a huge, extremely muscular tall old man with short white hair, a heavy scarred bare chest, an open "
        "white Raikage haori with a Raikage hat, dark trousers and wrist guards. His attack: a lightning-wrapped spear-hand thrust with blue-white lightning.", 140),
    "edo-third-kazekage": ("Third Kazekage, Edo Tensei", "sand tan and dull grey palette",
        f"The Third Kazekage of the Hidden Sand Village as {EDO_LOOK}: a tall lean man in the sand-brown Kazekage robe and tall Kazekage hat, a long grey ponytail, "
        "a cloud of fine black iron sand floating around his hands. His attack: the iron sand gathers into spikes and shoots forward.", 128),
    "edo-second-mizukage": ("Second Mizukage, Edo Tensei", "deep blue and pale teal palette",
        f"The Second Mizukage of the Hidden Mist Village as {EDO_LOOK}: a thin man with a thin moustache, a long dark-blue Mizukage robe, a Mizukage hat, and a "
        "wisp of steam curling off his shoulders. His attack: he exhales a thick jet of boiling mist that bursts into a wide cloud.", 128),
    "edo-third-tsuchikage": ("Third Tsuchikage, Edo Tensei", "ochre and brown palette",
        f"The Third Tsuchikage of the Hidden Stone Village as {EDO_LOOK}: a small, very old man with a big nose, a white moustache and a white topknot, a "
        "red-brown Tsuchikage hat with the Earth symbol and a brown robe, floating a little above the ground. His attack: he makes a small cube with his "
        "fingers, and it grows into a translucent dust-white cube.", 108),
}
PORTRAIT = ("Naruto Shippuden group portrait. In front, large, a bust of Kabuto Yakushi in Sage Mode: pale skin, long grey-white hair, narrow yellow snake eyes "
            "with orange pigment around them, a cold confident smirk, a white-grey sage robe. Behind him, in a staggered row and smaller, four tall coffins "
            "have opened and four revived Edo Tensei Kage stand in them: the Third Raikage (huge, dark-skinned, white hair, Raikage hat), the Third Kazekage "
            "(Kazekage hat, floating black iron sand), the Second Mizukage (Mizukage hat, thin moustache, steam), and the Third Tsuchikage (small old man, "
            "big nose, white moustache, Tsuchikage hat). The four have grey cracked skin and black eyes. A dim violet battlefield sky with drifting dust.")


def main():
    for folder in ("prompts", "originals"):
        (ART / folder).mkdir(parents=True, exist_ok=True)
    jobs, assets = [], []

    def add(stem, name, prompt, size, transparent, **extra):
        (ART / "prompts" / f"{stem}.txt").write_text(prompt, encoding="utf-8")
        jobs.append(dict(prompt=prompt, model=MODEL, size=size, quality="high", output_format="png",
                         background="transparent" if transparent else "opaque", out=f"{stem}.png"))
        assets.append(dict(stem=stem, name=name, size=size, transparent=transparent, **extra))

    for stem, (name, palette, design, height) in SHEETS.items():
        add(stem, name, MONSTER_PROMPT.format(name=name, design=design, palette=palette), "1024x1024", True, kind="mob", runtime_height=height)
    add("wang-sage-kabuto", "仙人兜", f"{PORTRAIT_STYLE}\n{PORTRAIT}", "1536x1024", False, kind="portrait")
    (ART / "manifest.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
