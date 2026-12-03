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

LOOK = ("Japanese anime style game sprite of a giant spirit warrior made of luminous BLUE-VIOLET chakra (periwinkle, exactly between blue and purple), a SOLID body "
        "(not see-through, not ghostly) with darker blue-violet shading, crisp dark linework and a bright pale-blue glowing rim along its edges. "
        "Plain pure BLACK background, nothing else: no clouds, no sky, no ground, no small person, no text, no watermark.")
FORMS = {
    "bones": ("A giant energy skeleton, a ribcage of curved rib bands around a spine of round joints, a skull-like face with two glowing eyes "
              "and a toothed jaw, long bony arms with big skeletal hands spread out to the sides. Framed from the head down to the pelvis, cut off there.",
              (2304, 1728)),
    "body": ("The third-stage giant spirit, copied from the FIRST reference: a huge muscular upper body seen from the front, enormous shoulders and thick arms bent upwards "
             "with the hands beside the head and two fingers pointing up in a hand seal, a ribcage of round rib bands in the middle of the chest, a horned crested head "
             "with glowing eyes, the chakra flickering like flames along the outline. Framed from the head down to the waist, NO legs.",
             (1728, 2304)),
    "complete": ("The complete giant spirit warrior, copied from the FIRST reference and its face from the SECOND: a towering armoured figure in a layered robe with a sash, "
                 "big rectangular armour plates on the shoulders and arms, tall plated wings behind it, a long-nosed mask-like face with a gem on the forehead, "
                 "a wild flame-shaped mane of chakra around the head, glowing eyes, a long sword in each hand. Front view, standing, full body from head to feet.",
                 (2048, 2048)),
}
DESIGNS = {"body": ("body-design.png",), "complete": ("complete-design.png", "complete-face.png")}   # the owner's pictures of the original design
POSE_ALONE = ("bones",)    # the skeleton was kept as it was: it has no design pictures and is not repainted


def stand_picture(form: str) -> Path:
    return OUT / f"{form}-stand.png"


def paint_stand(form: str) -> None:
    description, size = FORMS[form]
    designs = [REFS / name for name in DESIGNS[form]]
    prompt = f"{description} Follow the original design closely, but draw it as a clean game sprite. {LOOK}"
    for references in (designs, designs[:1], []):          # the model sometimes refuses a copy of a famous design: a refused request is not billed, so try with fewer pictures
        try:
            path = seedream.generate(f"susanoo-{form}-stand-v2", prompt, size, references)
            break
        except RuntimeError as refused:
            if "copyright" not in str(refused):
                raise
            print(form, "refused with", len(references), "design pictures", flush=True)
    else:
        raise RuntimeError(f"{form}: refused even from the words alone")
    shutil.copyfile(path, stand_picture(form))
    print("stand", form, path.name, flush=True)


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


def paint_pose(form: str, pose: str) -> None:
    description, size = FORMS[form]
    prompt = (f"The reference is the finished picture of this figure: keep its look, face, armour, colours and framing exactly, and draw {POSES[pose]}. "
              f"If it is cut off at the waist or hips keep exactly that cut-off with NO legs. {LOOK}")
    path = seedream.generate(f"susanoo-{form}-{pose}-v2", prompt, size, [stand_picture(form)])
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
