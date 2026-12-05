"""The two big effect paintings of 昼虎 and 夜凯 (9533, 9534), painted by Seedream 5.5 from the user's reference pictures on pure black.

  hirudora   a roaring tiger of compressed air, white and pale blue          (refs: the anime still, the manga page without its figure)
  yorugai    a colossal dragon of blood-red chakra with glowing yellow eyes  (refs: the dragon face, the dragon of the wide shot without the figure)

Each reference is cropped to the beast alone. The paintings go to movie_expansion/secret_art/<name>.png; the frames are made from them by
tools/content_patches/add_secret_arts.py (the beast sweeps from the caster to the screen edge).

    python secret_art_effects.py
"""
from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image

import seedream

DOWNLOADS = Path.home() / "Downloads"
OUT = seedream.ROOT / "secret_art"
MODEL = "dola-seedream-5-5-261028"
SIZE = (1536, 1024)
ARTS = {
    "hirudora": dict(
        refs=(("昼虎1.jpg", None), ("昼虎2.jpg", (0, 0, 500, 560))),
        prompt=("Recreate the beast of the two reference pictures as a luminous spell effect, keeping their composition: a gigantic roaring tiger head seen from the front, slightly turned to the right, "
                "mouth stretched wide open with long curved fangs and rows of teeth, narrowed fierce eyes, thick brow stripes, ears flattened back, made of compressed air: translucent white and pale "
                "blue, with many thin white radial speed lines and shock lines streaking outward from the mouth like in the reference, bright white-hot glow inside the mouth, glowing particles. "
                "No outlines, no text, no people, nothing else. Pure black background.")),
    "yorugai": dict(
        refs=(("夜1.webp", None), ("夜2.webp", (290, 40, 640, 300))),
        prompt=("Recreate the beast of the two reference pictures as a luminous spell effect, keeping their composition: a colossal horned dragon head seen from the front, slightly turned to the right, "
                "glowing yellow eyes with swirl patterns above them, long curling whiskers and many thorn-like horns around the head, two round nostrils, a wide roaring mouth with sharp teeth, "
                "made of blood-red and crimson chakra with a dark red aura and floating red rock fragments around it, glowing particles. "
                "No outlines, no text, no people, nothing else. Pure black background.")),
}


def reference(name: str, box: tuple[int, int, int, int] | None, target: Path) -> Path:
    picture = Image.open(DOWNLOADS / name).convert("RGB")
    if box:
        picture = picture.crop(box)
    picture.save(target)
    return target


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, art in ARTS.items():
        refs = [reference(file, box, OUT / f"{name}_ref{index}.png") for index, (file, box) in enumerate(art["refs"])]
        painted = seedream.generate(f"secret_art_{name}", art["prompt"], SIZE, refs, model=MODEL)
        Image.open(painted).save(OUT / f"{name}.png")
        print(name, "ok", flush=True)


if __name__ == "__main__":
    sys.exit(main())
