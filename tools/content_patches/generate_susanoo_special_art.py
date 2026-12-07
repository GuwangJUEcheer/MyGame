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

FAITHFUL = (" Copy the reference as FAITHFULLY as possible: the very same pose, camera angle, proportions, outline shapes, armour lines, face, hands and colours, "
            "as if tracing it; do not redesign, mirror, straighten or re-pose anything. Only erase everything that is not the Susanoo: every person, caption, logo, "
            "sky, cloud, mountain, tree, smoke, sand and ground, and complete any part of the body they hid. Plain pure BLACK background, nothing else, and the whole "
            "figure, every flame tip and hand included, stays completely inside the picture with a clear black margin on every side.")
FORMS = {
    "special1": dict(
        references=("ref-red-flame.png",), size=(1792, 1344),
        prompt=("Extract the giant blood-red Susanoo from this anime screenshot and repaint it as a clean game illustration: the huge muscular translucent red body leaning "
                "forward with one clenched fist held in front of the chest and the other arm raised high to the upper right, the crowned horned head with the grinning toothed "
                "mouth and glowing yellow eyes and the gem on the forehead, flames rising from the head and shoulders, thin bright orange-white contour lines over the armour ribs." + FAITHFUL)),
    "special2": dict(
        references=("ref-purple-sasuke.png",), size=(1344, 1792),
        prompt=("Extract only the giant purple Susanoo standing behind the boy in this picture and repaint it as a clean game illustration: the huge violet translucent body "
                "with fine vertical rib lines, the arms crossed over the chest, the spiked crown-like helmet, the long-nosed face with two glowing yellow eyes, and both "
                "hands holding big swirling magenta chakra spheres with flames at the left and right. Remove the boy completely and paint the body where he hid it." + FAITHFUL)),
    "skeleton": dict(
        references=("ref-red-skeleton.png",), size=(1792, 1344),
        prompt=("Extract the giant red skeleton Susanoo from this anime screenshot and repaint it as a clean game illustration: the big skull with two glowing yellow eyes and "
                "a toothed jaw, the strapped ribcage with the horizontal bars, the long arms reaching out to both sides with large bony hands, glowing red-orange contour "
                "lines on translucent blood-red chakra with the red flames behind it." + FAITHFUL)),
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
