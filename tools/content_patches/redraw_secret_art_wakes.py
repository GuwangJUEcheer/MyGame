"""Packages the frame-by-frame wakes of 昼虎 and 夜凯 (movie_expansion/tools/secret_art_wake_frames.py) as their skill effects.

Every frame is the model's painting of the wake with the unchanged head sprite pasted over it, so the head is the head the game already had: the same painting, colours and orientation, at
the same on-screen width (HEAD_ON_SCREEN) and, in every frame, the same place relative to the caster as before (the head's centre is the point the old pictures were centred on). The
canvas is cut once for the whole sequence, so size and anchor stay stable; the beast then leaves the caster, grows and fades with add_secret_arts.travel, as before.

    python redraw_secret_art_wakes.py --preview out_dir    the transparent frames, a contact sheet of all 12 and a GIF of every skill over a map-coloured ground
    python redraw_secret_art_wakes.py --apply              write the effect swfs and GameData (a backup must already exist)
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw

import add_secret_arts as arts
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

sys.path.insert(0, str(arts.GAME / "movie_expansion" / "tools"))
import secret_art_wake_frames as wake  # noqa: E402

PASTE_HEAD = {"hirudora": False, "yorugai": False}   # both beasts keep the head the model painted with the wave: the tiger's wave rolls around its head, and the dragon follows the reference gif entirely
JPEG_QUALITY = 85                                 # the frames are stored as JPEG + opacity: lossless would make each effect 20 MB
MARKER = "secret-art-wakes-v1"
SKILLS = {9533: "hirudora", 9534: "yorugai"}
HEAD_ON_SCREEN = {9533: 640, 9534: 620}           # the widths of the heads in the game before
HEAD_BACKDROP_FLOOR = {"hirudora": (0.30, 0.25), "yorugai": (0.04, 0.10)}   # brightness (floor, range) below which the head painting's own dark backdrop is not pasted over the wake
WAKE_KEY = (0.10, 0.30)                          # a higher floor than the head sprite's, so the model's faint background grain is not kept
EDGE_FADE = 0.06
HEAD_FEATHER = 0.18                               # the back part of the head (this share of its width) fades into the painted wake instead of ending in an edge


def turn_files(name: str) -> list[Path]:
    """The frames painted before the charge (the beast faces the viewer and turns to the direction it flies), if there are any."""
    return sorted((wake.OUT / name).glob("turn_*.png"))


def canvas_edge_fade(size: tuple[int, int]) -> Image.Image:
    """1 inside, falling to 0 over the outer EDGE_FADE of each side, so the painting never ends in a hard line at the canvas border."""
    ramp = lambda length: np.clip(np.minimum(np.arange(length), np.arange(length)[::-1]) / (length * EDGE_FADE), 0, 1)
    return Image.fromarray((np.outer(ramp(size[1]), ramp(size[0])) * 255).astype(np.uint8), "L")


def pasted_head(name: str) -> Image.Image:
    """The unchanged head sprite without the dark rectangle of its painting, its back edge feathered into the wake."""
    head = wake.head_sprite(name)
    floor, span = HEAD_BACKDROP_FLOOR[name]
    pixels = np.asarray(head, dtype=np.float32) / 255
    bright = np.clip((pixels[..., :3].max(axis=2) - floor) / span, 0, 1)
    ramp = np.clip(np.arange(head.width) / (head.width * HEAD_FEATHER), 0, 1)[None, :]
    alpha = pixels[..., 3] * bright * ramp
    pixels[..., 3] = alpha
    return Image.fromarray((pixels * 255).round().astype(np.uint8), "RGBA")


def composed(name: str) -> tuple[list[Image.Image], tuple[int, int, int, int], tuple[float, float]]:
    """The 12 frames (the model's wake, then the head), the box they are all cut to, and the head's centre inside that box."""
    head = pasted_head(name)
    position = wake.head_position(head)
    frames = []
    for path in turn_files(name) + [wake.OUT / name / f"raw_{index:02d}.png" for index in range(wake.FRAME_COUNT)]:
        frame = wake.keyed(Image.open(path), *WAKE_KEY)
        frame.putalpha(ImageChops.multiply(frame.getchannel("A"), canvas_edge_fade(frame.size)))
        if PASTE_HEAD[name]:
            frame.alpha_composite(head, position)
        frames.append(frame)
    boxes = [frame.getbbox() for frame in frames]
    box = (min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes))
    centre = (position[0] + head.width / 2 - box[0], position[1] + head.height / 2 - box[1])
    return [frame.crop(box) for frame in frames], box, centre


def frames_of(skill_id: int) -> list[tuple[Image.Image, tuple[int, int]]]:
    """(picture, origin) of every frame."""
    sources, _box, centre = composed(SKILLS[skill_id])
    turning = len(turn_files(SKILLS[skill_id]))
    factor = HEAD_ON_SCREEN[skill_id] / wake.HEAD_WIDTH
    result = []
    for index, source in enumerate(sources):
        distance, size, opacity = (arts.FIRST_DISTANCE, 0.6, 1.0) if index < turning else arts.travel(index - turning)     # turning on the spot, then the usual flight
        scale = factor * size
        picture = source.resize((round(source.width * scale), round(source.height * scale)), Image.Resampling.LANCZOS)
        picture.putalpha(picture.getchannel("A").point(lambda value: round(value * opacity)))
        result.append((picture, (round(centre[0] * scale - distance), round(centre[1] * scale + arts.CENTRE_ABOVE_FEET))))
    return result


def patch(raw: bytes, manifest: dict):
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root["Skill"])["000"])
    table = fields(skills)["skill"]
    swfs = {}
    for skill_id in SKILLS:
        key = f"{skill_id:07d}"
        bundle = f"Skill_000_skill_{key}_effect"
        pictures, frames = {}, {}
        for index, (picture, origin) in enumerate(frames_of(skill_id)):
            class_name = f"{bundle}_{index}"
            pictures[class_name] = picture
            frames[str(index)] = obj(value=obj(className=class_name, swfName=bundle), origin=obj(x=origin[0], y=origin[1]), delay=arts.FRAME_DELAY)
        put(fields(table)[key], "effect", obj(**frames))
        swfs[f"swf/Skill/{bundle}.swf"] = arts.swf_writer.build_swf(pictures, jpeg_quality=JPEG_QUALITY)
    put(root["Skill"], "000", story.pack(skills))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    if MARKER not in result["projectOverlays"]:
        result["projectOverlays"].append(MARKER)
    return data, result, swfs


def preview(folder: Path) -> None:
    folder.mkdir(parents=True, exist_ok=True)
    for skill_id, name in SKILLS.items():
        frames = frames_of(skill_id)
        left = max(origin[0] for _, origin in frames) + 60
        right = max(picture.width - origin[0] for picture, origin in frames) + 60
        up = max(origin[1] for _, origin in frames) + 20
        down = max(picture.height - origin[1] for picture, origin in frames) + 60
        sequence = []
        for index, (picture, origin) in enumerate(frames):
            frame = Image.new("RGBA", (left + right, up + down), (52, 74, 60, 255))
            frame.alpha_composite(picture, (left - origin[0], up - origin[1]))
            draw = ImageDraw.Draw(frame)
            draw.rectangle((left - 28, up - 113, left + 28, up), outline=(255, 255, 0, 255))
            draw.line((left - 12, up, left + 12, up), fill=(255, 60, 60, 255), width=3)
            sequence.append(frame.resize((frame.width // 2, frame.height // 2), Image.Resampling.LANCZOS).convert("RGB"))
            picture.save(folder / f"{name}_wake_{index:02d}.png")
        sequence[0].save(folder / f"{name}_wake.gif", save_all=True, append_images=sequence[1:], duration=arts.FRAME_DELAY * 2, loop=0)
        width, height = sequence[0].size
        sheet = Image.new("RGB", (width * 2, height * 6), (0, 0, 0))
        for index, frame in enumerate(sequence):
            sheet.paste(frame, ((index % 2) * width, (index // 2) * height))
        sheet.save(folder / f"{name}_wake_sheet.png")
        print(name, sequence[0].size, "frames", len(sequence))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--preview", type=Path)
    arguments = parser.parse_args()
    if arguments.preview:
        return preview(arguments.preview)
    manifest_path = arts.LIVE / "nya211-gamedata-authority.json"
    data, manifest, swfs = patch((arts.LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"], {name: len(body) for name, body in swfs.items()})
    if not arguments.apply:
        print("validated; use --apply to write")
        return
    for relative, body in swfs.items():
        (arts.LIVE / relative).write_bytes(body)
    (arts.LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    sys.exit(main())
