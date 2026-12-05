"""Full-body versions of the two big effect paintings of 昼虎 and 夜凯 (secret_art_effects.py painted only the heads), extended by Seedream 5.5 from the existing head paintings so the
head, colours and style stay, on pure black. The beast faces right (its head leads) and the body trails to the left.

  hirudora_full   a leaping tiger of compressed air: head, torso, four legs with claws, tail
  yorugai_full    a dragon of blood-red chakra: head, a long continuous coiling body, tail

    python secret_art_fullbody.py [hirudora|yorugai] [--force]
"""
from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image

import seedream

OUT = seedream.ROOT / "secret_art"
SIZE = (2048, 1024)
ARTS = {
    "hirudora": dict(
        source="hirudora.png",
        prompt=("Extend the head of the first reference picture into a complete leaping tiger seen from the side, facing right, keeping exactly the same head, the same painting style, the same "
                "translucent white and pale blue compressed-air look and the same white radial speed lines. The whole animal must be visible and complete: the roaring head at the right, a "
                "powerful muscular torso behind it, four legs stretched out in a pounce with curved claws, and a long tail streaming to the left, the body fading into short trails of air at the "
                "tail. Compact, one single animal made of compressed air, nothing cropped at the edges. No outlines, no text, no people, no ground, nothing else. Pure black background.")),
    "yorugai": dict(
        source="yorugai.png",
        prompt=("Extend the head of the first reference picture into a complete serpentine dragon seen from the side, facing right, keeping exactly the same head, the same painting style, the "
                "same blood-red and crimson chakra colours, the same glowing yellow eyes and horns. The whole dragon must be visible and complete: the roaring head at the right, then a long "
                "continuous sinuous body with clear bends and scales rolling back to the left, small clawed legs along the body, and a tapering tail with a flame-like tip at the far left, with some "
                "trailing red streaks and embers. One single dragon, the body clearly outlined and not hidden by glow, nothing cropped at the edges. No text, no people, no ground, nothing else. "
                "Pure black background.")),
}


def main() -> None:
    names = [name for name in sys.argv[1:] if not name.startswith("--")] or list(ARTS)
    force = "--force" in sys.argv
    for name in names:
        art = ARTS[name]
        references = [OUT / art["source"], OUT / f"{name}_ref0.png"]
        painted = seedream.generate(f"secret_art_{name}_full", art["prompt"], SIZE, references, force=force)
        Image.open(painted).convert("RGB").save(OUT / f"{name}_full.png")
        print(name, "ok", painted, flush=True)


if __name__ == "__main__":
    sys.exit(main())
