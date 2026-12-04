"""Six rank-title banners: Seedream 5.5 paints the clouds, colour and glow; the lettering is laid on afterwards by the project's own process
(build_milestone_rank_titles.lettering), so the Chinese titles are always exact.

python generate_title_icons.py --generate NAME...   paint (cached) the named banners, 'all' for all six
python generate_title_icons.py --preview PNG        compose the six banners beside old ones and write one contact sheet
Every call is also written, with its prompt, to output/title-icons/calls.json.
"""
from __future__ import annotations

import argparse
import json
import sys
from dataclasses import dataclass
from pathlib import Path

import numpy as np
from PIL import Image
from PIL import ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(ROOT / "movie_expansion"))
import build_byakugan_rank_title as base  # noqa: E402
import build_milestone_rank_titles as lettering_style  # noqa: E402
from tools import seedream  # noqa: E402

OUT = ROOT / "output/title-icons"
CALL_LOG = OUT / "calls.json"
PAINT_SIZE = (2816, 512)           # 5.5 : 1, the banners are 141 x 26 (5.4 : 1)
REFERENCE_SCALE = 8
BANNER_SIZE = (141, 26)
OLD_STYLE_FILL = ((255, 244, 120), (255, 196, 48), (244, 112, 24))   # the old banners' lettering: yellow top, saturated orange bottom
lettering_style.FATTEN = 7            # the old lettering is a little heavier than the milestone version
lettering_style.HAZE_STRENGTH = 0.35  # the painted centre band already carries the haze
CLOUD_BODY_BRIGHTNESS = 0.45        # brighter than this is cloud, not glow
LETTERING_BRIGHTNESS = 0.6
OUTLINE_GROW = 15                  # MaxFilter size at 2816 px: about the outline of the old lettering
GLOW_GAIN = 1.6                    # brightness to opacity of the glow and haze

PROMPT = (
    "An ultra-wide horizontal game-UI title banner on a pure black background, in exactly the style of the reference image: "
    "a pair of ornate swirling stylised Japanese auspicious clouds, one at the far left end and its mirror image at the far right end, "
    "each cloud pale off-white with soft grey swirl lines and a thick luminous {colour} glow halo around it, "
    "and a few tiny glittering sparkle dots near the lower tip of each cloud. "
    "The wide centre between the two clouds is a dark empty band with only a faint soft {colour} haze: no text, no letters, no symbols, no faces. "
    "Same painted look, same cloud size and same proportions as the reference, {colour} colour theme. Pure black outside the glow."
)


@dataclass(frozen=True)
class Title:
    key: str
    text: str
    symbol: str
    donor_bitmap: int
    colour: str


TITLES = (
    Title("liudao", "六道后裔", "Effect_PaiHangBang_25", 22, "silver-lavender"),
    Title("madara", "宇智波斑", "Effect_PaiHangBang_26", 37, "deep crimson red"),
    Title("gold", "千两豪掷", "Effect_PaiHangBang_27", 28, "rich gold"),
    Title("youth", "青春之忍", "Effect_PaiHangBang_28", 13, "fresh emerald green"),
    Title("peak", "登峰仙忍", "Effect_PaiHangBang_29", 10, "icy sky blue"),
    Title("dream", "黄粱一梦", "Effect_PaiHangBang_30", 22, "dusky violet-pink"),
)


def reference_for(title: Title) -> Path:
    """The old cloud of this colour with its lettering and haze removed, enlarged, on black."""
    OUT.mkdir(parents=True, exist_ok=True)
    path = OUT / f"reference-{title.key}.png"
    cloud = base.clear_lettering(base.cloud_banner(title.donor_bitmap))
    flat = Image.new("RGBA", cloud.size, (0, 0, 0, 255))
    flat.alpha_composite(cloud)
    flat.convert("RGB").resize((cloud.width * REFERENCE_SCALE, cloud.height * REFERENCE_SCALE), Image.Resampling.LANCZOS).save(path)
    return path


OLD_STYLE_BITMAP = 7            # the original 十大影忍 banner: the style reference of every remake
STYLE_PROMPT = (
    "Use the old title badge image as the exact style reference and the current new badge image as the image to redesign. "
    "Redesign only the badge artwork so it belongs to the same original visual series as the old badge. "
    "Match the old badge closely: use the same bold Chinese title lettering, stroke thickness, character proportions, warm golden yellow-to-orange vertical gradient, "
    "dark outline, subtle beveled depth, soft drop shadow, and colored outer glow. Keep the title centered on the same baseline and at a similar visual height and weight. "
    "The two white cloud ornaments should match the old badge's shape, size, spacing, and luminous treatment. "
    "Add a soft colored halo that extends from the clouds toward and around the title, with a few small glowing particles between the clouds and the text. "
    "Avoid a dark empty gap between the clouds and title. "
    "Preserve the title text exactly as provided. Do not invent, omit, distort, or replace any Chinese characters. "
    "Keep the same wide horizontal composition, canvas dimensions, dark background, transparent areas if present, and overall placement as the current badge. "
    "Do not add new symbols, characters, scenery, borders, or decorative elements."
)
THEME_PROMPTS = {
    "liudao": "Use a restrained pale violet and silver-white cloud glow, matching the old series' soft luminous purple treatment.",
    "madara": "Use a deep crimson-red cloud aura with warm red sparkles, while keeping the title lettering in the same golden yellow-to-orange gradient as the old badges.",
    "gold": "Use a rich golden yellow and amber cloud aura with warm golden sparkles, while keeping the title lettering in the same golden yellow-to-orange gradient as the old badges.",
    "youth": "Use a vivid emerald-green cloud aura with green sparkles, while keeping the title lettering in the same golden yellow-to-orange gradient as the old badges.",
    "peak": "Use a clear blue and cyan cloud aura with blue-white sparkles, while keeping the title lettering in the same golden yellow-to-orange gradient as the old badges. Do not use white or cyan for the title text.",
    "dream": "Use a soft violet-purple cloud aura with purple sparkles, while keeping the title lettering in the same golden yellow-to-orange gradient as the old badges.",
}


