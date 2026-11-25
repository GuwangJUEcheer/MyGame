"""Rebuild the recoloured icons of the top tiers from the 120 originals (step 3 超影, 4 准六道, 5 六道); the item records already point at
these swf names. Only the steps named are written: the painted icons of the earlier tiers must not be overwritten.

Run with a Pillow-enabled Python:  py -3 repaint_top_tiers.py [--steps 5] [--preview out.png]
"""
import argparse
from pathlib import Path

from PIL import Image

from gen_gear_icons import SOURCE_IDS, TOP_TIERS, build_icon, original_icon


def preview(results: dict, steps: list[int], path: Path) -> None:
    scale, cell = 4, 34 * 4 + 6
    rows = 1 + len(steps)
    sheet = Image.new("RGBA", (9 * cell, 3 * rows * cell), (60, 60, 70, 255))
    for number, source in enumerate(SOURCE_IDS):
        column, block = number % 9, number // 9
        for row, image in enumerate((original_icon(source), *(results[(source, step)] for step in steps))):
            sheet.alpha_composite(image.resize((34 * scale,) * 2, Image.NEAREST), (column * cell + 3, (block * rows + row) * cell + 3))
    sheet.save(path)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--steps", type=int, nargs="+", default=[5], choices=sorted(TOP_TIERS))
    parser.add_argument("--preview", type=Path)
    arguments = parser.parse_args()
    results = {(source, step): build_icon(source, step, TOP_TIERS)[1] for source in SOURCE_IDS for step in arguments.steps}
    print("wrote", len(results), "icons")
    if arguments.preview:
        preview(results, arguments.steps, arguments.preview)


if __name__ == "__main__":
    main()
