"""The three 柔拳 secret-scroll icons (秘笈 of 八卦空掌, 八卦空壁掌, 八卦掌回天), 34x34 like the eight that exist.

Each is painted by Seedream 5.5 with the existing 空天秘笈 icon (enlarged) as the style reference, on magenta, then keyed and shrunk to 34x34 into
movie_expansion/scroll_icons/<item id>.png. No work title or character name goes into a prompt.

    python scroll_icons.py
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image

import seedream
from extract_mob_refs import frames_of

HERE = Path(__file__).resolve().parent
GAME = HERE.parents[1]
OUT = seedream.ROOT / "scroll_icons"
SOURCE_ICON = GAME / "www/act_web_nya_208_isolated/swf/TeShuWuPin/TeShuWuPin_15033008_info.swf"
MODEL = "dola-seedream-5-5-261028"
ICONS = {
    15_033_009: "a deep sky-blue cover with silver-white trim and a pale-gold palm symbol on the front, a faint white glow",
    15_033_010: "a deep violet cover with gold trim and a gold open-palm symbol framed by a small square wall on the front, a faint purple glow",
    15_033_011: "a black cover with bright gold trim and a large gold sun-like open-palm symbol on the front, a golden glow around the book",
}
PROMPT = ("A game item icon in the same style as the reference picture: one closed ancient martial-arts secret manual book seen from a slight angle, thick rounded outline, glossy "
          "cel shading, chunky readable shapes, {look}. The book fills about 80 percent of the picture, centred. Plain flat pure magenta (#FF00FF) background, no shadow, no text, "
          "no frame, nothing else in the picture.")


def keyed(picture: Image.Image) -> Image.Image:
    """Magenta background to transparent, with a soft edge."""
    rgb = np.asarray(picture.convert("RGB"), dtype=np.float32)
    distance = np.sqrt(((rgb - np.array([255, 0, 255], dtype=np.float32)) ** 2).sum(axis=2))
    alpha = np.clip((distance - 60) / 90, 0, 1)
    clean = np.clip((rgb - (1 - alpha[..., None]) * np.array([255, 0, 255], dtype=np.float32)) / np.maximum(alpha[..., None], 0.2), 0, 255)   # the magenta mixed into the rim is taken back out
    return Image.fromarray(np.dstack([clean, alpha * 255]).astype(np.uint8), "RGBA")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    reference = OUT / "style_reference.png"
    icon = next(iter(frames_of(SOURCE_ICON).values()))
    canvas = Image.new("RGB", (512, 512), (255, 0, 255))
    big = icon.resize((384, 384), Image.LANCZOS)
    canvas.paste(big, (64, 64), big)
    canvas.save(reference)
    for item_id, look in ICONS.items():
        path = seedream.generate(f"scroll_icon_{item_id}", PROMPT.format(look=look), (1024, 1024), [reference], model=MODEL)
        picture = keyed(Image.open(path))
        box = picture.getbbox()
        picture = picture.crop(box)
        picture.thumbnail((32, 32), Image.LANCZOS)
        icon34 = Image.new("RGBA", (34, 34))
        icon34.alpha_composite(picture, ((34 - picture.width) // 2, (34 - picture.height) // 2))
        icon34.save(OUT / f"{item_id}.png")
        Image.open(path).save(OUT / f"{item_id}_painted.png")
        print(item_id, "ok", flush=True)


if __name__ == "__main__":
    sys.exit(main())
