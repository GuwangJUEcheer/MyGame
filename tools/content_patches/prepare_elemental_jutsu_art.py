"""Image-model briefs for 20 new elemental jutsu (no API calls): four each of 火遁, 水遁, 风遁, 雷遁 and 木遁, one 4 x 4 effect sheet each.
Skill ids 9503-9522; the skill's own effect on the target is in add_elemental_jutsu.py."""
import json

from prepare_four_war_zone_art import EFFECT_PROMPT, MODEL, ROOT
from prepare_signature_skill_art import CLEAN

ART = ROOT / "output/imagegen/elemental-jutsu"

# stem -> (skill id, name, design)
EFFECTS = {
    # 火遁
    "great-annihilation": (9503, "火遁·灭却火炎",
        "a sweeping wall of glowing flame energy surging forward like a tidal wave, drawn smaller at about half the picture width and floating in the middle of empty black space with its whole outline visible, white-yellow hot core fading through orange to red edges, drifting sparks"),
    "fire-dragon": (9504, "火遁·龙火之术",
        "a long jet of glowing flame shooting forward whose front end forms a dragon head made only of fire and light, open jaws, trailing sparks, no scales, no solid body"),
    "phoenix-sage-fire": (9505, "火遁·凤仙火之术",
        "a volley of seven glowing fireballs flying out in an arc, each with a white-hot core and a long comet tail of flame and sparks"),
    "fire-claw": (9506, "火遁·烈火爪",
        "three huge curved slashes of glowing flame like claw marks, white-yellow bright edges fading to deep red, sparks"),
    # 水遁
    "water-collision": (9507, "水遁·水碰波",
        "a large ocean wave curling over and breaking forward from the left to the right, drawn smaller at about half the picture width and floating in the middle of empty black space with its whole outline visible, NOT a waterfall and NOT a vertical curtain, made of glowing cyan and white translucent water, bright light streaks, glowing foam crest, sparkling droplets"),
    "shark-bomb": (9508, "水遁·水鲛弹之术",
        "the silhouette of a shark formed only of glowing cyan flowing water and light, rushing forward, sparkling droplets, no painted face, no teeth"),
    "water-trumpet": (9509, "水遁·水喇叭",
        "a powerful spiralling jet of glowing cyan water blasting forward from a point, bright white rings, sparkling droplets"),
    "water-burst": (9510, "水遁·爆水冲波",
        "a ring-shaped burst of glowing cyan water exploding outward from the centre with radiating light streaks, thin shock rings and sparkling droplets"),
    # 风遁
    "wind-scythe": (9511, "风遁·风之镰",
        "three large crescent blades of pale cyan-white light slicing forward, thin curved air streaks, bright cutting edges"),
    "great-breakthrough": (9512, "风遁·大突破",
        "a huge cone of rushing wind made of pale cyan and white spiralling light streaks with a few flying leaves, bright centre"),
    "whirlwind": (9513, "风遁·旋风",
        "a tall tornado made of fine glowing pale green and white particles and thin swirling light rings, bright core"),
    "wind-vortex-blade": (9514, "风遁·螺旋刃",
        "a bright white-blue sphere of spinning wind with a ring of four huge curved light blades around it like a giant shuriken, spiral streaks"),
    # 雷遁
    "lightning-hound": (9515, "雷遁·雷兽追牙",
        "the silhouette of a leaping wolf-like beast formed only of crackling blue-white lightning arcs, bright glowing core, branching bolts, no fur, no face"),
    "snake-thunder": (9516, "雷遁·蛇雷",
        "several long winding snake-like bolts of blue-white and pale yellow lightning striking forward, crackling forks and sparks"),
    "thunder-dragon": (9517, "雷遁·雷龙",
        "a very large long winding dragon formed only of crackling blue-white lightning arcs, stretching across most of the picture width in a wide S-curve, a head with open jaws made of electricity at one end, absolutely no scales, no skin, no painted body, no base or ground circle"),
    "thunder-strike": (9518, "雷遁·落雷",
        "one thick blinding jagged lightning bolt crashing straight down with branching forks, a burst of blue-white sparks and thin electric rings at the impact point"),
    # 木遁
    "four-pillar-prison": (9519, "木遁·四柱牢之术",
        "four tall thick pillars of bright glowing green energy with faint wood-grain light, rising from the ground arranged as a square cage, leaf-shaped sparks"),
    "flowering-world": (9520, "木遁·花树界降诞",
        "a mass of glowing green roots and trunks of light bursting up from the ground in a fan, with big white-pink blossoms of light and falling petals"),
    "wood-spear": (9521, "木遁·木枪",
        "several long sharp spears of glowing green-gold energy thrusting forward in a fan, faint wood-grain light, leaf-shaped sparks"),
    "wood-chain": (9522, "木遁·木之锁",
        "thick glowing green vine-like roots whipping out and coiling tightly around a point like chains, leaf-shaped sparks"),
    # 土遁 (added after the first twenty)
    "earth-wall": (9523, "土遁·土流壁",
        "a thick wall of rock and packed earth rising up out of the ground, glowing amber cracks and floating dust particles, bright sparks along the top edge"),
    "earth-dragon": (9524, "土遁·土龙弹",
        "a long dragon head made of swirling mud and glowing rock spitting forward, orange-brown glowing core, flying earth chunks and sparkling dust, no scales, no solid body"),
    "earth-split": (9525, "土遁·地割",
        "the ground splitting open in a long jagged crack that glows with bright amber light, rock fragments flying up, dust particles, seen from the side"),
    "rock-rain": (9526, "土遁·岩雨",
        "a shower of large glowing boulders falling from above, each trailing amber sparks and dust, with a burst of golden dust where they land"),
    "earth-prison": (9527, "土遁·土牢堂无",
        "a rounded dome-shaped cell of rock closing in from all sides around a point, glowing amber seams, dust particles, small chains of light"),
    "earth-spikes": (9528, "土遁·土陵返",
        "a row of sharp rock spikes thrusting up out of the ground in a wave, glowing amber tips, flying debris and golden dust"),}
# the element of every picture, for choosing the style references: the first twenty come four to an element, the rest are 土遁
ELEMENT_ORDER = ('fire', 'water', 'wind', 'thunder', 'wood')
ELEMENT_OF_STEM = {stem: (ELEMENT_ORDER[index // 4] if index < 20 else 'earth') for index, stem in enumerate(EFFECTS)}


def main():
    (ART / "prompts").mkdir(parents=True, exist_ok=True)
    (ART / "originals").mkdir(exist_ok=True)
    jobs, assets = [], []
    for stem, (skill_id, name, design) in EFFECTS.items():
        prompt = EFFECT_PROMPT.format(name=name, design=design) + CLEAN
        (ART / "prompts" / f"{stem}.txt").write_text(prompt, encoding="utf-8")
        jobs.append(dict(prompt=prompt, model=MODEL, size="1024x1024", quality="high", output_format="png",
                         background="transparent", out=f"{stem}.png"))
        assets.append(dict(stem=stem, skill_id=skill_id, name=name))
    (ART / "manifest.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()









