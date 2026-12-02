"""Cut a generated sprite sheet into frames: key out the flat green, split the grid, drop the hanging strings and shadow, and put every frame on a common foot line.

    python slice_sheet.py <sheet.png> <out_dir> [columns rows target_height]

Writes <out_dir>/<action>_<n>.png (RGBA, feet on the bottom edge, centred on the foot point) and one GIF per action. The rows are, in order: stand, move, attack1, hit1, die1.
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ACTIONS = ("stand", "move", "attack1", "hit1", "die1")
BOSS_ACTIONS = ("stand", "move", "attack1", "attack2", "hit1", "die1")
FOOT_ROWS = 0.08


def key_green(cell: Image.Image) -> Image.Image:
    """Flat bright green to transparent, with soft edges and the green spill taken out of the figure's rim."""
    rgb = np.asarray(cell.convert("RGB")).astype(np.int16)
    red, green, blue = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    greenness = green - np.maximum(red, blue)                      # large on the background, near zero or negative on the figure
    alpha = np.clip((90 - greenness) * 255 / 60, 0, 255)            # fully background above 90, fully figure below 30
    spill = np.clip(greenness, 0, None)
    rgb[..., 1] = np.clip(green - spill * (alpha > 0) * 0.8, 0, 255)
    out = np.dstack([rgb.astype(np.uint8), alpha.astype(np.uint8)])
    return Image.fromarray(out, "RGBA")


def largest_blob(image: Image.Image) -> Image.Image:
    """Keep the main figure and the pieces near it (a death pile has several), drop thin hanging strings and the faint shadow."""
    alpha = np.asarray(image.getchannel("A"))
    solid = Image.fromarray(((alpha > 200) * 255).astype(np.uint8)).filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(5))
    mask = np.asarray(solid.filter(ImageFilter.MaxFilter(9))) > 0  # a little wider than what survived the opening, so antialiased edges stay
    result = np.asarray(image).copy()
    result[..., 3] = np.where(mask, result[..., 3], 0)
    return Image.fromarray(result, "RGBA")


def slice_sheet(sheet: Path, columns: int = 7, rows: int = 5, height: int = 118, actions: tuple[str, ...] = ACTIONS) -> dict[str, list[Image.Image]]:
    image = Image.open(sheet).convert("RGB")
    cell_w, cell_h = image.width / columns, image.height / rows
    figures: list[list[Image.Image]] = []
    for row in range(rows):
        line = []
        for column in range(columns):
            box = (round(column * cell_w), round(row * cell_h), round((column + 1) * cell_w), round((row + 1) * cell_h))
            line.append(largest_blob(key_green(image.crop(box))))
        figures.append(line)
    stand_height = float(np.median([f.getbbox()[3] - f.getbbox()[1] for f in figures[0] if f.getbbox()]))
    scale = height / stand_height
    frames: dict[str, list[Image.Image]] = {}
    for name, line in zip(actions, figures):
        scaled = []
        for figure in line:
            box = figure.getbbox()
            if box is None:
                continue
            cut = figure.crop(box)
            cut = cut.resize((max(1, round(cut.width * scale)), max(1, round(cut.height * scale))), Image.Resampling.LANCZOS)
            scaled.append(cut)
        frames[name] = scaled
    return frames


def on_common_canvas(frames: dict[str, list[Image.Image]]) -> dict[str, list[Image.Image]]:
    """Every frame on one canvas size, the feet on the bottom edge and the figure's middle (of its body, not its sword) at the centre."""
    width = max(f.width for line in frames.values() for f in line) + 8
    height = max(f.height for line in frames.values() for f in line) + 4
    result = {}
    for name, line in frames.items():
        canvas_frames = []
        for figure in line:
            canvas = Image.new("RGBA", (width, height))
            canvas.alpha_composite(figure, ((width - figure.width) // 2, height - figure.height))
            canvas_frames.append(canvas)
        result[name] = canvas_frames
    return result


def main() -> None:
    sheet, out = Path(sys.argv[1]), Path(sys.argv[2])
    columns, rows, height = (int(v) for v in sys.argv[3:6]) if len(sys.argv) >= 6 else (7, 5, 118)
    frames = on_common_canvas(slice_sheet(sheet, columns, rows, height))
    out.mkdir(parents=True, exist_ok=True)
    for name, line in frames.items():
        for index, frame in enumerate(line):
            frame.save(out / f"{name}_{index}.png")
        backdrop = [Image.new("RGBA", frame.size, (60, 60, 70, 255)) for frame in line]
        gif = [Image.alpha_composite(b, f).convert("P", palette=Image.Palette.ADAPTIVE) for b, f in zip(backdrop, line)]
        gif[0].save(out / f"{name}.gif", save_all=True, append_images=gif[1:], duration=110, loop=0, disposal=2)
    print({name: len(line) for name, line in frames.items()}, next(iter(frames.values()))[0].size)


if __name__ == "__main__":
    main()


def foot_x(figure: Image.Image) -> int:
    """Where the figure stands: the middle of its lowest pixels (a leaning body is not centred on its bounding box)."""
    solid = np.asarray(figure.getchannel("A")) > 128
    rows = max(1, round(figure.height * FOOT_ROWS))
    columns = np.nonzero(solid[-rows:].any(axis=0))[0]
    return int(columns.mean()) if len(columns) else figure.width // 2


def poses_of_sheet(sheet: Path, columns: int, rows: int, height: int, actions: tuple[str, ...]) -> dict[str, tuple[Image.Image, tuple[int, int]]]:
    """pose name '<action>_<n>' -> (the figure cut tight, its foot point (x, y)); the feet are on the bottom edge of every picture."""
    return {f"{name}_{index}": (figure, (foot_x(figure), figure.height))
            for name, line in slice_sheet(sheet, columns, rows, height, actions).items() for index, figure in enumerate(line)}
