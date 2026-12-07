"""Which font were the old rank-title banners lettered in? They are baked bitmaps, so the answer is found by measurement:
cut every character out of the 22 four-character banners and score each installed CJK font by how well its glyph overlays the old one.
"""
from __future__ import annotations

import argparse
import io
import struct
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import build_byakugan_rank_title as base  # noqa: E402

OLD_TEXTS = {4: "十大富豪", 7: "十大影忍", 10: "十大灵兽", 13: "十大疾风", 16: "十大侠忍", 19: "十大叛忍", 22: "忍术仙人", 25: "八门贯通",
             28: "传说忍者", 31: "十大暗部", 34: "火之意志", 37: "十大瞳术", 40: "十大暗忍", 43: "预言之子", 46: "竞技高手", 49: "十大柔拳",
             52: "六道轮回", 55: "十大虫师", 58: "一夫当关", 61: "竞速达人", 64: "十大萌妹", 70: "十大帅哥", 73: "结印宗师"}
LETTERING_AREA = (36, 2, 106, 25)         # x0, y0, x1, y1: where the lettering can be, between the clouds
FONT_DIR = Path("C:/Windows/Fonts")
UP = 4                                    # glyphs are compared at 4x
CANDIDATES = {
    "黑体 simhei": ("simhei.ttf", None), "微软雅黑 Bold": ("msyhbd.ttc", None), "微软雅黑 Regular": ("msyh.ttc", None),
    "微软正黑 Bold": ("msjhbd.ttc", None), "等线 Bold": ("Dengb.ttf", None), "宋体 simsun": ("simsun.ttc", None), "楷体 simkai": ("simkai.ttf", None),
    "仿宋 simfang": ("simfang.ttf", None), "隶书 SIMLI": ("SIMLI.TTF", None), "幼圆 SIMYOU": ("SIMYOU.TTF", None),
    "华文细黑": ("STXIHEI.TTF", None), "华文中宋": ("STZHONGS.TTF", None), "华文宋体": ("STSONG.TTF", None), "华文楷体": ("STKAITI.TTF", None),
    "华文行楷": ("STXINGKA.TTF", None), "华文琥珀": ("STHUPO.TTF", None), "华文隶书": ("STLITI.TTF", None), "华文新魏": ("STXINWEI.TTF", None),
    "方正舒体": ("FZSTK.TTF", None), "方正姚体": ("FZYTK.TTF", None), "联想黑体 Qihei": ("QiheiLenovo-60S.ttf", None), "yyb.ttf": ("../Users/tani/AppData/Local/Microsoft/Windows/Fonts/yyb.ttf", None),
    "Noto Sans SC Bold(otf)": ("Noto Sans SC Bold (TrueType).otf", None), "Noto Sans SC Medium(otf)": ("Noto Sans SC Medium (TrueType).otf", None),
    "Noto Sans SC VF 700": ("NotoSansSC-VF.ttf", 700), "Noto Sans SC VF 900": ("NotoSansSC-VF.ttf", 900),
    "Noto Serif SC VF 900": ("NotoSerifSC-VF.ttf", 900), "思源宋体 Heavy": ("Source Han Serif SC Heavy (TrueType).ttf", None),
    "Meiryo Bold(日)": ("meiryob.ttc", None), "MS Gothic(日)": ("msgothic.ttc", None), "Yu Gothic Bold(日)": ("YuGothB.ttc", None),
}


def old_banner_images() -> dict[int, Image.Image]:
    """The original banners (before any of this session's additions), RGBA with their own alpha plane."""
    import zlib
    backup = base.SWF.with_suffix(".swf.before-milestone-titles.bak")
    _, tags = base.read_swf(backup.read_bytes())
    images = {}
    for code, payload in tags:
        if code != base.JPEG3:
            continue
        bitmap_id, length = struct.unpack_from("<HI", payload)
        picture = Image.open(io.BytesIO(payload[6:6 + length]))
        image = picture.convert("RGBA")
        if picture.mode != "RGBA":                         # JPEG-style bitmaps keep their alpha in a zlib plane after the colour data
            alpha = zlib.decompress(payload[6 + length:])
            image.putalpha(Image.frombytes("L", picture.size, alpha[:picture.width * picture.height]))
        images[bitmap_id] = image
    return images


def lettering_coverage(image: Image.Image) -> np.ndarray:
    """0..1 where the yellow-orange fill of the lettering is (the dark outline and the lilac cloud are not)."""
    x0, y0, x1, y1 = LETTERING_AREA
    pixels = np.array(image.crop((x0, y0, x1, y1))).astype(float)
    red, blue, alpha = pixels[..., 0], pixels[..., 2], pixels[..., 3] / 255
    return np.clip((red - 120) / 100, 0, 1) * np.clip((190 - blue) / 80, 0, 1) * alpha