def redo_prompt(title: Title) -> str:
    return f'{STYLE_PROMPT} The exact title text is: "{title.text}". Preserve these four Chinese characters exactly. {THEME_PROMPTS[title.key]}'


def on_black_enlarged(banner: Image.Image, path: Path) -> Path:
    flat = Image.new("RGBA", banner.size, (0, 0, 0, 255))
    flat.alpha_composite(banner)
    flat.convert("RGB").resize(PAINT_SIZE, Image.Resampling.LANCZOS).save(path)
    return path


def redo(title: Title, attempt: int = 1) -> Path:
    """One Seedream call per title. Reference order is part of the request: image 1 = the old badge (style), image 2 = the current new badge (to redesign)."""
    prompt = redo_prompt(title)
    old_image = on_black_enlarged(base.cloud_banner(OLD_STYLE_BITMAP), OUT / "old-style-shinobi.png")
    new_image = on_black_enlarged(compose(title), OUT / f"current-{title.key}.png")
    references = [old_image, new_image]
    spent_before = seedream.load_ledger()["total_usd"]
    path = seedream.generate(f"redo-{title.key}-{attempt}", prompt, PAINT_SIZE, references)
    spent = round(seedream.load_ledger()["total_usd"] - spent_before, 4)
    log = json.loads(CALL_LOG.read_text(encoding="utf-8"))
    log.append({"title": title.text, "step": "redo", "attempt": attempt, "model": seedream.MODEL, "size": "x".join(map(str, PAINT_SIZE)),
                "reference_1_old_badge": str(old_image), "reference_2_current_badge": str(new_image), "prompt": prompt,
                "charged_usd": spent, "output": str(path)})
    CALL_LOG.write_text(json.dumps(log, ensure_ascii=False, indent=2) + chr(10), encoding="utf-8")
    return path


