"""Paints the extra 须佐能乎 effects for the 写轮眼 settings (BytePlus ModelArk, Seedream 5.5, image to image) after the anime pictures the owner supplied.

  special1  须佐二阶段特殊1   the red flame-lined Susanoo        <- ref-red-flame.png (aaa.jpg)
  special2  须佐二阶段特殊2   the purple Sasuke Susanoo          <- ref-purple-sasuke.png (aaaaaa.png)
  skeleton  须佐一阶段赤红    the red skeleton Susanoo           <- ref-red-skeleton.png (aaaaaaaaaa.webp)

All three also get ref-game-second-form.png (the game's own second-form Susanoo) as the second reference, so the figure keeps the game's framing
(torso only, front view). Every call goes through movie_expansion/tools/seedream.py (priced, budget-checked, cached, written to generation_cost.json);
this script additionally writes output/imagegen/susanoo-special/calls.json with the full prompt and references of each call.
One picture per form, no automatic retries. Run: python generate_susanoo_special_art.py [special1 special2 skeleton]
"""
from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
GAME = HERE.parents[1]
sys.path.insert(0, str(GAME / "movie_expansion"))
from tools import seedream  # noqa: E402

OUT = GAME / "output/imagegen/susanoo-special"
REFS = OUT / "refs"
CALLS = OUT / "calls.json"

TAIL = (" The FIRST reference is the colour, glow and linework to copy; the SECOND reference only shows the framing and the clean game-sprite style. "
        "Remove every person, caption, logo, sky, cloud, mountain, tree, smoke and ground. Plain pure BLACK background, nothing else, and the whole figure, "
        "including every flame tip and hand, stays completely inside the picture with a clear black margin on every side.")
FORMS = {
    "special1": dict(
        references=("ref-red-flame.png", "ref-game-second-form.png"), size=(1344, 1792),
        prompt=("Redraw the huge red Susanoo of the FIRST reference as a clean flat anime game-sprite illustration, front view, upper body only, cut off at the hips, "
                "standing level and symmetrical: a muscular translucent body of blood-red chakra, thin bright orange-white glowing contour lines running over the body "
                "and the armour ribs, a crowned head with a grinning toothed mouth and two glowing yellow eyes, huge clenched fists held in front of the chest, "
                "flame tongues rising from the shoulders. Keep its blood-red and orange colouring and glow exactly." + TAIL)),
    "special2": dict(
        references=("ref-purple-sasuke.png", "ref-game-second-form.png"), size=(1344, 1792),
        prompt=("Redraw the purple Susanoo that stands behind the person in the FIRST reference as a clean flat anime game-sprite illustration, front view, upper body only, "
                "cut off at the hips, standing level and symmetrical: a huge translucent violet-purple chakra body with fine vertical armour-rib lines, a long-nosed "
                "helmeted face with two glowing yellow eyes, both fists wreathed in swirling magenta chakra flames held out in front, soft violet haze at the edges. "
                "Keep its violet, purple and magenta colouring and glow exactly." + TAIL)),
    "skeleton": dict(
        references=("ref-red-skeleton.png", "ref-game-second-form.png"), size=(1792, 1344),
        prompt=("Redraw the red skeleton Susanoo of the FIRST reference as a clean flat anime game-sprite illustration, front view, upper body only, cut off at the pelvis: "
                "a skull face with two glowing yellow eyes and a toothed jaw, a wide ribcage of curved chakra bands around a spine of round joints, long bony arms spread "
                "wide with big open skeletal hands, translucent blood-red chakra with bright red-orange glowing contour lines and a soft red haze. "
                "Keep its red colouring and glow exactly." + TAIL)),
}


def load_calls() -> list:
    return json.loads(CALLS.read_text(encoding="utf-8")) if CALLS.exists() else []


def paint(form: str) -> Path:
    spec = FORMS[form]
    references = [REFS / name for name in spec["references"]]
    before = seedream.load_ledger()["total_usd"]
    estimate = seedream.estimate(*spec["size"], len(references))
    print(f"{form}: estimate {estimate} USD, spent so far {before}", flush=True)
    status, path, error = "ok", None, ""
    try:
        path = seedream.generate(f"susanoo-{form}", spec["prompt"], spec["size"], references)
        shutil.copyfile(path, OUT / f"{form}-stand.png")
    except Exception as exc:       # recorded, not retried
        status, error = "failed", str(exc)
    spent = round(seedream.load_ledger()["total_usd"] - before, 4)
    CALLS.write_text(json.dumps(load_calls() + [dict(form=form, model=seedream.MODEL, size="x".join(map(str, spec["size"])), prompt=spec["prompt"], references=list(spec["references"]),
                                                       estimated_usd=estimate, charged_usd=spent, status=status, error=error, result=str(path) if path else "")], ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{form}: {status} {error} charged {spent}", flush=True)
    return path


if __name__ == "__main__":
    for name in sys.argv[1:] or list(FORMS):
        paint(name)
