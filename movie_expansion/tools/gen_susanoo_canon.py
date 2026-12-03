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

LOOK = ("Keep the exact colours, linework and level of detail of the reference picture (the third-stage spirit is light sky-blue and translucent with a bright glowing rim, "
        "the complete spirit is deep cobalt-blue inked comic art). Plain pure BLACK background, nothing else: no clouds, no sky, no ground, no rocks, no smoke, no small person, no text, no watermark.")
FORMS = {
    "bones": ("A giant energy skeleton, a ribcage of curved rib bands around a spine of round joints, a skull-like face with two glowing eyes "
              "and a toothed jaw, long bony arms with big skeletal hands spread out to the sides. Framed from the head down to the pelvis, cut off there.",
              (2304, 1728)),
    "body": ("The third-stage giant spirit of the reference picture: huge muscular upper body, thick arms bent upwards with the hands beside the head, a glowing ribcage of "
             "rib bands and a spine, a horned crested head with a calm face, chakra flames along the outline. Framed from the head down to the waist, NO legs.",
             (1728, 2304)),
    "complete": ("The complete giant spirit of the FIRST reference picture (deep blue flame-shaped hair, long-nosed mask, huge square-gridded armour plate on the arm, tall brick-patterned slabs behind, "
                 "layered robe with a wide sash and gridded skirt-armour, a sword at its side) with the face of the SECOND reference picture (snouted mask, red eyes, jewel on the forehead). "
                 "Whole body from head to feet.",
                 (1728, 2304)),
}
DESIGNS = {"body": ("body-design.png",), "complete": ("complete-design-clean.png", "complete-face.png")}   # the owner's pictures of the original design; the clean one is the figure cut out of its page
POSE_ALONE = ("bones",)    # the skeleton was kept as it was: it has no design pictures and is not repainted


def stand_picture(form: str) -> Path:
    return OUT / f"{form}-stand.png"


def paint_stand(form: str) -> None:
    description, size = FORMS[form]
    designs = [REFS / name for name in DESIGNS[form]]
    prompt = f"{description} Follow the original design closely, but draw it as a clean game sprite. {LOOK}"
    for references in (designs, designs[:1], []):          # the model sometimes refuses a copy of a famous design: a refused request is not billed, so try with fewer pictures
        try:
            path = seedream.generate(f"susanoo-{form}-stand-v3", prompt, size, references)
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
    "sit": "the same figure sitting down cross-legged on the ground, upright back, calm",
}
POSES_OF = {"bones": ("walk_a", "walk_b", "attack_wind", "attack_cut", "hit", "stab_thrust"),
            "body": ("walk_a", "walk_b", "attack_wind", "attack_cut", "hit", "stab_thrust"),
            "complete": ("walk_a", "walk_b", "attack_wind", "attack_cut", "hit", "sit")}


def paint_pose(form: str, pose: str) -> None:
    description, size = FORMS[form]
    prompt = (f"The reference is the finished picture of this figure: keep its look, face, armour, colours and framing exactly, and draw {POSES[pose]}. "
              f"If it is cut off at the waist or hips keep exactly that cut-off with NO legs. {LOOK}")
    path = seedream.generate(f"susanoo-{form}-{pose}-v3", prompt, size, [stand_picture(form)])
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
