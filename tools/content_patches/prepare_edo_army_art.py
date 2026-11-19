"""Image-model briefs for the Edo Tensei army maps and monsters of the 四战 (no API calls):
three backgrounds and three level-170 monsters."""
import json

from prepare_four_war_zone_art import BACKGROUND_PROMPT, MONSTER_PROMPT, MODEL, ROOT

ART = ROOT / "output/imagegen/edo-army"

# stem -> (map id, name, scene)
MAPS = {
    "edo-army-ground": (115110000, "秽土军阵",
        "The ground of an Edo Tensei army: a vast grey-brown canyon floor with hundreds of cracked open stone coffins half-buried in the soil, "
        "torn paper talismans fluttering, a pale sickly green-grey sky with thin purple mist, dead trees, an eerie hush before battle."),
    "golden-chakra-field": (115120000, "金光战场",
        "A battlefield blazing with golden chakra: huge scorched craters and shattered rocks lit by radiant golden light beams breaking through "
        "dark storm clouds, drifting golden sparks, a sky split between dark grey clouds and a brilliant gold glow, powerful hopeful atmosphere."),
    "alliance-base": (115130000, "忍联军本阵",
        "The Allied Shinobi Forces headquarters at dusk: rows of canvas tents and wooden barricades with torn banners of the five nations, "
        "campfires and watchtowers, a dusty orange-red sunset sky over a trampled plain, distant smoke, a tense atmosphere."),
}

# stem -> (monster id, name, palette, design, runtime sprite height)
MONSTERS = {
    "edo-swordsman": (1000067, "秽土转生剑士", "dull grey and dark blue palette",
        "A revived swordsman of the Edo Tensei: grey cracked skin, black eyes with small white pupils, a tattered dark kimono-like outfit, "
        "a torn forehead protector, carrying a huge long sword. Its attack winds up and swings the huge sword in a wide arc.", 122),
    "edo-jutsu-user": (1000068, "秽土转生忍术师", "dull grey and violet palette",
        "A revived jutsu master of the Edo Tensei: grey cracked skin, black eyes with small white pupils, a ragged robe with paper talisman "
        "strips hanging from the sleeves, hands held in a hand seal. Its attack forms seals and throws a ball of violet chakra.", 120),
    "edo-brute": (1000069, "秽土转生巨兵", "ash grey and brown palette",
        "A revived giant brute of the Edo Tensei: a broad hulking grey cracked-skin warrior twice the bulk of a normal ninja, black eyes, "
        "chains wrapped around his arms, a torn war apron. Its attack lifts both fists and slams them down.", 140),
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
    (ART / "manifest.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
