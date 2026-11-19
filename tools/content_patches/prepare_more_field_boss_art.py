"""Image-model briefs for five more field bosses of the 四战 zone (no API calls); sheets share the field-boss folder."""
import json

from prepare_field_boss_art import ART
from prepare_four_war_zone_art import MONSTER_PROMPT, MODEL

# stem -> (monster id, name, palette, design, runtime sprite height)
BOSSES = {
    "first-hokage": (2100098, "秽土转生·初代火影", "forest green and brown palette",
        "The revived First Hokage Hashirama Senju: long black hair, grey Edo Tensei cracked skin with black eyes, red-and-dark Hokage armor "
        "with a blue-grey tunic, a short leaf-patterned wooden ornament. His attack raises both hands and a thick wooden dragon-like tree "
        "trunk bursts from the ground.", 150),
    "second-hokage": (2100099, "秽土转生·二代火影", "pale blue and white palette",
        "The revived Second Hokage Tobirama Senju: short spiky white hair, red markings under the eyes, grey Edo Tensei cracked skin with "
        "black eyes, blue-and-white armor with a fur-trimmed collar. His attack forms a seal and a wall of water swells in front of him.", 140),
    "edo-nagato": (2100100, "秽土转生·长门", "orange hair and dark robe palette",
        "The revived Nagato, the Pain of the Rinnegan: spiky bright orange hair, grey Edo Tensei cracked skin, purple ripple-patterned Rinnegan "
        "eyes, black chakra receiver piercings, a black cloak with red clouds. His attack raises a hand as if drawing a heavy force.", 150),
    "edo-orochimaru": (2100101, "秽土转生·大蛇丸", "pale white and purple palette",
        "The revived Orochimaru: long straight black hair, pale grey skin with purple marks around the eyes and a slit-pupil yellow gaze, "
        "a long rope-belted white-and-purple robe. His attack opens his mouth and a giant white snake lunges out.", 150),
    "root-colossus": (2100102, "神树根须巨像", "pale grey and violet palette",
        "A colossus woven from the roots of the Divine Tree: a huge hulking humanoid of twisted pale grey-violet roots with a glowing violet "
        "core in the chest, thick root arms, a blank faceless head crowned with thorny roots. Its attack lifts both root fists and slams them down.", 200),
}


def main():
    (ART / "prompts").mkdir(parents=True, exist_ok=True)
    (ART / "originals").mkdir(exist_ok=True)
    jobs, assets = [], []
    for stem, (mob_id, name, palette, design, height) in BOSSES.items():
        prompt = MONSTER_PROMPT.format(name=name, design=design, palette=palette)
        (ART / "prompts" / f"{stem}.txt").write_text(prompt, encoding="utf-8")
        jobs.append(dict(prompt=prompt, model=MODEL, size="1024x1024", quality="high", output_format="png",
                         background="transparent", out=f"{stem}.png"))
        assets.append(dict(stem=stem, name=name, id=mob_id, runtime_height=height))
    (ART / "manifest-more.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs-more.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
