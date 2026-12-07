"""Paints the in-between pictures of the new elemental jutsu (BytePlus ModelArk, Seedream 5.5), so each jutsu is seven painted pictures instead of one picture animated in code.

The approved picture of a jutsu (generate_elemental_jutsu_art.py) is its full-size moment; six more are painted around it:

  1-spark, 2-gather, 3-rising   the effect appearing, small to nearly full size
  4-peak                        the approved picture itself (copied in, not painted again), except six that were cut off by a straight edge
  5-peak2                       the same effect an instant later, the swirl or streaks in another position
  6-break, 7-fade               the effect tearing apart, then only faint wisps

Every picture is on pure black and keeps the approved picture and two of the game's own effects (effect library) as references, so shape, colour and rendering
style stay the same. paint_jutsu_frames.py turns them into game frames.

python generate_jutsu_frames.py [stem ...]     no names = all; existing pictures are kept (delete one to paint it again). The key is read from ARK_API_KEY.
Pictures go to output/imagegen/elemental-jutsu/frames/<stem>-<stage>.png (git-ignored).
"""
import base64
import io
import os
import shutil
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image

from build_effect_reference_library import references_for
from generate_elemental_jutsu_art import PROMPT as SINGLE_STYLE
from generate_snow_movie_art import request
from prepare_elemental_jutsu_art import ART, EFFECTS, ELEMENT_OF_STEM

FRAMES = ART / 'frames'
SIZE = '2048x2048'
NATIVE_REFERENCES = 2
ATTEMPTS = 3
CORNER, MAX_CORNER_BRIGHTNESS = 96, 40      # a picture whose corners are not dark was not painted on black and cannot be keyed
PEAK_STAGE = '4-peak'
# these approved pictures were painted right up to a straight edge, so their full-size moment is painted again like the others
REPAINTED_PEAK = ('great-annihilation', 'water-collision', 'earth-wall', 'earth-split', 'earth-dragon', 'earth-spikes')
STAGES = {
    '1-spark': 'the very first instant: only a small bright spark and a few tiny glowing particles gathering in the middle, about 12 percent of the final size',
    '2-gather': 'the effect is gathering and forming: its shape just beginning to appear, about 40 percent of the final size, a bright core with particles streaming in',
    '3-rising': 'the effect almost at full size and still surging, about 80 percent of the final size, bright and sharp',
    '4-peak': 'the effect at its full size and its brightest, the complete shape with a soft ragged edge all round it, nothing cut off by a straight line, fully inside the picture',
    '5-peak2': 'the same effect at full size one instant later: the same shape and colours, but the swirl, flames or streaks shifted to another moment of the motion, the brightest white core, a soft ragged edge all round it, nothing cut off by a straight line',
    '6-break': 'the effect tearing apart: the shape thinning into streaks, sparks and drifting particles, dimmer, spread a little wider than at full size',
    '7-fade': 'the last moment: only faint glowing wisps, sparkles and a few drifting embers, very dim and thin, spread over a wide area',
}
ORDER = ('1-spark', '2-gather', '3-rising', PEAK_STAGE, '5-peak2', '6-break', '7-fade')


def encoded(path: Path) -> str:
    return 'data:image/png;base64,' + base64.b64encode(path.read_bytes()).decode()


def frame_path(stem: str, stage: str) -> Path:
    return FRAMES / f'{stem}-{stage}.png'


def prompt_for(stem: str, stage: str) -> str:
    _, name, design = EFFECTS[stem]
    base = SINGLE_STYLE.format(name=name, design=design.split('; about')[0])
    return (base + f' This picture shows one moment of the effect: {STAGES[stage]}. The first reference is the same effect at full size: keep its exact shape, colours and look '
            'in every picture. The other references only show the rendering style of the game.')


def on_black(picture: bytes) -> bool:
    image = Image.open(io.BytesIO(picture)).convert('L')
    width, height = image.size
    corners = [image.crop(box) for box in ((0, 0, CORNER, CORNER), (width - CORNER, 0, width, CORNER), (0, height - CORNER, CORNER, height), (width - CORNER, height - CORNER, width, height))]
    return all(np.asarray(corner).mean() < MAX_CORNER_BRIGHTNESS for corner in corners)


def paint(api_key: str, stem: str, stage: str) -> None:
    target = frame_path(stem, stage)
    if target.exists():
        return
    approved = ART / 'singles' / f'{stem}.png'
    references = [encoded(approved)] + [encoded(path) for path in references_for(ELEMENT_OF_STEM[stem], NATIVE_REFERENCES)]
    for _ in range(ATTEMPTS):
        picture = request(api_key, references, prompt_for(stem, stage), SIZE)
        if on_black(picture):
            target.write_bytes(picture)
            print('Generated', target.name, flush=True)
            return
    print('NOT ON BLACK after', ATTEMPTS, 'tries:', target.name, flush=True)


def main(stems: list[str]) -> None:
    unknown = [stem for stem in stems if stem not in EFFECTS]
    if unknown:
        raise SystemExit(f'Unknown jutsu: {unknown}; known: {list(EFFECTS)}')
    FRAMES.mkdir(parents=True, exist_ok=True)
    chosen = stems or list(EFFECTS)
    for stem in chosen:
        if stem not in REPAINTED_PEAK and not frame_path(stem, PEAK_STAGE).exists():
            shutil.copyfile(ART / 'singles' / f'{stem}.png', frame_path(stem, PEAK_STAGE))
    api_key = os.environ['ARK_API_KEY']
    jobs = [(stem, stage) for stem in chosen for stage in STAGES if stage != PEAK_STAGE or stem in REPAINTED_PEAK]
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(lambda job: paint(api_key, *job), jobs))


if __name__ == '__main__':
    main(sys.argv[1:])
