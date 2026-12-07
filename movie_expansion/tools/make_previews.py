"""Preview pictures of the seven movie dungeons, from the same pictures the game files are built from:

  <movie>/previews/roster.png            every monster of the movie standing side by side at game size
  <movie>/previews/mobs/<name>_<action>.gif   each animation of each monster, as the game will play it (frame picks and delays of add_movie_expansion)
  <movie>/previews/maps/<n>_layout.png   the ground plan of each map (platforms, ladders, monster places) and <n>_background.png its four layers stacked
  <movie>/previews/mutations.png         one monster of the movie in the seven elite colours (an illustration: the game draws the real affix aura itself)

    python make_previews.py [movie_key ...]
"""
from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT.parent
sys.path.insert(0, str(GAME / "tools" / "content_patches"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import add_movie_expansion as A   # noqa: E402
import movies as M                # noqa: E402

MUTATIONS = (("狂暴", (230, 40, 40)), ("铁壁", (110, 110, 120)), ("生命", (60, 200, 70)), ("疾风", (60, 210, 230)), ("暗黑", (110, 40, 150)), ("黄金", (240, 200, 50)), ("究极", (240, 120, 220)))


def figure_frames(movie: M.MovieSpec, figure: M.FigureSpec) -> dict[str, list[tuple[Image.Image, int]]]:
    poses = A.poses_of(movie, figure)
    total: dict[str, int] = {}
    for name in poses:
        total[name.rsplit("_", 1)[0]] = total.get(name.rsplit("_", 1)[0], 0) + 1
    counts = A.BOSS_CLIP_FRAMES if figure.kind == "boss" else A.CLIP_FRAMES
    clips = {}
    for animation, count in counts.items():
        action = animation if animation in total else "attack1"
        picks = [round(i * (total[action] - 1) / max(1, count - 1)) for i in range(count)]
        delays = A.DELAYS[animation]
        delays = delays if len(delays) == count else tuple(delays[:count]) + (delays[-1],) * max(0, count - len(delays))
        clips[animation] = [(poses[f"{action}_{index}"][0], delay) for index, delay in zip(picks, delays)]
    return clips


def save_gif(frames: list[tuple[Image.Image, int]], path: Path) -> None:
    width, height = max(f.width for f, _ in frames) + 16, max(f.height for f, _ in frames) + 12
    images = []
    for frame, _ in frames:
        canvas = Image.new("RGBA", (width, height), (70, 70, 80, 255))
        canvas.alpha_composite(frame, ((width - frame.width) // 2, height - 6 - frame.height))
        images.append(canvas.convert("P", palette=Image.Palette.ADAPTIVE))
    images[0].save(path, save_all=True, append_images=images[1:], duration=[d for _, d in frames], loop=0, disposal=2)


def preview(movie: M.MovieSpec) -> None:
    out = ROOT / movie.key / "previews"
    (out / "mobs").mkdir(parents=True, exist_ok=True)
    (out / "maps").mkdir(exist_ok=True)
    stands, clips_by_figure = [], {}
    for figure in movie.figures:
        clips = figure_frames(movie, figure)
        clips_by_figure[figure.name] = clips
        stands.append((figure.name, clips["stand"][0][0]))
        for animation, frames in clips.items():
            save_gif(frames, out / "mobs" / f"{figure.name}_{animation}.gif")
    width = sum(image.width + 24 for _, image in stands) + 20
    height = max(image.height for _, image in stands) + 50
    roster = Image.new("RGBA", (width, height), (70, 70, 80, 255))
    x = 10
    for name, image in stands:
        roster.alpha_composite(image, (x, height - 30 - image.height))
        ImageDraw.Draw(roster).text((x, height - 24), name.replace("【BOSS】", "").replace("【精英】", "")[:10], fill=(255, 255, 255, 255))
        x += image.width + 24
    roster.convert("RGB").save(out / "roster.png")
    base = next(f for f in movie.figures if f.kind == "mob")
    stand = figure_frames(movie, base)["stand"][0][0]
    sheet = Image.new("RGBA", (len(MUTATIONS) * (stand.width + 30) + 30, stand.height + 50), (70, 70, 80, 255))
    for index, (name, colour) in enumerate(MUTATIONS):
        tinted = A.tinted(stand, colour, 0.45)
        left = 15 + index * (stand.width + 30)
        sheet.alpha_composite(tinted, (left, 10))
        ImageDraw.Draw(sheet).text((left, stand.height + 20), name, fill=(255, 255, 255, 255))
    sheet.convert("RGB").save(out / "mutations.png")
    folder = A.stage_art(movie)
    A.prep.ART = A.tiles.ART = folder
    A.tiles.TILE_SET = A.maps.TILE_SET = f"mv{movie.index}"
    for number, spec in enumerate(movie.maps, start=1):
        A.sections.draw(A.sections.assemble(spec.plan), out / "maps" / f"{number}_layout.png", f"{movie.name} {spec.name}")
        canvas = Image.new("RGBA", (3200, 700), (255, 0, 255, 255))
        layers = {layer: A.prep.ready(f"map{number}", layer) for layer in ("sky", "far", "mid", "near")}
        sky = layers["sky"].convert("RGBA")
        for x in range(0, 3200, sky.width):
            canvas.alpha_composite(sky.resize((sky.width, 700)), (x, 0))
        for layer, bottom in (("far", 560), ("mid", 640), ("near", 700)):
            for x in range(0, 3200, layers[layer].width):
                canvas.alpha_composite(layers[layer], (x, bottom - layers[layer].height))
        canvas.resize((1600, 350)).convert("RGB").save(out / "maps" / f"{number}_background.png")
    A.tiles.write_preview(out / "tiles.png")
    print(movie.key, "previews written", flush=True)


def main() -> None:
    keys = sys.argv[1:] or [m.key for m in M.MOVIES]
    for movie in M.MOVIES:
        if movie.key in keys:
            preview(movie)


if __name__ == "__main__":
    main()
