"""Image-model briefs for the Turtle Island arc (Kisame and Guy hunt Naruto while he trains with Killer Bee), no API calls:
five backgrounds, four monsters, one boss (大和) and four skill effects."""
import json

from prepare_four_war_zone_art import BACKGROUND_PROMPT, EFFECT_PROMPT, MONSTER_PROMPT, MODEL, ROOT

ART = ROOT / "output/imagegen/turtle-island"

# stem -> (map id, name, scene)
MAPS = {
    "turtle-coast": (115220000, "龟岛海岸",
        "The shore of Turtle Island: a calm blue-green sea around a small island whose back is a huge mossy giant sea turtle shell, "
        "white sand and rocks, a few palm trees, bright tropical morning sky with soft clouds."),
    "turtle-waterfall": (115230000, "龟岛瀑布",
        "A training waterfall on Turtle Island: a tall thundering waterfall dropping into a rocky pool, lush green jungle cliffs, "
        "mist and rainbow light, wet dark rocks."),
    "sea-battlefield": (115240000, "海上战场",
        "A stormy sea battlefield: rough dark-teal waves, towering water spouts and spray, jagged rock stacks rising from the sea, "
        "heavy grey storm clouds with a bright break of light on the horizon."),
    "training-cave": (115250000, "修行洞窟",
        "A sea cave used for training: a wide cave mouth opening onto the sea at dusk, glowing blue light on wet stone walls, "
        "stalactites, scattered wooden training posts and straw targets far in the distance, warm orange sunset beyond."),
    "fishing-village": (115260000, "渔村海港",
        "A small Cloud Country fishing village harbour: wooden piers and moored fishing boats, stacked crates and nets, "
        "thatched wooden houses on a hillside, calm dusk sea, hanging lanterns, a rocky coast."),
}

# stem -> (monster id, name, palette, design, runtime sprite height)
MONSTERS = {
    "cloud-ninja": (1000078, "云隐忍者", "dark blue and white palette",
        "A Hidden Cloud ninja: a muscular man with a dark tanned skin, short white hair, a Kumogakure forehead protector, "
        "a sleeveless dark vest with white trim and wrist guards, crackling blue lightning on his fists. Its attack punches forward with a thunder-wrapped fist.", 122),
    "shark-bullet": (1000079, "鲛弹之鲨", "blue-grey and white palette",
        "A flying shark made of water: a sleek blue-grey shark leaping through the air with a foamy water trail, white belly, sharp teeth, "
        "small fins. Its attack lunges forward with its mouth wide open.", 110),
    "island-crab": (1000080, "海岛巨蟹", "red-orange and cream palette",
        "A giant island crab: a huge red-orange crab with a wide barnacle-covered shell, two large serrated claws, stalked eyes and strong legs, "
        "walking sideways. Its attack snaps both claws together.", 124),
    "taijutsu-monk": (1000081, "修行武僧", "orange and green palette",
        "A taijutsu training fighter: a young muscular man in a bright green jumpsuit with orange leg warmers, a bowl haircut, a headband and bandaged wrists, "
        "fiercely determined. Its attack spins into a powerful roundhouse kick.", 118),
}

BOSSES = {
    "yamato": (2100107, "大和", "dark green and grey palette",
        "Yamato, the Wood Style user of the Hidden Leaf ANBU: short brown hair under a plain ANBU headband, a calm serious face, "
        "a grey-and-black ANBU flak jacket, dark trousers, hands held in a seal. His attack raises a hand and a thick wooden trunk with sharp branches thrusts out from the ground.", 150),
}

EFFECTS = {
    "day-tiger": ("昼虎",
        "a huge tiger-shaped blast of compressed air and fist-wind: a roaring semi-transparent white-and-sky-blue tiger head and body "
        "rushing forward as a shockwave with swirling air streaks and flying debris; about 220 pixels wide and 200 tall"),
    "evening-elephant": ("夕象",
        "a giant elephant-shaped blast of compressed air: a massive translucent pale red-orange elephant head with tusks formed from a "
        "thunderous burst of air pressure with red-hot streaks and heat distortion, hitting forward; about 220 pixels wide and 200 tall"),
    "eight-gates": ("八门遁甲",
        "a blazing aura of the Eight Inner Gates released: a tall flickering column of bright green chakra flames rising from the "
        "ground, with fine white sparks and a red-tinged glow at the edges, an empty centre where a body would stand; about 190 pixels wide and 220 tall"),
    "shark-bomb": ("大鲛弹之术",
        "the Great Shark Bomb jutsu: a huge swirling dome and giant shark shape made of blue water, with a white foamy outline, crashing "
        "waves and spray flying outward; about 220 pixels across"),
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
    for group in (MONSTERS, BOSSES):
        for stem, (mob_id, name, palette, design, height) in group.items():
            add(stem, name, MONSTER_PROMPT.format(name=name, design=design, palette=palette), "1024x1024", True,
                kind="mob", id=mob_id, runtime_height=height)
    for stem, (name, design) in EFFECTS.items():
        add(stem, name, EFFECT_PROMPT.format(name=name, design=design), "1024x1024", True, kind="effect")
    (ART / "manifest.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
