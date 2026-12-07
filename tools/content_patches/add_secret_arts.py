"""Two new 奥义禁术 for the player: 昼虎 (9533) and 夜凯 (9534). Learned in the 忍术 window's 特别忍术 page without a book, by opening a gate of the 八门 (the server
checks it: 昼虎 needs the 惊门 of the 印八门, 夜凯 the 死门 of the 仙八门).

  effect   one painting each (movie_expansion/secret_art, tools/secret_art_effects.py): the beast sweeps from the caster to the screen edge in FRAME_COUNT frames, growing as
           it leaves and fading in the last ones. A frame's `origin` is the pixel of its picture that lands on the caster's feet, so moving the origin moves the beast.
  icon     34x34 in the frame of 朝孔雀's icon, the beast's head on a dark ground

The record is a copy of 神罗天征's (a screen-wide attack that hits every monster it names); its attack effect carries the damage (the client works the damage out from it:
the percent of the server's FORBIDDEN_SKILL_BALANCE minus 100); the rest of the numbers, cost, cooldown (5 minutes), the slows of 夜凯 and its HP drain are the
server's (fake_flash_server: FORBIDDEN_SKILL_BALANCE, NIGHT_GAI_*). Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from dataclasses import dataclass
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageFilter

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put, unpack

GAME = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(GAME / "movie_expansion" / "tools"))
import swf_writer  # noqa: E402
from extract_mob_refs import frames_of  # noqa: E402

sys.path.insert(0, str(GAME / "tools"))
import fake_flash_server as server  # noqa: E402

LIVE = story.LIVE
MARKER = "secret-arts-v1"
PAINTINGS = GAME / "movie_expansion" / "secret_art"
TEMPLATE_SKILL = "0004010"
FRAME_COUNT, FRAME_DELAY = 12, 70
FIRST_DISTANCE, SCREEN_EDGE = 60, 1_150          # pixels in front of the caster where the beast starts and where it is gone
CENTRE_ABOVE_FEET = 60                           # the beast flies at the height of the caster's chest
GROW_FRAMES, FADE_FRAMES = 4, 3
HEAD_FROM = 0.4                                  # the icon shows the beast's head: the right part of its picture
KEY_FLOOR, KEY_RANGE = 0.04, 0.35                # brightness below the floor is background; the alpha is full from floor + range


@dataclass(frozen=True)
class SecretArt:
    skill_id: int
    name: str
    painting: str
    width: int                                   # of the beast on the screen
    required_level: int
    theme: tuple[int, int, int]                  # the icon's ground colour
    rim: tuple[int, int, int]
    text: str


ARTS = (
    SecretArt(9533, "昼虎", "hirudora", 640, 60, (18, 36, 64), (170, 220, 255),
              "拳风压缩成一头巨大的白虎呼啸而出，一路冲到画面边缘，被它指向的所有怪物都受到同样的巨额伤害。冷却时间5分钟。"),
    SecretArt(9534, "夜凯", "yorugai", 620, 80, (50, 8, 12), (255, 90, 70),
              "开启死门，血红的巨龙横扫全场，被它指向的所有怪物都受到同样的毁灭性伤害，并且移动速度和出手速度都被大幅降低。使用后短时间内自身攻击大增，但会持续损失生命。冷却时间5分钟。"),
)
GAIN = "印八门惊门开启后可在特别忍术页学习"
GAIN_BY_SKILL = {9533: "印八门的惊门开启后，在忍术窗口的特别忍术页学习", 9534: "仙八门的死门开启后，在忍术窗口的特别忍术页学习"}


def keyed(picture: Image.Image) -> Image.Image:
    """The painting on black as a see-through sprite: brightness becomes opacity, the colours stay the painted ones."""
    pixels = np.asarray(picture.convert("RGB"), dtype=np.float32) / 255
    alpha = np.clip((pixels.max(axis=2) - KEY_FLOOR) / KEY_RANGE, 0, 1)
    colour = np.clip(pixels / np.maximum(alpha, 0.35)[..., None], 0, 1)
    sprite = Image.fromarray((np.dstack([colour, alpha]) * 255).round().astype(np.uint8), "RGBA")
    return sprite.crop(sprite.getbbox())


def sprite_of(art: SecretArt) -> Image.Image:
    sprite = keyed(Image.open(PAINTINGS / f"{art.painting}.png"))
    return sprite.resize((art.width, round(sprite.height * art.width / sprite.width)), Image.Resampling.LANCZOS)


def travel(index: int) -> tuple[float, float, float]:
    """Distance from the caster, size and opacity of frame `index`: it accelerates away, grows while leaving and fades out over the last frames."""
    progress = index / (FRAME_COUNT - 1)
    distance = FIRST_DISTANCE + (SCREEN_EDGE - FIRST_DISTANCE) * progress ** 1.6
    size = 0.6 + 0.4 * min(1.0, index / GROW_FRAMES)
    opacity = 1.0 if index < FRAME_COUNT - FADE_FRAMES else 1.0 - 0.3 * (index - (FRAME_COUNT - FADE_FRAMES) + 1)
    return distance, size, max(0.1, opacity)


def frames_of_art(art: SecretArt) -> list[tuple[Image.Image, tuple[int, int]]]:
    """(picture, origin) of every frame."""
    base = sprite_of(art)
    result = []
    for index in range(FRAME_COUNT):
        distance, size, opacity = travel(index)
        picture = base.resize((round(base.width * size), round(base.height * size)), Image.Resampling.LANCZOS)
        alpha = picture.getchannel("A").point(lambda value: round(value * opacity))
        picture.putalpha(alpha)
        result.append((picture, (round(picture.width / 2 - distance), round(picture.height / 2 + CENTRE_ABOVE_FEET))))
    return result


def icon_of(art: SecretArt) -> Image.Image:
    """34x34: the frame of 朝孔雀's icon (its outline is the mask), a dark ground in the theme colour, the beast's head and a bright rim."""
    original = next(iter(frames_of(GAME / "www/act_web_nya_208_isolated/swf/Skill/Skill_000_skill_0004002.swf").values())).convert("RGBA")
    mask = original.getchannel("A")
    ground = Image.new("RGBA", (34, 34), (*art.theme, 255))
    whole = sprite_of(art)
    head = whole.crop((round(whole.width * HEAD_FROM), 0, whole.width, whole.height))
    side = 30
    head = head.resize((side, round(head.height * side / head.width)), Image.Resampling.LANCZOS)
    ground.alpha_composite(head, ((34 - head.width) // 2, (34 - head.height) // 2))
    inner = mask.filter(ImageFilter.MinFilter(3))
    rim = ImageChops.subtract(mask, inner)
    ground.paste(Image.new("RGBA", (34, 34), (*art.rim, 255)), (0, 0), rim)
    ground.putalpha(mask)
    return ground


def skill_record(table, art: SecretArt):
    record = story.clone(fields(table)[TEMPLATE_SKILL])
    key = f"{art.skill_id:07d}"
    effect_bundle = f"Skill_000_skill_{key}_effect"
    icon_bundle = f"Skill_000_skill_{key}"
    pictures, frames = {}, {}
    for index, (picture, origin) in enumerate(frames_of_art(art)):
        class_name = f"{effect_bundle}_{index}"
        pictures[class_name] = picture
        frames[str(index)] = obj(value=obj(className=class_name, swfName=effect_bundle), origin=obj(x=origin[0], y=origin[1]), delay=FRAME_DELAY)
    put(record, "effect", obj(**frames))
    put(record, "icon", obj(value=obj(className=f"{icon_bundle}_icon", swfName=icon_bundle), origin=obj(x=17, y=17), z=0))
    info = fields(record)["info"]
    put(fields(info)["desc"], "name", art.name)
    put(fields(info)["cool_down"], "cdBase", 300)
    put(fields(fields(info)["type_attack"])["effect"], "valueBase", server.FORBIDDEN_SKILL_BALANCE[art.skill_id]["damage_percent"] - 100)
    open_requirements = fields(info)["open"]
    put(open_requirements, "reqLevel", art.required_level)
    put(open_requirements, "reqBook", "0")
    swfs = {f"swf/Skill/{effect_bundle}.swf": swf_writer.build_swf(pictures),
            f"swf/Skill/{icon_bundle}.swf": swf_writer.build_swf({f"{icon_bundle}_icon": icon_of(art)})}
    return key, record, swfs


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    skills = unpack(fields(root["Skill"])["000"])
    table = fields(skills)["skill"]
    all_swfs, names = {}, {}
    for art in ARTS:
        key, record, swfs = skill_record(table, art)
        if key in fields(table):
            raise ValueError("Skill id already used")
        put(table, key, record)
        all_swfs.update(swfs)
        names[key] = dict(name=art.name, desc=f"效果说明：{art.text}", buffDesc=art.text, gain=GAIN_BY_SKILL[art.skill_id])
    put(root["Skill"], "000", story.pack(skills))
    story.add_names(root, "Skill", names)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, all_swfs


def preview(target: Path) -> None:
    sheet = Image.new("RGB", (1800, 760), (70, 96, 78))
    for row, art in enumerate(ARTS):
        feet_y = 330 + row * 380
        for index, (picture, origin) in enumerate(frames_of_art(art)):
            if index % 3:
                continue
            feet_x = 100
            sheet.paste(picture, (feet_x - origin[0], feet_y - origin[1]), picture)
        big = icon_of(art).resize((136, 136), Image.NEAREST)
        sheet.paste(big, (1500 + row * 160, 560), big)
    sheet.save(target)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--preview", type=Path)
    arguments = parser.parse_args()
    if arguments.preview:
        return preview(arguments.preview)
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, swfs = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"], {name: len(body) for name, body in swfs.items()})
    if not arguments.apply:
        print("validated; use --apply to write")
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    sys.exit(main())
