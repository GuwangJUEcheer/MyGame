"""The 六道精华 item icon (34x34): a pale glowing orb among floating light motes, painted by Seedream 5.5 with the orb of the supplied picture as reference.

The reference is cropped to the orb alone (no figures). The painting is on magenta, keyed and shrunk into movie_expansion/essence_icon/15022015.png.

    python essence_icon.py <picture with the orb>
"""
from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image

import numpy as np

import seedream

OUT = seedream.ROOT / "essence_icon"
ITEM_ID = 15_022_015
ORB_BOX = (112, 40, 240, 168)           # the orb in the 352x276 picture
PROMPT = ("A game item icon: one soft round glowing orb of pale white and lilac light with a faint ring pattern inside, like a dandelion seed puff made of light, "
          "a few small bright light motes floating around it, thick soft outline, glossy cel shading, chunky readable shapes, in the style of a casual anime MMO item icon. "
          "The orb fills about 70 percent of the picture, centred. Plain flat pure magenta (#FF00FF) background, no shadow, no text, no frame, nothing else in the picture.")


def keyed(picture: Image.Image) -> Image.Image:
    """The background (the model paints its own magenta, so it is measured in the corners) to transparent, with its tint taken out of the rim."""
    pixels = np.asarray(picture.convert("RGB"), dtype=np.float32)
    corners = np.concatenate([pixels[:20, :20].reshape(-1, 3), pixels[-20:, :20].reshape(-1, 3), pixels[:20, -20:].reshape(-1, 3)])
    background = np.median(corners, axis=0)
    alpha = np.clip((np.sqrt(((pixels - background) ** 2).sum(axis=2)) - 45) / 70, 0, 1)
    clean = np.clip((pixels - (1 - alpha[..., None]) * background) / np.maximum(alpha[..., None], 0.25), 0, 255)
    return Image.fromarray(np.dstack([clean, alpha * 255]).astype(np.uint8), "RGBA")


def main(picture: Path) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    reference = OUT / "reference.png"
    orb = Image.open(picture).convert("RGB").crop(ORB_BOX).resize((512, 512), Image.LANCZOS)
    orb.save(reference)
    painted = seedream.generate("essence_icon_15022015", PROMPT, (1024, 1024), [reference], model="dola-seedream-5-5-261028")
    Image.open(painted).save(OUT / "painted.png")
    picture34 = keyed(Image.open(painted))
    picture34 = picture34.crop(picture34.getbbox())
    picture34.thumbnail((32, 32), Image.LANCZOS)
    icon = Image.new("RGBA", (34, 34))
    icon.alpha_composite(picture34, ((34 - picture34.width) // 2, (34 - picture34.height) // 2))
    icon.save(OUT / f"{ITEM_ID}.png")
    print("ok")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
