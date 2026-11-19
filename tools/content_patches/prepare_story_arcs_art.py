"""Image-model briefs for the five story arcs (no API calls): 20 backgrounds, 6 monsters, 5 painted bosses, 8 skill effects."""
import json

from prepare_four_war_zone_art import BACKGROUND_PROMPT, EFFECT_PROMPT, MONSTER_PROMPT, MODEL, ROOT

ART = ROOT / "output/imagegen/story-arcs"
CLEAN = ("\nIMPORTANT: every pixel outside the effect itself must be fully transparent (alpha 0); NO smoke, NO fog, NO haze, NO ground, "
         "no grey, white or coloured backdrop anywhere. Hard-edged clean cut-out of the effect only.\n")

# stem -> (map id, name, scene)
MAPS = {
    # arc 1: Pain's assault on Konoha
    "konoha-ruins": (115270000, "木叶废墟",
        "The ruined Hidden Leaf Village after a devastating attack: collapsed wooden houses and shattered streets, a few torn banners, drifting dust, "
        "the Hokage Mountain faces damaged in the distance, a dim orange-grey afternoon sky."),
    "shinra-crater": (115280000, "神罗天征陨坑",
        "A gigantic circular crater where an entire village district was blasted away: bare cracked earth sloping down, scattered rubble rings, "
        "tiny wooden fragments, a pale hazy sky, an enormous empty stillness."),
    "defence-line": (115290000, "木叶防卫线",
        "A hastily built defence line of Konoha: wooden barricades, sandbag walls, kunai-studded fences and watchtowers beside the village gate, "
        "smoking craters beyond, a tense dusky sky."),
    "myoboku": (115300000, "妙木山",
        "Mount Myoboku, the home of the toads: a mossy swamp mountain with giant toad-shaped stone pillars, glowing green ponds, hanging vines and "
        "huge mushrooms, a mystical green-gold mist-free sky."),
    "rain-tower": (115310000, "雨隐塔楼",
        "Amegakure, the Village Hidden in Rain: a dense forest of tall metal towers and pipes rising from a flooded city, constant heavy rain, "
        "dark steel-grey and teal tones, glowing windows."),
    # arc 2: the Uchiha brothers
    "uchiha-shrine": (115320000, "南贺神社",
        "The hidden Uchiha shrine ruins at night: a dark stone shrine hall with the Uchiha fan crest, stone steps, red lanterns and torii, "
        "a full red-tinted moon in a deep night sky."),
    "tsukuyomi-world": (115330000, "月读空间",
        "The Tsukuyomi illusion world: a blood-red sky and a black moon over an endless dark red sea of calm water, black and white inverted "
        "silhouettes of a lone empty village, a surreal eerie atmosphere."),
    "susanoo-field": (115340000, "须佐能乎战场",
        "A scorched battlefield wrecked by giant spectral blue-purple armour strikes: huge cracked craters, towering broken stone pillars and "
        "glowing blue-violet ribs of energy half-buried in the ground, a stormy twilight sky."),
    "crow-ruins": (115350000, "乌鸦栖息地",
        "Abandoned Uchiha district ruins overrun by black crows: crumbling dark wooden houses, bare dead trees full of crows, grey fog-free dusk, "
        "scattered red feathers, a moody crimson-grey sky."),
    # arc 3: the Chunin Exams and the Leaf Crush
    "chunin-arena": (115360000, "中忍考试场",
        "The Chunin Exam stadium of Konoha: a huge round stone arena with tiered seating, banners of the villages, a bright blue sky, "
        "a lively festive atmosphere."),
    "forest-of-death": (115370000, "死亡森林",
        "The Forest of Death: gigantic ancient trees with massive roots and hanging vines, dark mossy ground, a thin green light through the canopy, "
        "an ominous overgrown jungle."),
    "orochimaru-lair": (115380000, "大蛇丸研究所",
        "Orochimaru's hidden laboratory: cold stone corridors, large glass tanks glowing green, snake-carved stone pillars, scattered pipes and "
        "shackles, dim purple-green lighting."),
    "hokage-rock": (115390000, "火影岩顶",
        "The top of the Hokage Monument at dusk: huge carved stone faces of the Hokage seen from above, wide view over the village roofs below, "
        "a warm orange sunset sky."),
    # arc 4: the Nine-Tails night and the past
    "kannabi-bridge": (115400000, "神无毗桥",
        "Kannabi Bridge in a rocky canyon: a high stone bridge between two cliffs being collapsed, falling boulders in the air, deep gorge below, "
        "a tense golden afternoon sky."),
    "nine-tails-night": (115410000, "九尾之夜",
        "The night the Nine-Tails attacked Konoha: burning village rooftops, a vast orange-red glow on the clouds, huge ghostly claws of red chakra "
        "in the far sky, scattered embers, an apocalyptic atmosphere."),
    "moon-eye-dream": (115420000, "无限月读之梦",
        "The Infinite Tsukuyomi dream world: a giant glowing red-ringed moon eye in a violet sky over a calm mirror-like lilac sea, "
        "tree roots spreading across the sky, serene and eerie."),
    "divine-tree": (115430000, "神树大殿",
        "A vast hall inside the Divine Tree: enormous glowing white-gold roots curving like pillars, a luminous pale flower-bud shape in the distance, "
        "soft golden-white mist-free light, divine and silent."),
    # arc 5: Naruto and Sasuke
    "valley-end": (115440000, "终末谷",
        "The Valley of the End: two colossal stone statues of Hashirama and Madara facing each other across a roaring waterfall and river, "
        "mist-free blue sky, fresh green cliffs."),
    "wasteland-dojo": (115450000, "荒野修行场",
        "A barren wasteland training ground: cracked dry plain with scattered wooden training posts, a few rock formations, tracks of repeated "
        "craters and big boulders, a clear orange dawn sky."),
    "kurama-mindscape": (115460000, "九尾精神世界",
        "Naruto's mindscape: a dim flooded sewer-like cavern with a huge rusted gate sealed by a paper tag, pale water on the floor, "
        "red light spilling from behind the bars, ancient pipes and stone."),
}

