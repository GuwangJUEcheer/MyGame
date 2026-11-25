"""Image-model briefs for the 九尾之乱 event (no API calls): the 大佛 the masked man calls (a 16-pose sprite sheet) and the 水陣壁
shield effect (a 4 x 4 effect sheet). The masked man himself wears the art of the orange-mask 带土."""
import json

from prepare_four_war_zone_art import EFFECT_PROMPT, MODEL, MONSTER_PROMPT, ROOT
from prepare_signature_skill_art import CLEAN

ART = ROOT / "output/imagegen/masked-man"

GREAT_BUDDHA = ("great-buddha", "Great Buddha statue", "weathered grey stone with old gold leaf and a faint violet glow in the cracks",
    "A colossal ancient Buddha statue come to life, summoned by a masked man: a standing stone Thousand-Armed Buddha, broad and heavy, calm "
    "closed eyes and a serene carved face, a tall stone crown, a ring of many carved stone arms fanned out behind its shoulders like a halo, "
    "cracked weathered stone with flecks of gold leaf, dust falling from its joints. Menacing through sheer size, not a monster face. "
    "His attack: the many arms thrust forward together in a single heavy palm strike.", 230)
WATER_WALL = ("water-wall", 9466, "水陣壁",
    "a tall curved wall of clear blue water rising around the centre like a protective dome, with bright white foam edges, swirling currents "
    "and rising bubbles; about 190 pixels wide and 230 tall")


def main():
    for folder in ("prompts", "originals"):
        (ART / folder).mkdir(parents=True, exist_ok=True)
    stem, name, palette, design, height = GREAT_BUDDHA
    effect_stem, skill_id, effect_name, effect_design = WATER_WALL
    jobs = [
        dict(prompt=MONSTER_PROMPT.format(name=name, design=design, palette=palette), model=MODEL, size="1024x1024", quality="high",
             output_format="png", background="transparent", out=f"{stem}.png"),
        dict(prompt=EFFECT_PROMPT.format(name=effect_name, design=effect_design) + CLEAN, model=MODEL, size="1024x1024", quality="high",
             output_format="png", background="transparent", out=f"{effect_stem}.png"),
    ]
    for job in jobs:
        (ART / "prompts" / job["out"].replace(".png", ".txt")).write_text(job["prompt"], encoding="utf-8")
    (ART / "jobs.jsonl").write_text("\n".join(json.dumps(job, ensure_ascii=False) for job in jobs) + "\n", encoding="utf-8")
    print(f"Prepared {len(jobs)} model briefs under {ART}")


if __name__ == "__main__":
    main()
