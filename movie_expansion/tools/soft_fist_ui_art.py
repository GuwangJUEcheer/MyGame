"""Art for the three extra stages of the 柔拳 page: a character picture each (like the eight UISwf_RouQuanChar<n>.swf) and a round stage button each.

The image model refused to paint this character (the output looked like a protected character), and it was not asked again with another wording. Instead the pictures are
made from the stage-8 ones by image processing: the character gets a glowing aura of the stage's colour (blue, violet, gold) and a slight tint, the round button is the stage-8
button with its colours turned to the same hue. Results: movie_expansion/soft_fist_ui/char<n>.png and button<n>.png.

    python soft_fist_ui_art.py
"""
from __future__ import annotations

import colorsys
import sys
import zlib
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
GAME = HERE.parents[1]
sys.path.insert(0, str(GAME / "tools" / "content_patches"))
from gen_gear_icons import decode_bitmap, read_tags  # noqa: E402

UI = GAME / "www/act_web_nya_208_isolated/swf/UISwf"
OUT = GAME / "movie_expansion" / "soft_fist_ui"
CHAR_SIZE = (71, 99)
BUTTON_SIZE = 37
STAGES = {
    9: dict(glow=(110, 190, 255), tint=210, radius=3),
    10: dict(glow=(190, 110, 255), tint=275, radius=4),
    11: dict(glow=(255, 205, 70), tint=45, radius=5),
}
def bitmaps(name: str) -> list[Image.Image]:
    raw = (UI / name).read_bytes()
    body = zlib.decompress(raw[8:]) if raw[:3] == b"CWS" else raw[8:]
    _, tags = read_tags(body)
    return [decode_bitmap(code, data)[1].convert("RGBA") for code, data in tags if code in (20, 21, 35, 36)]


def tinted_rim(base: Image.Image, hue: int) -> Image.Image:
    """The stage-8 button with its colours turned to the given hue (degrees)."""
    array = np.asarray(base, dtype=np.float32) / 255
    result = array.copy()
    for y in range(base.height):
        for x in range(base.width):
            red, green, blue, alpha = array[y, x]
            _, saturation, value = colorsys.rgb_to_hsv(red, green, blue)
            result[y, x, :3] = colorsys.hsv_to_rgb(hue / 360, max(saturation, 0.5), value)
    return Image.fromarray((result * 255).astype(np.uint8), "RGBA")


def button_of(character: Image.Image, hue: int, template: Image.Image) -> Image.Image:
    head = character.crop((0, 0, character.width, int(character.height * 0.42)))
    head = head.crop(head.getbbox())
    side = max(head.size)
    square = Image.new("RGBA", (side, side))
    square.alpha_composite(head, ((side - head.width) // 2, 0))
    inner = BUTTON_SIZE - 10
    square = square.resize((inner, inner), Image.LANCZOS)
    button = tinted_rim(template, hue)
    disc = Image.new("L", (BUTTON_SIZE, BUTTON_SIZE), 0)
    ImageDraw.Draw(disc).ellipse((5, 5, BUTTON_SIZE - 6, BUTTON_SIZE - 6), fill=255)
    face = Image.new("RGBA", (BUTTON_SIZE, BUTTON_SIZE))
    face.alpha_composite(square, (5, 5))
    face.putalpha(Image.fromarray(np.minimum(np.asarray(disc), np.asarray(face.getchannel("A")))))
    button.alpha_composite(face)
    return button


def with_aura(character: Image.Image, colour: tuple[int, int, int], radius: int) -> Image.Image:
    """A soft glow of the colour behind the figure, and a light wash of it over the figure."""
    padded = Image.new("RGBA", (character.width + 16, character.height + 16))
    padded.alpha_composite(character, (8, 8))
    mask = padded.getchannel("A").filter(ImageFilter.MaxFilter(2 * radius + 1)).filter(ImageFilter.GaussianBlur(radius + 1))
    glow = Image.new("RGBA", padded.size, colour + (0,))
    glow.putalpha(mask.point(lambda value: int(value * 0.85)))
    wash = Image.new("RGBA", padded.size, colour + (0,))
    wash.putalpha(padded.getchannel("A").point(lambda value: int(value * 0.18)))
    result = Image.alpha_composite(Image.alpha_composite(glow, padded), wash)
    return result


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    stage_eight = bitmaps("UISwf_RouQuanChar8.swf")[0]
    template = bitmaps("UISwf_RouQuanUI.swf")[7]
    for stage, spec in STAGES.items():
        glowing = with_aura(stage_eight, spec["glow"], spec["radius"])
        glowing.save(OUT / f"char{stage}.png")
        button_of(stage_eight, spec["tint"], template).save(OUT / f"button{stage}.png")
        print(stage, glowing.size, "ok", flush=True)


if __name__ == "__main__":
    sys.exit(main())
