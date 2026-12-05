"""The trailing bodies of 昼虎 and 夜凯, painted frame by frame by Seedream 5.5 behind the heads that are already in the game.

The heads stay exactly as they are (secret_art/hirudora.png and yorugai.png, keyed the way add_secret_arts.py keys them, at the same colours and orientation). For every one of the 12 frames
the model gets a black canvas with the head at the right and is asked to paint only what follows behind it; the frame after the first also gets the previous frame as a second reference so the
wake keeps its shape and advances. The unchanged head sprite is then pasted over the result, so nothing the model does to the head survives.

  hirudora   a compact, rounded, slightly elongated body of compressed air with arc ripples and speed trails (no tiger body)
  yorugai    a continuous, curving wake of red energy: flowing air, arc ripples and speed streaks (no realistic dragon body)

Writes movie_expansion/secret_art/wake/<name>/ : head_canvas.png (the model's reference), raw_NN.png (the model's frames), generation_log.json (model, prompts, files).
The files the game uses are not touched; tools/content_patches/redraw_secret_art_wakes.py packages the frames.

    python secret_art_wake_frames.py [hirudora|yorugai] [--force]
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
        prompt=KEEP_HEAD + ("Paint only what follows behind the head, to its left: a compact, rounded, slightly elongated body of dense compressed air, white and pale blue and grey-blue, "
                            "which the head leads like a fired air bullet, with a few curved arc-shaped ripple waves spreading out along the flight direction and short speed trails streaking back "
                            "to the left. Do not draw a tiger body, legs or tail, and do not make it a plain ball: it is a tiger-headed air bullet. Nothing may cover the head. "
                            "No text, no people, no ground, nothing else. Pure black background.")),
    "yorugai": dict(
        head="a roaring dragon head of blood-red chakra with glowing yellow eyes",
        prompt=KEEP_HEAD + ("Paint only what follows behind the head, to its left: one continuous, smoothly curving wake of red and crimson energy that winds back from the head as a flowing ribbon, "
                            "made of flowing air currents, curved ripple arcs and speed streaks that thin out into trailing lines. It is energy, not a realistic dragon body: no scales, no legs, no "
                            "claws. The glow must not cover the head. No text, no people, no ground, nothing else. Pure black background.")),
}


def keyed(picture: Image.Image) -> Image.Image:
    pixels = np.asarray(picture.convert("RGB"), dtype=np.float32) / 255
    alpha = np.clip((pixels.max(axis=2) - KEY_FLOOR) / KEY_RANGE, 0, 1)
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
    head_canvas(name).save(reference)
    previous = None
    for index in range(FRAME_COUNT):
        prompt = art["prompt"]
        references = [reference]
        if previous is not None:
            references.append(previous)
            prompt += (f" This is frame {index + 1} of {FRAME_COUNT} of an animation: keep the shape, colours and size of what is behind the head in the second reference picture, "
                       "with the ripples and trails advanced slightly along the flight direction.")
        result = seedream.generate(f"wake_{name}_{index:02d}", prompt, SIZE, references, force=force)
        target = folder / f"raw_{index:02d}.png"
        Image.open(result).convert("RGB").save(target)
        previous = target
        with lock:
            log[name].append({"frame": index, "model": seedream.MODEL, "size": f"{SIZE[0]}x{SIZE[1]}", "prompt": prompt, "references": [p.name for p in references], "cache": result.name, "file": target.name})
        print(name, index, "ok", flush=True)


def main() -> None:
    names = [name for name in sys.argv[1:] if not name.startswith("--")] or list(ARTS)
    force = "--force" in sys.argv
    log, lock = {name: [] for name in names}, threading.Lock()
    threads = [threading.Thread(target=paint, args=(name, force, log, lock)) for name in names]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()
    for name in names:
        (OUT / name / "generation_log.json").write_text(json.dumps(log[name], ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    sys.exit(main())
