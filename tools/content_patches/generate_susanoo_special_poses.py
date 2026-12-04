"""Paints the fighting poses of the three extra 须佐 (see generate_susanoo_special_art.py), image to image from each form's standing picture.

Each pose is a Seedream 5.5 call with the standing picture as the only reference, written to output/imagegen/susanoo-special/<form>-<pose>.png, which
add_susanoo_special_faces.py then uses instead of a swayed copy of the standing picture. Every call is logged with its prompt in poses-calls.json; no retries.
Run: python generate_susanoo_special_poses.py [form ...]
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
CALLS = OUT / "poses-calls.json"
SIZES = {"special1": (1792, 1344), "special2": (1344, 1792), "skeleton": (1792, 1344)}
SAME = (" Exactly the same giant figure as the reference: same painting style, colours, glow, linework, armour lines, face, size and position in the picture, "
        "only the pose changes. Plain pure BLACK background, nothing else, and the whole figure stays completely inside the picture with a clear black margin on every side.")
POSES = {
    "attack_wind": "The figure winds up an attack: the upper body leans back and turns a little, the striking arm is drawn far back beside the body with the fist clenched, the other arm guards the chest.",
    "attack_cut": "The figure finishes a heavy swing: the upper body lunges forward and leans into the blow, the striking arm sweeps across and down in front with the fist or open hand reaching forward, the other arm pulled back.",
    "stab_thrust": "The figure thrusts straight forward: the upper body stretches toward the viewer, both arms driven forward together with the hands or fists leading, shoulders square.",
    "hit": "The figure is struck and recoils: the upper body tips backwards, the head is thrown back, both arms flung out and loosened, the glow flickers a little brighter.",
}


def load_calls() -> list:
    return json.loads(CALLS.read_text(encoding="utf-8")) if CALLS.exists() else []


def paint(form: str, pose: str) -> None:
    reference = OUT / f"{form}-stand.png"
    prompt = "Repaint the figure of the reference in a new pose. " + POSES[pose] + SAME
    before = seedream.load_ledger()["total_usd"]
    estimate = seedream.estimate(*SIZES[form], 1)
    status, path, error = "ok", None, ""
    try:
        path = seedream.generate(f"susanoo-{form}-{pose}", prompt, SIZES[form], [reference])
        shutil.copyfile(path, OUT / f"{form}-{pose}.png")
    except Exception as exc:       # recorded, not retried
        status, error = "failed", str(exc)
    spent = round(seedream.load_ledger()["total_usd"] - before, 4)
    CALLS.write_text(json.dumps(load_calls() + [dict(form=form, pose=pose, model=seedream.MODEL, size="x".join(map(str, SIZES[form])), prompt=prompt, references=[reference.name],
                                                       estimated_usd=estimate, charged_usd=spent, status=status, error=error)], ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(form, pose, status, error, spent, flush=True)


if __name__ == "__main__":
    for form in sys.argv[1:] or list(SIZES):
        for pose in POSES:
            paint(form, pose)