def paint(title: Title) -> Path:
    prompt = PROMPT.format(colour=title.colour)
    reference = reference_for(title)
    spent_before = seedream.load_ledger()["total_usd"]
    path = seedream.generate(f"title-{title.key}", prompt, PAINT_SIZE, [reference])
    spent = round(seedream.load_ledger()["total_usd"] - spent_before, 4)
    log = json.loads(CALL_LOG.read_text(encoding="utf-8")) if CALL_LOG.exists() else []
    log.append({"title": title.text, "model": seedream.MODEL, "size": "x".join(map(str, PAINT_SIZE)), "reference": reference.name, "prompt": prompt,
                "charged_usd": spent, "image": str(path.relative_to(ROOT))})
    CALL_LOG.write_text(json.dumps(log, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return path


def painted_path(title: Title, step: str = "clouds") -> Path:
    """The cached picture of the last logged call of this step ('clouds' or 'redo') for this title."""
    log = json.loads(CALL_LOG.read_text(encoding="utf-8"))
    row = next(row for row in reversed(log) if row["title"] == title.text and row.get("step", "clouds") == step)
    return ROOT / row["image"] if "image" in row else Path(row["output"])


def cloud_bodies(brightness: np.ndarray) -> np.ndarray:
    """Soft mask of the cloud bodies: the bright areas with their holes (the dark swirl lines) filled in."""
    bright = Image.fromarray(((brightness > CLOUD_BODY_BRIGHTNESS) * 255).astype(np.uint8))
    bright = bright.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(5))      # drop speckle
    outside = bright.copy()
    for corner in ((0, 0), (bright.width - 1, 0), (0, bright.height - 1), (bright.width - 1, bright.height - 1)):
        if outside.getpixel(corner) == 0:
            ImageDraw.floodfill(outside, corner, 128)
    filled = np.array(outside) != 128                       # everything the outside could not reach
    return np.array(Image.fromarray((filled * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.5))).astype(float) / 255


def lettering_outline_mask(brightness: np.ndarray) -> np.ndarray:
    """Opacity for the lettering and its dark outline: the bright strokes in the middle of the banner, grown by the outline's width."""
    width = brightness.shape[1]
    zone = np.zeros_like(brightness, dtype=bool)
    zone[:, int(width * 0.28):int(width * 0.72)] = True
    strokes = Image.fromarray((((brightness > LETTERING_BRIGHTNESS) & zone) * 255).astype(np.uint8))
    grown = strokes.filter(ImageFilter.MaxFilter(OUTLINE_GROW))
    return np.array(grown.filter(ImageFilter.GaussianBlur(2))).astype(float) / 255


def key_out_black(picture: Image.Image, keep_lettering_outline: bool = False) -> Image.Image:
    """Black becomes transparent by brightness (glow and haze stay soft); the cloud body, whose dark swirl lines would otherwise turn see-through, is kept opaque."""
    rgb = np.array(picture.convert("RGB")).astype(float) / 255
    brightness = rgb.max(axis=2)
    alpha = np.maximum(np.clip(brightness * GLOW_GAIN, 0, 1), cloud_bodies(brightness))
    if keep_lettering_outline:
        alpha = np.maximum(alpha, lettering_outline_mask(brightness))
    colour = np.where(alpha[..., None] > 0, rgb / np.maximum(alpha[..., None], 1e-3), 0).clip(0, 1)
    premultiplied = np.dstack([colour * alpha[..., None], alpha])
    small = np.array(Image.fromarray((premultiplied * 255).astype(np.uint8), "RGBA").resize(BANNER_SIZE, Image.Resampling.BOX)).astype(float) / 255
    out_alpha = small[..., 3:4]
    out_rgb = np.where(out_alpha > 0, small[..., :3] / np.maximum(out_alpha, 1e-3), 0).clip(0, 1)
    return Image.fromarray((np.dstack([out_rgb, out_alpha]) * 255).astype(np.uint8), "RGBA")


def compose(title: Title) -> Image.Image:
    """The painted clouds, a faint haze band and the lettering in the old banners' gold-orange."""
    banner = key_out_black(Image.open(painted_path(title)))
    hue = lettering_style.cloud_hue(banner)
    x0, y0, x1, y1 = base.TEXT_BOX
    margin = lettering_style.HAZE_FEATHER // 2
    banner.alpha_composite(lettering_style.haze_band((x1 - x0 + 2 * margin, banner.height), hue), (x0 - margin, 0))
    style = lettering_style.Banner(title.text, title.symbol, title.donor_bitmap, OLD_STYLE_FILL)
    glow, text = lettering_style.lettering(style, (x1 - x0, y1 - y0), hue)
    banner.alpha_composite(glow, (x0, y0))
    banner.alpha_composite(text, (x0, y0))
    return banner


def contact_sheet(path: Path) -> None:
    """The six new banners under three old ones, enlarged on a dark background."""
    import io
    import struct
    _, tags = base.read_swf((OUT / "original.swf").read_bytes() if (OUT / "original.swf").exists() else base.SWF.read_bytes())
    old = {}
    for code, payload in tags:
        if code == base.JPEG3:
            old[struct.unpack_from("<H", payload)[0]] = Image.open(io.BytesIO(payload[6:6 + struct.unpack_from("<I", payload, 2)[0]])).convert("RGBA")
    rows = [old[7], old[4], old[28]] + [compose(title) for title in TITLES]
    zoom = 5
    sheet = Image.new("RGBA", (141 * zoom + 20, (26 * zoom + 8) * len(rows) + 8), (24, 24, 32, 255))
    for index, image in enumerate(rows):
        gap = 24 if index == 3 else 0
        sheet = sheet if gap == 0 else sheet
        sheet.alpha_composite(image.resize((141 * zoom, 26 * zoom), Image.Resampling.LANCZOS), (10, 8 + index * (26 * zoom + 8)))
    sheet.save(path)


def redo_sheet(path: Path) -> None:
    """Per title, left to right: the original banner of that colour, the draft, the remake by Seedream."""
    zoom, gap = 4, 8
    sheet = Image.new("RGBA", (3 * 141 * zoom + 4 * gap, (26 * zoom + gap) * len(TITLES) + gap), (24, 24, 32, 255))
    for row, title in enumerate(TITLES):
        images = [base.cloud_banner(title.donor_bitmap), compose(title), key_out_black(Image.open(painted_path(title, "redo")), keep_lettering_outline=True)]
        for column, image in enumerate(images):
            sheet.alpha_composite(image.resize((141 * zoom, 26 * zoom), Image.Resampling.LANCZOS), (gap + column * (141 * zoom + gap), gap + row * (26 * zoom + gap)))
    sheet.save(path)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--generate", nargs="+")
    parser.add_argument("--preview", type=Path)
    parser.add_argument("--redo", nargs="+", help="remake these banners from the old banner + the draft ('all' for all six)")
    parser.add_argument("--redo-preview", type=Path)
    arguments = parser.parse_args()
    if arguments.preview:
        contact_sheet(arguments.preview)
    for title in TITLES:
        if arguments.redo and ("all" in arguments.redo or title.key in arguments.redo):
            print(title.text, redo(title))
    if arguments.redo_preview:
        redo_sheet(arguments.redo_preview)
    for title in TITLES:
        if arguments.generate and ("all" in arguments.generate or title.key in arguments.generate):
            print(title.text, paint(title))


if __name__ == "__main__":
    main()
