"""Image-model briefs for 21 effects (no API calls): a signature skill for every new zone / arc monster and field boss
and the burst shown when a 元宝袋 is picked up. Each is one 4 x 4 effect sheet."""
import json

from prepare_four_war_zone_art import EFFECT_PROMPT, MODEL, ROOT

ART = ROOT / "output/imagegen/signature-skills"
CLEAN = ("\nIMPORTANT: every pixel outside the effect itself must be fully transparent (alpha 0); NO smoke, NO fog, NO haze, NO ground, "
         "no grey, white or coloured backdrop anywhere.\n")

# stem -> (skill id, name, design)
EFFECTS = {
    # ordinary monsters of the 四战 zone
    "zetsu-claw": (9421, "白绝爪袭",
        "three pale white-green curved claw slash arcs ripping across with thin leaf-green sparks; about 200 pixels wide and 180 tall"),
    "root-spikes": (9422, "根须突刺",
        "a burst of sharp pale grey-violet root spikes thrusting up from the ground in a fan with glowing violet spores; about 200 pixels wide and 220 tall"),
    "edo-fireball": (9423, "秽土火球",
        "a swirling orange fireball with a dull grey-purple outer glow exploding outward with ember sparks; about 210 pixels across"),
    "warp-slash": (9424, "瞬身斩",
        "a bright orange spiral warp ring with black angular slash streaks crossing through it; about 210 pixels across"),
    "void-cannon": (9425, "黑球炮",
        "a glossy pure-black sphere with violet rim light firing a short black beam and rippling shockwave rings; about 220 pixels wide"),
    "great-sword": (9426, "大剑斩",
        "one huge silver crescent sword slash with a deep-blue energy edge and white speed streaks; about 220 pixels wide and 200 tall"),
    "violet-flame": (9427, "紫炎术",
        "a swirling violet and magenta flame vortex bursting outward with small purple embers; about 200 pixels across"),
    "ground-slam": (9428, "重拳震地",
        "a shockwave ring racing outward along the ground with cracked stone fragments and brown dust-coloured streaks (but no smoke), rising up; about 220 pixels wide and 150 tall"),
    "thunder-fist": (9429, "雷拳",
        "a blue-white lightning burst wrapped around a clenched fist impact point with branching forked electric arcs; about 200 pixels across"),
    "water-shark": (9430, "水鲨冲",
        "a leaping shark made of blue water crashing forward with a foamy wave and spray; about 220 pixels wide and 180 tall"),
    "crab-pinch": (9431, "蟹钳夹击",
        "two giant red-orange crab claws closing together in a snap with a white impact flash and water droplets; about 200 pixels across"),
    "spin-kick": (9432, "连环腿",
        "several overlapping green-and-orange spinning kick arc trails with white speed lines and small impact stars; about 210 pixels across"),
    # field bosses
    "coin-rain": (9433, "金币雨",
        "a shower of shiny gold coins and a few gold ingots bursting up and raining down with warm golden sparkles; about 200 pixels wide and 230 tall"),
    "black-thorns": (9434, "黑刺",
        "a cluster of long jet-black spikes lashing out from a point in a fan with thin white edge highlights; about 220 pixels wide and 180 tall"),
    "tailed-bomb": (9435, "尾兽玉",
        "a huge violet-black tailed beast bomb: a dense dark sphere with a violet halo and a growing shockwave, exploding outward; about 220 pixels across"),
    "root-slam": (9436, "根须砸击",
        "two huge twisted grey-violet root fists slamming down with a spreading ring of violet spores and splintered roots; about 220 pixels wide and 200 tall"),
    "wood-dragon": (9437, "木龙之术",
        "a thick brown-and-green wooden dragon made of twisting tree trunks and leaves lunging forward with leaf particles; about 220 pixels wide and 200 tall"),
    "water-prison": (9438, "水牢之术",
        "a translucent blue sphere of water with swirling currents and rising bubbles, a bright rim and small splashes; about 190 pixels across"),
    "planetary-devastation": (9439, "地爆天星",
        "a huge dark sphere with a violet rim lifting a swarm of floating rock fragments around it with thin dark lightning; about 220 pixels across"),
    "great-serpent": (9440, "大蛇出击",
        "a giant white snake with yellow slit eyes lunging forward with open fangs and purple chakra swirls; about 220 pixels wide and 200 tall"),
    # picking up a 元宝袋
    "yuanbao-burst": (9441, "元宝光",
        "a golden burst for picking up treasure: a rising spray of gold ingots and coins with bright yellow sparkles and a soft golden flare; about 190 pixels wide and 230 tall"),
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