def character_cells(coverage: np.ndarray, text: str) -> list[tuple[str, np.ndarray]]:
    """Cut the lettering into its four equal character cells."""
    columns = np.where(coverage.max(axis=0) > 0.35)[0]
    rows = np.where(coverage.max(axis=1) > 0.35)[0]
    left, right, top, bottom = columns.min(), columns.max() + 1, rows.min(), rows.max() + 1
    cell = (right - left) / len(text)
    return [(character, coverage[top:bottom, int(left + index * cell):int(left + (index + 1) * cell)]) for index, character in enumerate(text)]


CLEAN_LETTERING_COLUMNS = range(44, 59)   # a yellow-orange cut this wide is the four characters; wider means cloud got in, none means the lettering is another colour


def glyph_cells() -> list[tuple[str, np.ndarray]]:
    images = old_banner_images()
    cells = []
    for bitmap, text in OLD_TEXTS.items():
        coverage = lettering_coverage(images[bitmap])
        if (coverage.max(axis=0) > 0.35).sum() in CLEAN_LETTERING_COLUMNS:
            cells += character_cells(coverage, text)
    return cells


def render(character: str, font_spec, size: tuple[int, int]) -> np.ndarray:
    """The character in this font filling `size` (w, h) at 4x, as 0..1 coverage."""
    file, weight = font_spec
    width, height = size[0] * UP, size[1] * UP
    font = ImageFont.truetype(str(FONT_DIR / file), int(height * 1.0))
    if weight:
        font.set_variation_by_axes([weight])
    canvas = Image.new("L", (width * 2, height * 2), 0)
    ImageDraw.Draw(canvas).text((width // 2, height // 2), character, font=font, fill=255)
    box = canvas.getbbox()
    if box is None:
        return np.zeros((height, width))
    return np.array(canvas.crop(box).resize((width, height), Image.Resampling.LANCZOS)).astype(float) / 255


def similarity(old: np.ndarray, candidate: np.ndarray) -> float:
    """Normalised cross-correlation after fitting both to their ink bounding boxes (same height and width)."""
    a, b = old - old.mean(), candidate - candidate.mean()
    return float((a * b).sum() / (np.sqrt((a * a).sum() * (b * b).sum()) + 1e-9))


def score_fonts(cells) -> list[tuple[float, str]]:
    results = []
    for name, spec in CANDIDATES.items():
        try:
            scores = []
            for character, coverage in cells:
                old = np.array(Image.fromarray((coverage * 255).astype(np.uint8)).resize((coverage.shape[1] * UP, coverage.shape[0] * UP), Image.Resampling.BICUBIC)).astype(float) / 255
                scores.append(similarity(old, render(character, spec, (coverage.shape[1], coverage.shape[0]))))
            results.append((float(np.mean(scores)), name))
        except OSError:
            results.append((float("nan"), name + " (missing)"))
    return sorted(results, key=lambda row: -np.nan_to_num(row[0], nan=-9))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sheet", type=Path, help="write old glyphs beside the best fonts' glyphs for a few characters")
    arguments = parser.parse_args()
    cells = glyph_cells()
    print(len(cells), "character cells")
    ranking = score_fonts(cells)
    for score, name in ranking:
        print(f"{score:6.3f}  {name}")
    if arguments.sheet:
        sample = [cell for cell in cells if cell[0] in "忍豪仙道一"][:10]
        rows = []
        for score, name in ranking[:5]:
            spec = CANDIDATES[name]
            strip = [Image.fromarray((render(ch, spec, (cov.shape[1], cov.shape[0])) * 255).astype(np.uint8)) for ch, cov in sample]
            rows.append((name, strip))
        old_strip = [Image.fromarray((cov * 255).astype(np.uint8)).resize((cov.shape[1] * UP, cov.shape[0] * UP), Image.Resampling.BICUBIC) for _, cov in sample]
        width = max(img.width for img in old_strip) + 8
        sheet = Image.new("L", (width * len(sample) + 220, (old_strip[0].height + 8) * (len(rows) + 1)), 30)
        draw = ImageDraw.Draw(sheet)
        label = ImageFont.truetype(str(FONT_DIR / "msyh.ttc"), 14)
        draw.text((4, 4), "旧称号", font=label, fill=255)
        for i, img in enumerate(old_strip):
            sheet.paste(img, (220 + i * width, 4))
        for r, (name, strip) in enumerate(rows, 1):
            draw.text((4, r * (old_strip[0].height + 8) + 4), name, font=label, fill=255)
            for i, img in enumerate(strip):
                sheet.paste(img, (220 + i * width, r * (old_strip[0].height + 8) + 4))
        sheet.save(arguments.sheet)


if __name__ == "__main__":
    main()
