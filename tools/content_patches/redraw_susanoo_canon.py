"""Put the repainted 须佐能乎 (movie_expansion/tools/gen_susanoo_canon.py: painted from the owner's reference pictures, in the colours of the owner's colour picture) into the game.

It reuses redraw_susanoo_full_body.py (poses, clips, origins, portraits) and changes only how a painted picture becomes a game sprite:
the black background is keyed out and the figure stays fully opaque, instead of the old see-through ghost. The swfs are written with
movie_expansion/tools/swf_writer.py (the Flex compiler is gone). Stop the game server first, start it again afterwards.

    python redraw_susanoo_canon.py --preview out.png    a contact sheet of every sprite as the game will draw it
    python redraw_susanoo_canon.py --apply               write the swfs and GameData
"""
from __future__ import annotations

import argparse
import functools
import hashlib
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
GAME = HERE.parents[1]
sys.path[:0] = [str(HERE), str(HERE.parent), str(GAME / "movie_expansion" / "tools")]
import redraw_susanoo_full_body as redraw  # noqa: E402
import patch_skill_effects_gamedata as skill_effects  # noqa: E402
import swf_writer  # noqa: E402

PAINTED = GAME / "movie_expansion" / "susanoo"
MARKER = "susanoo-canon-v2"
FIGURE_HEIGHT = {"bones": 560, "body": 560, "complete": 680, "slant": 680}     # standing height in pixels: the first two were 320, the full body was already 680
BACKGROUND_BELOW = 0.22        # a pixel this dark and connected to the picture's border is background; dark lines inside the figure are not
GLOW_FROM, GLOW_RANGE = 0.07, 0.2
LUMA = np.array([0.299, 0.587, 0.114], dtype=np.float32)
PALETTE_STEPS = 512            # brightness quantiles of the colour picture
BLACK_BELOW = 0.06             # brightness of the painted black background
FLOOD_SCALE = 4                # the background is found on a quarter-size copy, which is plenty for a flat black border


def background_of(brightness: np.ndarray) -> np.ndarray:
    """True where the picture is background: dark and connected to its border (dark gaps enclosed by the figure stay solid)."""
    height, width = brightness.shape
    dark = Image.fromarray(((brightness < BACKGROUND_BELOW) * 255).astype(np.uint8)).resize((width // FLOOD_SCALE, height // FLOOD_SCALE), Image.Resampling.BOX)
    small = dark.point(lambda value: 255 if value > 127 else 0)
    last_x, last_y = small.width - 1, small.height - 1
    border = [(x, y) for x in range(small.width) for y in (0, last_y)] + [(x, y) for y in range(small.height) for x in (0, last_x)]
    for seed in border:
        if small.getpixel(seed) == 255:
            ImageDraw.floodfill(small, seed, 128)
    flooded = np.asarray(small.resize((width, height), Image.Resampling.NEAREST)) == 128
    return (flooded & (brightness < BACKGROUND_BELOW))


@functools.lru_cache(maxsize=None)
def palette_of(form: str) -> np.ndarray:
    """256 colours, one per brightness: the owner's colour picture's colours, matched to the brightness spread of this form's standing picture."""
    reference = np.asarray(Image.open(PAINTED / "refs" / "colour-reference.png").convert("RGB"), dtype=np.float32).reshape(-1, 3)
    reference = reference[np.argsort(reference @ LUMA)]
    steps = np.array([chunk.mean(axis=0) for chunk in np.array_split(reference, PALETTE_STEPS)])
    stand = np.asarray(Image.open(PAINTED / f"{form}-stand.png").convert("RGB"), dtype=np.float32) / 255
    figure = np.sort((stand @ LUMA)[(stand @ LUMA) > BLACK_BELOW])
    levels = np.arange(256) / 255
    rank = np.searchsorted(figure, levels) / len(figure)
    palette = steps[np.minimum(PALETTE_STEPS - 1, (rank * PALETTE_STEPS).astype(int))]
    return palette * np.clip(levels / BLACK_BELOW, 0, 1)[:, None]      # the black background stays black


def recoloured(rgb: np.ndarray, form: str) -> np.ndarray:
    """The painting in the colours of the owner's colour picture (0..1 floats in, 0..1 floats out)."""
    return palette_of(form)[(rgb @ LUMA * 255).round().astype(int)] / 255


def solid_figure(path: Path, form: str) -> Image.Image:
    """The painting on black as an opaque sprite: the background is clear, its soft glow fades out, everything inside the figure is solid."""
    picture = Image.open(path).convert("RGB")
    painted = np.asarray(picture, dtype=np.float32) / 255
    brightness = painted.max(axis=2)
    rgb = recoloured(painted, form)
    glow = np.clip((brightness - GLOW_FROM) / GLOW_RANGE, 0, 1)
    alpha = np.where(background_of(brightness), glow, 1.0).astype(np.float32)
    side, bottom = redraw.EDGE_FADE[form]
    alpha = alpha * redraw.edge_ramp(alpha.shape[1], side, both_ends=True)[None, :] * redraw.edge_ramp(alpha.shape[0], bottom, both_ends=False)[:, None]
    return Image.fromarray((np.dstack([rgb, alpha]) * 255).round().astype(np.uint8), "RGBA")


def use_canon_art() -> None:
    redraw.PAINTED = PAINTED
    redraw.FIGURE_HEIGHT.update(FIGURE_HEIGHT)
    redraw.ghost = solid_figure
    redraw.bundles.compile_swf = lambda bundle, pictures: swf_writer.build_swf(pictures)


PLAYER_HEIGHT = 110            # a player's body above its origin, drawn as a red bar in the preview to see what the figure hides


def preview(target: Path) -> None:
    sheet = Image.new("RGB", (4200, 700 * len(redraw.FORMS)), (60, 120, 60))
    draw = ImageDraw.Draw(sheet)
    for row, form in enumerate(redraw.FORMS):
        x, ground = 10, 650 + row * 700
        for picture, (origin_x, origin_y) in redraw.painted_poses(form).values():
            sheet.paste(picture, (x, ground - origin_y), picture)
            draw.rectangle((x + origin_x - 18, ground - PLAYER_HEIGHT, x + origin_x + 18, ground), outline=(255, 0, 0), width=3)
            x += picture.width + 10
    sheet.save(target)


def apply() -> None:
    game_data, manifest_path = redraw.LIVE / "dat/GameData.dat", redraw.LIVE / "nya211-gamedata-authority.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    earlier = [marker for marker in manifest["projectOverlays"] if marker != redraw.MARKER]
    data, result, swfs = redraw.patch(game_data.read_bytes(), {**manifest, "projectOverlays": earlier})
    for relative, body in swfs.items():
        (redraw.LIVE / relative).write_bytes(body)
    game_data.write_bytes(data)
    skill_effects.patch_game_data(game_data)
    skill_effects.patch_game_data(game_data)
    result["projectOverlays"] = earlier + [redraw.MARKER, MARKER]
    result["runtimeGameDataSha256"] = hashlib.sha256(game_data.read_bytes()).hexdigest()
    manifest_path.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied", result["runtimeGameDataSha256"], {name: len(body) for name, body in swfs.items()})


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--preview", type=Path)
    arguments = parser.parse_args()
    use_canon_art()
    if arguments.preview:
        preview(arguments.preview)
    elif arguments.apply:
        apply()
    else:
        parser.error("give --preview or --apply")


if __name__ == "__main__":
    main()