# stem -> (monster id, name, palette, design, runtime sprite height)
MONSTERS = {
    "pain-puppet": (1000086, "佩恩傀儡", "black and dark red palette",
        "A puppet body controlled by Pain: a pale gaunt expressionless man with spiky orange hair, many black chakra receiver rods pierced through "
        "his face and arms, a black cloak with red clouds. Its attack thrusts out a black rod.", 122),
    "summoned-rhino": (1000087, "口寄巨犀", "grey and brown palette",
        "A summoned giant armoured rhinoceros: grey thick-hided rhino with a huge horn, a spiky armour plate across its back and glowing white eyes. "
        "Its attack charges forward with its horn lowered.", 130),
    "myoboku-toad": (1000088, "妙木山蛙兵", "green and gold palette",
        "A toad warrior of Mount Myoboku: a stocky green toad standing upright in a small brown cloth tunic with a wide mouth, holding a short sword. "
        "Its attack leaps and slashes with the sword.", 118),
    "sound-assassin": (1000089, "音忍刺客", "tan and purple palette",
        "A Sound ninja assassin: bandaged face with only the eyes visible, a tan tunic with a purple rope belt, forearm guards with a hidden blade. "
        "Its attack lunges with a quick blade stab.", 118),
    "crow-clone": (1000090, "乌鸦分身", "black and crimson palette",
        "A humanoid figure made from a flock of black crows: the body outlined by many swirling black crows and feathers, glowing red eyes. "
        "Its attack bursts into a cloud of crows that rush forward.", 112),
    "illusion-phantom": (1000091, "幻影傀儡", "blood red and black palette",
        "A phantom conjured by a genjutsu: a translucent red-and-black ghostly ninja with a torn cloak and glowing white eyes, fading at the edges. "
        "Its attack reaches out with long pale hands.", 120),
}

BOSSES = {
    "pain-animal": (2100114, "佩恩·畜生道", "orange and black palette",
        "Pain's Animal Path: a man with spiky orange hair, black chakra receiver piercings, a black cloak with red clouds, hands performing a summoning seal, "
        "blood marks on his palm. Attack: slams a palm to the ground to summon.", 150),
    "pain-asura": (2100115, "佩恩·修罗道", "silver and black palette",
        "Pain's Asura Path: a man with short orange hair and black receivers wearing a black cloak, whose back and arms split open into mechanical "
        "silver missile launchers and extra arms. Attack: fires a barrage of missiles.", 150),
    "pain-naraka": (2100116, "佩恩·地狱道", "red and black palette",
        "Pain's Naraka Path: a bald broad man with black receiver piercings in a black cloak with red clouds; behind him looms the huge stone-faced "
        "King of Hell head with a gaping mouth. Attack: the king's hand reaches out to grab.", 160),
    "kabuto": (2100117, "药师兜", "silver and grey-green palette",
        "Yakushi Kabuto in Sage Mode: silver-grey hair in a ponytail, round glasses, snake-like pale skin with snake scale patterns, "
        "a grey-white robe with a dark sash. Attack: swings a chakra scalpel with both hands.", 150),
    "hiruzen": (2100118, "三代火影", "red and white palette",
        "The Third Hokage Hiruzen Sarutobi: an old man with a lined face, a red-and-white Hokage hat and robe with the fire symbol, a long wooden pipe, "
        "a stern calm look. Attack: forms a seal and throws a fireball.", 150),
}

EFFECTS = {
    "chidori": (9442, "千鸟",
        "a dense bright blue-white lightning lance: many crackling forked arcs concentrated into a spear-like burst pointing forward with a white-hot core; "
        "about 220 pixels wide and 160 tall"),
    "rasengan": (9443, "螺旋丸",
        "a spinning sphere of swirling pale-blue chakra with a bright white spiral core and a ring of small wind streaks, expanding as it hits; "
        "about 190 pixels across"),
    "tsukuyomi": (9444, "月读",
        "a blood-red moon-like disc with a black spiral ripple pattern and floating dark red feathers, rippling outward in rings; about 200 pixels across"),
    "susanoo-slash": (9445, "须佐能乎斩",
        "a giant spectral blue-violet armoured blade slash with glowing rib-like arcs and sparks; about 220 pixels wide and 200 tall"),
    "gentle-fist": (9446, "八卦六十四掌",
        "a glowing pale-blue eight-trigram circle of chakra with many fine radiating palm-shaped bursts and tiny sparks; about 200 pixels across"),
    "shadow-bind": (9447, "影缚术",
        "a thin pitch-black stretching shadow of hands and tendrils grabbing upward from the ground in a cluster with tiny dark sparks; "
        "about 180 pixels wide and 200 tall"),
    "insect-swarm": (9448, "寄壊虫",
        "a dense swarm of tiny dark brown beetles swirling in a spiral cloud with a few olive-green sparkles; about 200 pixels across"),
    "flying-thunder": (9449, "飞雷神",
        "a bright yellow flash of teleportation: a tri-pronged kunai silhouette surrounded by gold lightning sparks and a warping ring; "
        "about 190 pixels across"),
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
