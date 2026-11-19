"""Image-model briefs for three field bosses of the 四战 zone (no API calls)."""
import json

from prepare_four_war_zone_art import MONSTER_PROMPT, MODEL, ROOT

ART = ROOT / "output/imagegen/field-bosses"

# stem -> (monster id, name, palette, design, runtime sprite height)
BOSSES = {
    "treasure-rat": (2100095, "守财鼠", "warm brown and gold palette",
        "A greedy Treasure Rat: a plump brown rat standing upright, wearing a tiny gold crown and a red cape, hugging a huge bulging sack "
        "overflowing with gold coins, gold coins scattered at its feet, a cunning grin with two big front teeth. Its attack throws handfuls of "
        "gold coins and bites.", 120),
    "black-zetsu": (2100096, "黑绝", "jet black and white palette",
        "Black Zetsu: a tall slim figure split into a glossy jet-black half and a white half, a leaf-like hood opening around the head, "
        "glowing yellow eyes, thin sharp arms, a menacing calm look. Its attack stretches a black arm that lashes forward as a sharp spike.", 160),
    "ten-tails-cub": (2100097, "十尾幼体", "ash grey and violet palette",
        "A young Ten-Tails beast: a squat bulky creature with a large single red ripple-patterned eye on a big round head, pale grey-violet "
        "hide, short thick limbs, small horns, several thin tentacle tails behind it. Its attack opens its mouth and fires a violet blast.", 180),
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
    (ART / "manifest.json").write_text(json.dumps(assets, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
