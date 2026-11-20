"""Image-model briefs for the Tailed Beasts arc and the new player ninjutsu (no API calls):
5 backgrounds, 2 monsters, 9 painted bosses and 8 ninjutsu effects."""
import json

from prepare_four_war_zone_art import BACKGROUND_PROMPT, EFFECT_PROMPT, MONSTER_PROMPT, MODEL, ROOT

ART = ROOT / "output/imagegen/tailed-arc"
CLEAN = ("\nIMPORTANT: every pixel outside the effect itself must be fully transparent (alpha 0); NO smoke, NO fog, NO haze, NO ground, "
         "no grey, white or coloured backdrop anywhere. Hard-edged clean cut-out of the effect only.\n")

MAPS = {
    "gedo-cave": (115470000, "外道魔像洞窟",
        "A huge dark cave sanctuary where nine shadowy fingers of light meet: an enormous grey stone statue of a demonic head with a gaping mouth and "
        "closed purple-ripple eyes looming at the back of the cavern, nine small glowing stone platforms in front, damp walls and faint violet light."),
    "sunagakure": (115480000, "砂隐村",
        "Sunagakure, the Village Hidden in the Sand: a sandstone village carved into a ring of cliffs in a golden desert, flat-roofed clay houses, "
        "a tall circular government building, wind-blown sand, a hot hazy pale-orange sky."),
    "thunder-peak": (115490000, "雷之国山顶",
        "Rocky mountain peaks of the Land of Lightning: jagged dark grey crags and narrow bridges, constant forked lightning across a deep indigo "
        "storm sky, glowing blue-white clouds, wet stone and wind."),
    "lava-field": (115500000, "熔岩地带",
        "A volcanic lava field: rivers of glowing orange lava between black cracked basalt plateaus, a smoking volcano in the distance, "
        "floating embers, a deep red-orange sky."),
    "sage-realm": (115510000, "六道仙人之境",
        "A sacred celestial realm: a floating plain of pale white stone and clouds high above the world, a giant softly glowing white-gold moon behind "
        "faint ring-shaped halos, drifting white petals and stars, serene and divine."),
}

MONSTERS = {
    "chakra-beast-clone": (1000098, "尾兽查克拉分身", "orange and gold palette",
        "A clone of chakra in the shape of a fox-like beast: a translucent glowing orange-gold four-legged beast with nine thin flowing tails, "
        "bright white eyes and a flame-like mane. Its attack pounces with its claws.", 118),
    "akatsuki-puppet": (1000099, "晓之傀儡", "brown wood and red palette",
        "An Akatsuki puppet: a jointed wooden puppet body with a blank carved mask face, a dark red-clouded cloak, mechanical blade-arms and a "
        "chakra thread visible. Its attack swings spinning blades from its arms.", 120),
}

BOSSES = {
    "gedo-statue": (2100138, "外道魔像", "grey stone and violet palette",
        "The Gedo Statue: a gigantic grey stone demon head statue with huge closed eyes marked by purple ripple patterns, a wide gaping mouth full of "
        "teeth, nine ghostly chains hanging from its jaw, shown whole. Attack: opens its mouth wide and chains lash out.", 210),
    "deidara": (2100139, "迪达拉", "yellow and black palette",
        "Deidara of the Akatsuki: long blond hair half covering one eye with a scope device, a black cloak with red clouds, hands with mouths holding "
        "white clay. Attack: throws a handful of exploding clay birds.", 150),
    "three-tails": (2100140, "三尾矶抚", "blue and grey palette",
        "The Three-Tails Isobu: a huge round turtle-like beast with a spiked shell, a beak-like mouth and three tails, blue-grey skin and crab-like claws. "
        "Attack: spits a stream of blue water.", 190),
    "four-tails": (2100141, "四尾孙悟空", "red and orange palette",
        "The Four-Tails Son Goku: a large red-furred ape-like beast with four tails, a burning lava mane, glowing red eyes and spiked armour plates. "
        "Attack: breathes a ball of molten lava.", 200),
    "five-tails": (2100142, "五尾穆", "white and blue palette",
        "The Five-Tails Kokuo: a huge white horse-like beast with a dolphin-style head, five tails and red horns, steam rising from its body. "
        "Attack: spits scalding steam.", 190),
    "six-tails": (2100143, "六尾犀犬", "pale blue and white palette",
        "The Six-Tails Saiken: a giant white slug-like beast with six waving tails, three horns on its head, a slimy pale blue body. "
        "Attack: sprays a jet of acid.", 190),
    "seven-tails": (2100144, "七尾重明", "green and yellow palette",
        "The Seven-Tails Chomei: a huge green rhinoceros-beetle-like flying beast with large insect wings, seven tails and a horned head, "
        "shimmering scale dust. Attack: shakes wings to scatter scale dust.", 190),
    "nine-tails": (2100145, "九尾九喇嘛", "orange and red palette",
        "The Nine-Tails Kurama: a colossal orange fox with nine flowing tails, red slit eyes, sharp fangs, black markings around the eyes. "
        "Attack: roars and fires a tailed beast bomb.", 220),
    "sage-of-six-paths": (2100146, "六道仙人", "white and orange palette",
        "The Sage of Six Paths: an old white-haired man in white robes with black truth-seeking orbs floating behind him, a staff, horns on his "
        "forehead, orange ripple-pattern eyes. Attack: raises his staff and a wave of light flows out.", 150),
}

EFFECTS = {
    "blazing-hell": (9451, "火遁·业火灼烧",
        "a column of fierce black-edged orange hellfire erupting and wrapping around the target, with embers and flame tongues; about 190 pixels wide and 220 tall"),
    "water-prison-jutsu": (9452, "水遁·水牢缚",
        "a translucent blue sphere prison of water with bubbles and a swirling surface, binding drops around it; about 190 pixels across"),
    "thunder-roar": (9453, "雷遁·雷鸣",
        "a heavy yellow-white thunderclap: a thick lightning bolt striking down with a bright shockwave ring and sparks; about 180 pixels wide and 230 tall"),
    "vacuum-blades": (9454, "风遁·真空刃",
        "several crossing curved pale-green wind blades slicing through with thin white streaks and leaf shards; about 210 pixels across"),
    "earth-bind": (9455, "土遁·地缚",
        "a ring of brown stone hands and rock pillars rising from the ground and clamping inward, with dust-coloured chips (no smoke); "
        "about 200 pixels wide and 200 tall"),
    "wood-parasite": (9456, "木遁·寄生",
        "green wooden vines and glowing seed pods wrapping upward around a point and draining small green light motes, leaves and thorns; "
        "about 190 pixels wide and 220 tall"),
    "genjutsu-spiral": (9457, "阴遁·幻术",
        "a spiralling purple-and-pink illusion pattern: concentric hypnotic rings with drifting feather-like sparks and a dark violet centre; "
        "about 200 pixels across"),
    "shadow-clone-burst": (9458, "影分身·爆",
        "a bright white explosion of smoke-less light bursting out of several small clone silhouettes with orange and white sparkle rings; "
        "about 210 pixels across"),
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
    for stem, (skill_id, name, design) in EFFECTS.items():
        add(stem, name, EFFECT_PROMPT.format(name=name, design=design) + CLEAN, "1024x1024", True, kind="effect", skill_id=skill_id)
    (ART / "manifest.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
