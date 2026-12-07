"""The trailing bodies of 昼虎 and 夜凯, painted frame by frame by Seedream 5.5 behind the heads that are already in the game.

The heads stay exactly as they are (secret_art/hirudora.png and yorugai.png, keyed the way add_secret_arts.py keys them, at the same colours and orientation). For every one of the 12 frames
the model gets a black canvas with the head at the right and is asked to paint only what follows behind it; the frame after the first also gets the previous frame as a second reference so the
wake keeps its shape and advances. The unchanged head sprite is then pasted over the result, so nothing the model does to the head survives.

  hirudora   a compact, rounded, slightly elongated body of compressed air with arc ripples and speed trails (no tiger body)
  yorugai    a continuous, curving wake of red energy: flowing air, arc ripples and speed streaks (no realistic dragon body)

Writes movie_expansion/secret_art/wake/<name>/ : head_canvas.png (the model's reference), raw_NN.png (the model's frames), generation_log.json (model, prompts, files).
The files the game uses are not touched; tools/content_patches/redraw_secret_art_wakes.py packages the frames.

    python secret_art_wake_frames.py [hirudora|yorugai] [--force] [--turn]
"""
from __future__ import annotations

import json
import sys
import threading
from pathlib import Path

import numpy as np
from PIL import Image

import seedream

OUT = seedream.ROOT / "secret_art" / "wake"
SIZE = (2048, 1024)
FRAME_COUNT = 12
HEAD_WIDTH, HEAD_MARGIN = 820, 40                  # the head sprite on the model's canvas: right-aligned, vertically centred
KEY_FLOOR, KEY_RANGE = 0.04, 0.35                  # the keying of add_secret_arts.py
KEEP_HEAD = ("Keep the head of the first reference picture exactly as it is: the same size, the same position, the same colours, the same direction, the same painting style; do not redraw, "
             "move, enlarge or cover it. ")
ARTS = {
    "hirudora": dict(
        head="a roaring tiger head of compressed air, white and pale blue",
        prompt=KEEP_HEAD + ("Around and behind that head paint a huge, thick, forward-driving tiger-shaped shock wave of compressed air that rushes towards the viewer: the air rolls and curls outwards "
                            "around the head and spreads behind it into a wide fan-shaped pressure wave with several layers of flowing arc ripples, drawn in strong perspective, large and heavy near the head "
                            "and shrinking away to the left, so it feels like an enormous tiger-headed wave of air charging at you. Colours: pure white and cold blue-white with pale cyan shading, "
                            "thin electric-blue rim light on the edges, grey-blue shadows; the swirling air lines follow the facial planes of a tiger (broad muzzle, ridged brow, jagged teeth, an amber-orange "
                            "eye), the same as the head. A few radial speed lines and small rock fragments flying out. Not an isolated head, not a realistic tiger body, no comic panel, no text, "
                            "no background scenery. The glow must not hide the head. Pure black background."),
        spread=("the wave has only just started to roll up around the head, still compact, 2 arc layers",) * 4 + ("the wave has swelled and fanned out, 3 to 4 arc layers, curling around the head",) * 4
        + ("the wave is at full size, huge and thick, 5 arc layers, its far edges beginning to dissolve into fragments",) * 4),
    "yorugai": dict(
        head="a red energy dragon in the style of the reference pictures",
        bare=True,                                   # no head reference: the whole dragon is painted in the style of the gif frames
        extra_references=[f"yorugai_gif_frames/gif_{i:02d}.png" for i in (0, 4, 8, 19, 23, 27)],
        prompt=("The reference pictures are six frames of one animation of a translucent red energy dragon: take from them ONLY the way the dragon is drawn (not the people, ground, sky or "
                "background): a dragon whose body is a translucent red glow outlined with fine bright-red contour lines, rows of overlapping scale-like feather strokes, big jagged teeth, curling "
                "whiskers and horns, one glowing orange eye. Paint that dragon charging to the right as a high-speed shock wave: the roaring head at the right third of the canvas, and behind "
                "it the body sweeping back to the left and spreading wide into a fan of scale strokes and layered arcs, with a faint pale pressure ring around the head, a few speed streaks and "
                "small rock fragments. The silhouette says: a dragon head charging forward, a fan of red air trailing behind. Keep the same line style and colours in every frame. No people, no "
                "ground, no sky, no text, no frame or panel. Pure black background."),
        turn=("the dragon head seen exactly from the FRONT, facing the viewer, symmetrical, mouth open and roaring, both eyes glowing orange, the red scale strokes radiating out around the head like a mane, no fan behind it yet; the head is the same size as the profile head will be",
              "the head turning to its right: a three-quarter view from the front, the snout swinging towards the right, the scale strokes beginning to sweep back to the left",
              "the head almost in profile facing right, the body and scale strokes sweeping back to the left, the fan just beginning",
              "the head in full profile facing right, exactly the pose and size of the first picture of the charge in the last reference picture, the fan still narrow"),
        spread=("the dragon has just launched: the head is surging forward, the fan behind it is still narrow and short",) * 4 + ("the fan has opened wide behind the head, many scale strokes",) * 4
        + ("the fan is fully open and huge, its outer edges beginning to dissolve into streaks",) * 4),
}


