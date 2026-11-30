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
        "a compact rolling wave of deep red-orange flame with a dark crimson core and bright yellow tips and ember sparks, the whole wave small and fully inside the picture, about 60 percent of the picture width, with wide empty background on every side"),
    "fire-dragon": (9504, "火遁·龙火之术",
        "a long fire dragon made of orange flame with a glowing yellow head and open jaws lunging forward, spiralling flame tail; about 230 pixels wide and 180 tall"),
    "phoenix-sage-fire": (9505, "火遁·凤仙火之术",
        "a volley of seven small round fireballs fanning out in an arc with short bright trails and sparks; about 220 pixels wide and 160 tall"),
    "fire-claw": (9506, "火遁·烈火爪",
        "three huge curved claws of fire raking down with a hot white-yellow edge and red afterimage, flame sparks; about 200 pixels across"),
    # 水遁
    "water-collision": (9507, "水遁·水碰波",
        "a huge breaking blue sea wave rolling forward with white foam crest and flying spray; about 230 pixels wide and 200 tall"),
    "shark-bomb": (9508, "水遁·水鲛弹之术",
        "a large shark made of swirling deep-blue water shooting forward with a foamy wake and an open toothy mouth; about 230 pixels wide and 170 tall"),
    "water-trumpet": (9509, "水遁·水喇叭",
        "a powerful straight jet of water blasting forward from a point with spiralling rings, white foam and droplets; about 230 pixels wide and 140 tall"),
    "water-burst": (9510, "水遁·爆水冲波",
        "a small round burst of blue water exploding outward as a ring of splash and droplets, about 55 percent of the picture width, floating alone, with wide empty background on every side and no water surface or ground"),
    # 风遁
    "wind-scythe": (9511, "风遁·风之镰",
        "three large pale-green crescent wind blades slicing forward side by side with white speed lines and tiny leaves; about 220 pixels wide and 180 tall"),
    "great-breakthrough": (9512, "风遁·大突破",
        "a thick cone of rushing white-and-pale-cyan wind blasting forward with spiralling gust streaks and flying leaves; about 230 pixels wide and 180 tall"),
    "whirlwind": (9513, "风遁·旋风",
        "a tall tornado of pale green and white wind with a bright core and flying debris-coloured streaks (no smoke); about 160 pixels wide and 230 tall"),
    "wind-vortex-blade": (9514, "风遁·螺旋刃",
        "a spinning disc of compressed cyan wind with many thin bright blades around its rim, trailing spiral streaks; about 200 pixels across"),
    # 雷遁
    "lightning-hound": (9515, "雷遁·雷兽追牙",
        "a beast shaped from blue-white lightning bounding forward with bared fangs and forked electric arcs; about 220 pixels wide and 170 tall"),
    "snake-thunder": (9516, "雷遁·蛇雷",
        "several long snake-shaped yellow-white lightning bolts winding forward and striking, crackling sparks; about 220 pixels wide and 180 tall"),
    "thunder-dragon": (9517, "雷遁·雷龙",
        "a long coiled dragon of blue lightning with glowing white eyes and open jaws, branching electric arcs around it, the whole dragon small and fully inside the picture at about 60 percent of the picture width, with wide empty background on every side"),
    "thunder-strike": (9518, "雷遁·落雷",
        "one thick blinding lightning bolt crashing straight down with a burst of white-blue sparks and radial arcs at the impact; about 150 pixels wide and 230 tall"),
    # 木遁
    "four-pillar-prison": (9519, "木遁·四柱牢之术",
        "four thick brown wooden pillars rising from the ground to form a square cage with green vines between them; about 200 pixels wide and 230 tall"),
    "flowering-world": (9520, "木遁·花树界降诞",
        "a mass of giant twisting tree roots with pink and white blossoms bursting up and spreading in a fan; about 230 pixels wide and 210 tall"),
    "wood-spear": (9521, "木遁·木枪",
        "several sharp wooden spears thrusting forward in a fan, each wrapped in green leaves with pale wood tips; about 230 pixels wide and 150 tall"),
    "wood-chain": (9522, "木遁·木之锁",
        "thick green-brown wooden vines whipping out and coiling like chains around a point with small leaves flying; about 200 pixels across"),
}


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



