"""Rebuild the 超影 (150) and 六道 (160) equipment icons from the 120 originals; the item records already point at these swf names.

Run with a Pillow-enabled Python:  py -3 repaint_top_tiers.py [--preview out.png]
"""
import sys
from pathlib import Path

from PIL import Image

from gen_gear_icons import SOURCE_IDS, TOP_TIERS, build_icon, original_icon


def main() -> None:
    results = {(source, step): build_icon(source, step, TOP_TIERS)[1] for source in SOURCE_IDS for step in TOP_TIERS}
    print("wrote", len(results), "icons")
    if "--preview" in sys.argv:
        scale, cell = 4, 34 * 4 + 6
        sheet = Image.new("RGBA", (9 * cell, 9 * cell), (60, 60, 70, 255))
        for number, source in enumerate(SOURCE_IDS):
            column, block = number % 9, number // 9
            for row, image in enumerate((original_icon(source), results[(source, 3)], results[(source, 4)])):
                sheet.alpha_composite(image.resize((34 * scale,) * 2, Image.NEAREST), (column * cell + 3, (block * 3 + row) * cell + 3))
        sheet.save(Path(sys.argv[sys.argv.index("--preview") + 1]))


if __name__ == "__main__":
    main()
