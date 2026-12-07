"""Puts the three painted 须佐 variants (generate_susanoo_special_art.py) into the game as avatar effect faces for the 写轮眼 settings.

  face 10000300  须佐二阶段特殊1   the red flame-lined torso      (special1)
  face 10000301  须佐二阶段特殊2   the purple torso               (special2)
  face 10000302  须佐一阶段赤红    the red skeleton               (skeleton)

Each face is a copy of the 二阶 face record (every animation, frame count and delay is kept) whose frames are the painted poses
(<form>-<pose>.png from generate_susanoo_special_poses.py); a pose that was not painted is the standing picture swayed and shifted. Running it again refreshes
the faces that already exist. The painted picture keeps its own colours: the black background is keyed to transparent and the glow fades out with it.
Placement: a face's `origin` is the pixel of the picture that lands on the caster's feet. The standing figure is FIGURE_HEIGHT pixels tall (about three
player heights, a player is 113) and the caster's feet sit ANCHOR_DEPTH of the way down it, so the figure rises around the player instead of
hanging far below the ground or covering the map.

    python add_susanoo_special_faces.py --preview out.png     the pictures as the game will draw them, with the caster's feet and a player-sized bar
    python add_susanoo_special_faces.py --apply                write Char_<face>.swf and GameData (a backup must already exist)
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
GAME = HERE.parents[1]
sys.path[:0] = [str(HERE), str(GAME / "movie_expansion" / "tools")]
import redraw_susanoo_full_body as redraw  # noqa: E402
import swf_writer  # noqa: E402
from patch_tsuchikage_model import fields, put, unpack  # noqa: E402

PAINTED = GAME / "output/imagegen/susanoo-special"
MARKER = "susanoo-special-faces-v1"
FACES = {"special1": 10_000_300, "special2": 10_000_301, "skeleton": 10_000_302}
SOURCE_FACE = 10_000_092
FIGURE_HEIGHT = {"special1": 560, "special2": 560, "skeleton": 360}      # the same as the ordinary 须佐 they replace: 二阶 body 560 (redraw_susanoo_canon), 一阶 bones 360 (redraw_susanoo_bones)
ANCHOR_DEPTH = {"special1": 0.82, "special2": 0.82, "skeleton": 0.72}
PLAYER_HEIGHT = 113
BACKGROUND_BELOW, GLOW_RANGE = 0.05, 0.3
MOVING_POSES = {
    "attack_wind": dict(base="stand", angle=2.0, stretch=1.04),
    "attack_cut": dict(base="stand", angle=-3.0, dx=10, stretch=1.02),
    "stab_thrust": dict(base="stand", dx=14, stretch=1.03),
}


def lit_figure(path: Path, form: str) -> Image.Image:
    """The painting on black as a see-through sprite: brightness becomes opacity, so the glow fades out into the map and the colours stay the painted ones."""
    painted = np.asarray(Image.open(path).convert("RGB"), dtype=np.float32) / 255
    alpha = np.clip((painted.max(axis=2) - BACKGROUND_BELOW) / GLOW_RANGE, 0, 1)
    colour = np.clip(painted / np.maximum(alpha, 0.35)[..., None], 0, 1)
    return Image.fromarray((np.dstack([colour, alpha]) * 255).round().astype(np.uint8), "RGBA")


def use_special_art() -> None:
    redraw.PAINTED = PAINTED
    redraw.FORMS.clear()
    redraw.FORMS.update(FACES)
    redraw.FIGURE_HEIGHT.update(FIGURE_HEIGHT)
    redraw.ANCHOR_DEPTH.update(ANCHOR_DEPTH)
    redraw.EDGE_FADE.update({form: (0.0, 0.0) for form in FACES})
    redraw.DERIVED.update(MOVING_POSES)
    redraw.ghost = lit_figure
    redraw.bundles.compile_swf = lambda bundle, pictures: swf_writer.build_swf(pictures)


def preview(target: Path) -> None:
    sheet = Image.new("RGB", (1500, 520), (70, 96, 78))
    draw = ImageDraw.Draw(sheet)
    draw.line((0, 450, 1500, 450), fill=(235, 235, 235), width=2)
    x = 20
    for form in FACES:
        picture, (origin_x, origin_y) = redraw.painted_poses(form)["stand"]
        sheet.paste(picture, (x, 450 - origin_y), picture)
        feet = x + origin_x
        draw.rectangle((feet - 28, 450 - PLAYER_HEIGHT, feet + 28, 450), outline=(255, 255, 0), width=2)
        draw.line((feet - 10, 450, feet + 10, 450), fill=(255, 0, 0), width=3)
        draw.text((x, 490), f"{form}: {picture.width}x{picture.height}  origin ({origin_x},{origin_y})  {picture.height / PLAYER_HEIGHT:.1f}x player", fill=(255, 255, 255))
        x += picture.width + 40
    sheet.save(target)


def patch(raw: bytes, manifest: dict):
    node = story_amf(raw)
    faces = fields(node)["M_Char"]
    swfs = {}
    for form, face in FACES.items():
        existing = fields(faces).get(str(face))
        record = unpack(existing) if existing is not None else redraw.story.clone(unpack(fields(faces)[str(SOURCE_FACE)]))
        swfs[f"swf/Char/Char_{face}.swf"] = redraw.paint_face(record, form, f"Char_{face}")
        put(faces, str(face), redraw.story.pack(record))
    data = redraw.story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    if MARKER not in result["projectOverlays"]:
        result["projectOverlays"].append(MARKER)
    return data, result, swfs


def story_amf(raw: bytes):
    return redraw.story.amf.Parser(raw).value()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--preview", type=Path)
    arguments = parser.parse_args()
    use_special_art()
    if arguments.preview:
        return preview(arguments.preview)
    live = redraw.LIVE
    manifest_path = live / "nya211-gamedata-authority.json"
    data, manifest, swfs = patch((live / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"], {name: len(body) for name, body in swfs.items()})
    if not arguments.apply:
        print("validated; use --apply to write")
        return
    for relative, body in swfs.items():
        (live / relative).write_bytes(body)
    (live / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
