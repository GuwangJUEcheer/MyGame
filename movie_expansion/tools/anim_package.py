"""Turn a finished animation sample into game resources in its own folder, and check them against the live data (read-only):

    python anim_package.py 1000062

Writes <sample>/package/swf/Mob/<swf>.swf (new classes only; the original Mob swf is not touched) and <sample>/package/mob_<action>_section.json
(the section the Mob record would get). Writes nothing into www/ or GameData.dat."""
from __future__ import annotations

import json
import struct
import sys
import zlib
from pathlib import Path

from PIL import Image

import anim_samples
import extract_mob_refs
import swf_writer

sys.path.insert(0, str(swf_writer.GAME / "tools" / "content_patches"))
import build_fire_temple_gameplay as story  # noqa: E402
from patch_tsuchikage_model import fields, unpack  # noqa: E402


def swf_name(sample: anim_samples.Sample) -> str:
    return f"Mob_{sample.mob_id}_{sample.action}"


def class_name(sample: anim_samples.Sample, frame: int) -> str:
    return f"{swf_name(sample)}_{frame}"


def build(sample: anim_samples.Sample) -> Path:
    table = json.loads((sample.folder / "frame_table.json").read_text(encoding="utf-8"))
    pictures = {class_name(sample, row["frame"]): Image.open(sample.folder / "frames" / f"{sample.mob_id}_{sample.action}_{row['frame']}.png").convert("RGBA") for row in table}
    target = sample.folder / "package" / "swf" / "Mob" / f"{swf_name(sample)}.swf"
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(swf_writer.build_swf(pictures))
    section = {str(row["frame"]): {"value": {"swfName": swf_name(sample), "className": class_name(sample, row["frame"])},
                                   "origin": {"x": row["origin"][0], "y": row["origin"][1]}, "delay": str(row["delay"]),
                                   "lt": {"x": row["lt"][0], "y": row["lt"][1]}, "rb": {"x": row["rb"][0], "y": row["rb"][1]}, "head": {"x": row["head"][0], "y": row["head"][1]}}
               for row in table}
    (sample.folder / "package" / f"mob_{sample.action}_section.json").write_text(json.dumps(section, indent=2), encoding="utf-8")
    (sample.folder / "package" / "records.json").write_text(json.dumps(list(sample.records) or [sample.mob_id]), encoding="utf-8")
    return target


def plain(node):
    return {k: plain(v) for k, v in fields(node).items()} if type(node).__name__ == "Obj" else node


def check(sample: anim_samples.Sample, swf: Path) -> list[str]:
    """Every line is a finding; an empty list means all checks passed."""
    problems: list[str] = []
    section = json.loads((sample.folder / "package" / f"mob_{sample.action}_section.json").read_text(encoding="utf-8"))
    images = extract_mob_refs.frames_of(swf)
    if sorted(images) != sorted(class_name(sample, n) for n in range(sample.frames)):
        problems.append(f"swf classes {sorted(images)} are not the {sample.frames} expected ones")
    for number, frame in section.items():
        picture = images.get(frame["value"]["className"])
        if picture is None:
            problems.append(f"frame {number}: class {frame['value']['className']} is not in the swf")
            continue
        if picture.size != (sample.canvas, sample.canvas):
            problems.append(f"frame {number}: size {picture.size}")
        alpha = picture.getchannel("A")
        low, high = alpha.getextrema()
        if low != 0 or high != 255:
            problems.append(f"frame {number}: alpha runs {low}..{high}, expected a transparent background and a solid figure")
        box = alpha.point(lambda v: 255 if v > 40 else 0).getbbox()
        if box is None or box[0] < 0 or box[2] > sample.canvas:
            problems.append(f"frame {number}: figure leaves the canvas ({box})")
        if frame["delay"] != str(sample.delay_ms) or frame["origin"] != {"x": sample.origin[0], "y": sample.origin[1]}:
            problems.append(f"frame {number}: delay/origin differ from the target")
        lt, rb = frame["lt"], frame["rb"]
        if not (lt["x"] < rb["x"] and lt["y"] < rb["y"]):
            problems.append(f"frame {number}: body rectangle {lt} {rb} is empty")
    root = fields(story.amf.Parser((story.LIVE / "dat/GameData.dat").read_bytes()).value())
    raw = fields(root["Mob"])[sample.mob_id]
    record = fields(unpack(raw)) if isinstance(raw, (bytes, bytearray)) else fields(raw)
    if sample.action in record:
        problems.append(f"Mob {sample.mob_id} already has {sample.action}")
    for existing in ("stand", "move", "attack1", "hit1", "die1"):
        if existing not in record:
            problems.append(f"Mob {sample.mob_id} has no {existing}")
    live_swf = story.LIVE / "swf" / "Mob" / f"{swf_name(sample)}.swf"
    if live_swf.exists():
        problems.append(f"{live_swf} already exists in the game")
    return problems


if __name__ == "__main__":
    chosen = anim_samples.SAMPLES[sys.argv[1]]
    built = build(chosen)
    findings = check(chosen, built)
    print(f"{built} ({built.stat().st_size} bytes)")
    print("ALL CHECKS PASSED" if not findings else "\n".join(findings))
