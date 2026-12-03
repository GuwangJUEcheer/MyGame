"""Repaint the three player 须佐能乎 forms closer to the anime (Sasuke's purple, solid-looking chakra), through the guarded Seedream door (seedream.py).

    python gen_susanoo_canon.py stand            the three standing pictures (the other poses are painted from them)
    python gen_susanoo_canon.py poses [form...]  every other pose of the forms, each a pose change of the finished standing picture

Pictures land in movie_expansion/susanoo/<form>-<pose>.png on plain black; tools/content_patches/redraw_susanoo_canon.py turns them into the game's swfs.
The references of the first run are the current in-game standing frames (the framing the game sprites rely on), kept in susanoo/refs/.
"""
from __future__ import annotations

import shutil
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image

import seedream

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "susanoo"
REFS = OUT / "refs"

LOOK = ("Japanese anime style game sprite of a giant spirit warrior made of luminous violet-purple energy, a SOLID body (not see-through, not ghostly) "
        "with darker purple shading, crisp dark linework and a bright cyan-white glowing rim along its edges. Plain pure BLACK background, nothing else: "
        "no ground, no person, no text, no watermark.")
FORMS = {
    "bones": ("A giant energy skeleton, a ribcage of curved rib bands around a spine of round joints, a skull-like face with two glowing eyes "
              "and a toothed jaw, long bony arms with big skeletal hands spread out to the sides. Framed from the head down to the pelvis, cut off there.",
              (2304, 1728)),
    "body": ("A giant spirit with a huge muscular humanoid torso with thick striped muscle bands, ribs showing inside the chest, broad shoulders and strong arms "
             "with the hands held in front of the chest, and the long-nosed tengu face with sharp glowing eyes. Framed from the head down to the hips, NO legs.",
             (1728, 2304)),
    "complete": ("A gigantic winged guardian spirit in layered feather-shaped armour plates, big feathered wings spread behind it, a tall crested helmet "
                 "over a stern long-nosed mask face with glowing yellow eyes, a long curved sword in each hand, a wide crouching stance. Full body from helmet to feet.",
                 (2048, 2048)),
}
TEXT_ONLY = {"complete"}   # the model refuses to redraw this form from the picture of the existing figure, so it is painted from the words alone
POSES = {
    "walk_a": "the same figure leaning forward as it moves, one arm swinging forward",
    "walk_b": "the same figure leaning forward as it moves, the other arm swinging forward",
    "attack_wind": "the same figure winding up a huge strike, arms raised high",
    "attack_cut": "the same figure at the moment of a huge strike, arms and blades swung forward",
    "hit": "the same figure recoiling from a blow, head thrown back",
    "stab_thrust": "the same figure with one arm thrust straight forward",
    "sit": "the same figure sitting down cross-legged on the ground, upright back, calm, both katanas laid across its lap, the wings spread behind it",
}
POSES_OF = {"bones": ("walk_a", "walk_b", "attack_wind", "attack_cut", "hit", "stab_thrust"),
            "body": ("walk_a", "walk_b", "attack_wind", "attack_cut", "hit", "stab_thrust"),
            "complete": ("walk_a", "walk_b", "attack_wind", "attack_cut", "hit", "sit")}


def stand_picture(form: str) -> Path:
    return OUT / f"{form}-stand.png"


def paint_stand(form: str) -> None:
    description, size = FORMS[form]
    redraw = "" if form in TEXT_ONLY else "Redraw the reference picture's figure and framing, but closer to the original anime design. "
    prompt = f"{description} {redraw}{LOOK}"
    path = seedream.generate(f"susanoo-{form}-stand", prompt, size, [] if form in TEXT_ONLY else [REFS / f"{form}-stand.png"])
    shutil.copyfile(path, stand_picture(form))
    print("stand", form, path.name, flush=True)


def paint_pose(form: str, pose: str) -> None:
    description, size = FORMS[form]
    prompt = (f"The reference is the finished picture of this figure: keep its look, face, armour, colours and framing exactly, and draw {POSES[pose]}. "
              f"If it is cut off at the waist or hips keep exactly that cut-off with NO legs. {LOOK}")
    path = seedream.generate(f"susanoo-{form}-{pose}", prompt, size, [stand_picture(form)])
    shutil.copyfile(path, OUT / f"{form}-{pose}.png")
    print(form, pose, path.name, flush=True)


def main() -> None:
    OUT.mkdir(exist_ok=True)
    command, forms = sys.argv[1], sys.argv[2:] or list(FORMS)
    with ThreadPoolExecutor(4) as pool:
        if command == "stand":
            list(pool.map(paint_stand, forms))
        else:
            list(pool.map(lambda job: paint_pose(*job), [(form, pose) for form in forms for pose in POSES_OF[form]]))


if __name__ == "__main__":
    main()
