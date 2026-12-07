"""昼虎 and 夜凯 fly across the screen as a whole animal, not a head: the effect frames are made from the full-body paintings (movie_expansion/tools/secret_art_fullbody.py: a leaping tiger, and a compact dragon-shaped bullet,
extended from the head paintings add_secret_arts.py used) the same way as before: the beast leaves the caster, grows while leaving, and fades over the last frames.

Only the effect changes (swf/Skill/Skill_000_skill_<id>_effect.swf and the `effect` frames of the skill records); the icons, numbers and everything else stay.

    python redraw_secret_art_full_bodies.py --preview out_dir    transparent frames, a contact sheet and a GIF of every skill, over a map-coloured ground
    python redraw_secret_art_full_bodies.py --apply              write the swf and GameData (a backup must already exist)
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

import add_secret_arts as arts
import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

MARKER = "secret-art-full-bodies-v1"
PAINTINGS = {9533: "hirudora_full", 9534: "yorugai_full"}
BEAST_WIDTH = {9533: 900, 9534: 800}       # pixels on the screen, the whole animal (the head paintings were 640 and 620 wide)


def frames_of(skill_id: int) -> list[tuple[Image.Image, tuple[int, int]]]:
    sprite = arts.keyed(Image.open(arts.PAINTINGS / f"{PAINTINGS[skill_id]}.png"))
    width = BEAST_WIDTH[skill_id]
    base = sprite.resize((width, round(sprite.height * width / sprite.width)), Image.Resampling.LANCZOS)
    result = []
    for index in range(arts.FRAME_COUNT):
        distance, size, opacity = arts.travel(index)
        picture = base.resize((round(base.width * size), round(base.height * size)), Image.Resampling.LANCZOS)
        picture.putalpha(picture.getchannel("A").point(lambda value: round(value * opacity)))
        result.append((picture, (round(picture.width / 2 - distance), round(picture.height / 2 + arts.CENTRE_ABOVE_FEET))))
    return result


def patch(raw: bytes, manifest: dict):
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root["Skill"])["000"])
    table = fields(skills)["skill"]
    swfs = {}
    for skill_id in PAINTINGS:
        key = f"{skill_id:07d}"
        bundle = f"Skill_000_skill_{key}_effect"
        pictures, frames = {}, {}
        for index, (picture, origin) in enumerate(frames_of(skill_id)):
            class_name = f"{bundle}_{index}"
            pictures[class_name] = picture
            frames[str(index)] = obj(value=obj(className=class_name, swfName=bundle), origin=obj(x=origin[0], y=origin[1]), delay=arts.FRAME_DELAY)
        put(fields(table)[key], "effect", obj(**frames))
        swfs[f"swf/Skill/{bundle}.swf"] = arts.swf_writer.build_swf(pictures)
    put(root["Skill"], "000", story.pack(skills))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    if MARKER not in result["projectOverlays"]:
        result["projectOverlays"].append(MARKER)
    return data, result, swfs


def preview(folder: Path) -> None:
    folder.mkdir(parents=True, exist_ok=True)
    for skill_id, painting in PAINTINGS.items():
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
            frame = frame.resize((frame.width // 2, frame.height // 2), Image.Resampling.LANCZOS).convert("RGB")
            sequence.append(frame)
            picture.save(folder / f"{painting}_{index:02d}.png")
        sequence[0].save(folder / f"{painting}.gif", save_all=True, append_images=sequence[1:], duration=arts.FRAME_DELAY * 2, loop=0)
        sheet = Image.new("RGB", (sequence[0].width * 2, sequence[0].height * 3), (0, 0, 0))
        for slot, index in enumerate((0, 2, 4, 6, 8, 11)):
            sheet.paste(sequence[index], ((slot % 2) * sequence[0].width, (slot // 2) * sequence[0].height))
        sheet.save(folder / f"{painting}_sheet.png")
        print(painting, sequence[0].size, "frames", len(sequence))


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