def keyed(picture: Image.Image, floor: float = KEY_FLOOR, span: float = KEY_RANGE) -> Image.Image:
    pixels = np.asarray(picture.convert("RGB"), dtype=np.float32) / 255
    alpha = np.clip((pixels.max(axis=2) - floor) / span, 0, 1)
    colour = np.clip(pixels / np.maximum(alpha, 0.35)[..., None], 0, 1)
    return Image.fromarray((np.dstack([colour, alpha]) * 255).round().astype(np.uint8), "RGBA")


def head_sprite(name: str) -> Image.Image:
    sprite = keyed(Image.open(seedream.ROOT / "secret_art" / f"{name}.png"))
    sprite = sprite.crop(sprite.getbbox())
    return sprite.resize((HEAD_WIDTH, round(sprite.height * HEAD_WIDTH / sprite.width)), Image.Resampling.LANCZOS)


def head_position(sprite: Image.Image) -> tuple[int, int]:
    return SIZE[0] - HEAD_MARGIN - sprite.width, (SIZE[1] - sprite.height) // 2


def head_canvas(name: str) -> Image.Image:
    sprite = head_sprite(name)
    canvas = Image.new("RGBA", SIZE, (0, 0, 0, 255))
    canvas.alpha_composite(sprite, head_position(sprite))
    return canvas.convert("RGB")


def paint(name: str, force: bool, log: dict, lock: threading.Lock) -> None:
    art, folder = ARTS[name], OUT / name
    folder.mkdir(parents=True, exist_ok=True)
    reference = folder / "head_canvas.png"
    if not art.get("bare"):
        head_canvas(name).save(reference)
    previous = None
    for index in range(FRAME_COUNT):
        prompt = art["prompt"]
        references = [] if art.get("bare") else [reference]
        references += [seedream.ROOT / "secret_art" / "wake" / name for name in art.get("extra_references", [])]
        if "spread" in art:
            prompt += f" Stage of the animation: {art['spread'][index]}."
        if previous is not None:
            references.append(previous)
            prompt += (f" This is frame {index + 1} of {FRAME_COUNT} of an animation: keep the shape, colours and size of the dragon and the wave in the "
                       f"{'last' if art.get('bare') else 'second'} reference picture, "
                       "with the ripples and trails advanced slightly along the flight direction.")
        result = seedream.generate(f"wake_{name}_{index:02d}", prompt, SIZE, references, force=force)
        target = folder / f"raw_{index:02d}.png"
        Image.open(result).convert("RGB").save(target)
        previous = target
        with lock:
            log[name].append({"frame": index, "model": seedream.MODEL, "size": f"{SIZE[0]}x{SIZE[1]}", "prompt": prompt, "references": [p.name for p in references], "cache": result.name, "file": target.name})
        print(name, index, "ok", flush=True)


def paint_turn(name: str, force: bool, log: dict, lock: threading.Lock) -> None:
    """Frames that come before the charge: the dragon faces the viewer and turns to the direction it flies."""
    art, folder = ARTS[name], OUT / name
    gif = [seedream.ROOT / "secret_art" / "wake" / path for path in art["extra_references"]]
    previous = None
    for index, stage in enumerate(art["turn"]):
        prompt = (art["prompt"].split(" Paint that dragon")[0] + " Paint this dragon on the right third of the canvas, as the first part of a turn-and-charge animation. This picture: " + stage
                  + ". The same line style, colours and size in every picture. No people, no ground, no sky, no text, no frame. Pure black background.")
        references = list(gif)
        if previous is not None:
            references.append(previous)
        if index == len(art["turn"]) - 1:
            references.append(folder / "raw_00.png")
        result = seedream.generate(f"wake_{name}_turn_{index:02d}", prompt, SIZE, references, force=force)
        target = folder / f"turn_{index:02d}.png"
        Image.open(result).convert("RGB").save(target)
        previous = target
        with lock:
            log[name].append({"frame": f"turn_{index}", "model": seedream.MODEL, "size": f"{SIZE[0]}x{SIZE[1]}", "prompt": prompt, "references": [p.name for p in references], "cache": result.name, "file": target.name})
        print(name, "turn", index, "ok", flush=True)


def main() -> None:
    names = [name for name in sys.argv[1:] if not name.startswith("--")] or list(ARTS)
    force = "--force" in sys.argv
    turning = "--turn" in sys.argv                    # only the turn frames; their records are added to the existing log
    log, lock = {name: [] for name in names}, threading.Lock()
    if turning:
        for name in names:
            log[name] = json.loads((OUT / name / "generation_log.json").read_text(encoding="utf-8"))
    threads = [threading.Thread(target=paint_turn if turning else paint, args=(name, force, log, lock)) for name in names]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()
    for name in names:
        (OUT / name / "generation_log.json").write_text(json.dumps(log[name], ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    sys.exit(main())
