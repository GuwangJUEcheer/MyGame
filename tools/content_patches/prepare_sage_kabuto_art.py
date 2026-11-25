"""Image-model briefs for 仙人兜 and the four Edo Tensei Kage he raises (no API calls):
a 16-pose sprite sheet for each of the five, and the world-Boss panel portrait of 仙人兜 with the four behind him."""
import json

from prepare_four_war_zone_art import EFFECT_PROMPT, MODEL, MONSTER_PROMPT, ROOT
from prepare_signature_skill_art import CLEAN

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
    "edo-fourth-kazekage": ("Fourth Kazekage, Edo Tensei", "gold-yellow and sand tan palette",
        f"The Fourth Kazekage of the Hidden Sand Village (Rasa) as {EDO_LOOK}: a tall middle-aged man with short dark hair and a short moustache, a stern face, "
        "the sand-brown Kazekage robe and Kazekage hat, glittering gold dust floating around his hands. His attack: the gold dust surges into a wide wave.", 128),
    "edo-second-mizukage": ("Second Mizukage, Edo Tensei", "deep blue and pale teal palette",
        f"The Second Mizukage of the Hidden Mist Village as {EDO_LOOK}: a thin man with a thin moustache, a long dark-blue Mizukage robe, a Mizukage hat, and a "
        "wisp of steam curling off his shoulders. His attack: he exhales a thick jet of boiling mist that bursts into a wide cloud.", 128),
    "edo-second-tsuchikage": ("Second Tsuchikage, Edo Tensei", "ochre, brown and dusty blue-grey palette",
        f"The Second Tsuchikage of the Hidden Stone Village (Mu) as {EDO_LOOK}: a tall, thin, stern old man with a long white beard, a round Tsuchikage hat with "
        "the Earth symbol, a brown-grey robe, his outline blurring into a faint dust haze as if about to vanish. His attack: he spreads his hands and a veil of "
        "fine dust swallows the ground in front of him.", 128),
}
PORTRAIT = ("Naruto Shippuden group portrait. In front, large, a bust of Kabuto Yakushi in Sage Mode: pale skin, long grey-white hair, narrow yellow snake eyes "
            "with orange pigment around them, a cold confident smirk, a white-grey sage robe. Behind him, in a staggered row and smaller, four tall coffins "
            "have opened and four revived Edo Tensei Kage stand in them: the Third Raikage (huge, dark-skinned, white hair, Raikage hat), the Fourth Kazekage "
            "(Kazekage hat, short moustache, floating gold dust), the Second Mizukage (Mizukage hat, thin moustache, steam), and the Second Tsuchikage (tall "
            "thin old man, long white beard, Tsuchikage hat, fading into dust). The four have grey cracked skin and black eyes. A dim violet battlefield sky with drifting dust.")


# stem -> (skill id, name, design): one signature effect for each of the five, painted as a 4 x 4 effect sheet
EFFECTS = {
    "sage-snake-flood": (9460, "仙人·白蛇群",
        "a mass of glowing white snakes with yellow slit eyes and pale orange sage-chakra swirls erupting from the ground and rushing forward; about 220 pixels wide and 200 tall"),
    "sage-mode": (9461, "仙人模式",
        "a calm swirling aura of pale orange natural energy with floating pale-yellow motes and faint snake-scale rings rising around a standing figure; about 190 pixels wide and 230 tall"),
    "lightning-spear": (9462, "雷遁·贯手",
        "a blue-white lightning spear-hand thrust: one long piercing bolt with branching forked arcs and a bright impact flare; about 220 pixels wide and 160 tall"),
    "gold-dust-wave": (9463, "砂金大浪",
        "a big wave of glittering gold dust surging forward and curling over, with sparkling gold grains and warm sand-yellow streaks; about 220 pixels wide and 200 tall"),
    "boiling-surge": (9464, "沸遁·巨浪",
        "a huge surge of boiling blue-white water bursting forward with thick white steam plumes, bubbles and spray; about 220 pixels wide and 190 tall"),
    "veil-of-dust": (9465, "无影之尘",
        "a drifting veil of fine ochre dust swallowing the ground, with floating pale cube outlines fading in and out inside it; about 210 pixels wide and 200 tall"),
}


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
    for stem, (skill_id, name, design) in EFFECTS.items():
        add(stem, name, EFFECT_PROMPT.format(name=name, design=design) + CLEAN, "1024x1024", True, kind="effect", skill_id=skill_id)
    add("wang-sage-kabuto", "仙人兜", f"{PORTRAIT_STYLE}\n{PORTRAIT}", "1536x1024", False, kind="portrait")
    (ART / "manifest.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
