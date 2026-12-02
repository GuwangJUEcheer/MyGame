"""Paints the four 冰遁 jutsu of the 雪姬忍法帖 dungeon, seven pictures each (BytePlus ModelArk, Seedream 5.5), in the look of the game's own glowing effects.

  冰遁·黑龙暴风雪  风花怒涛's black dragon of snow and frost            冰遁·双龙暴风雪  two such dragons crossing
  冰遁·狼牙雪崩    an avalanche that turns into wolves (狼牙雪崩)       冰遁·一角白鲸    a horned whale of ice (狼牙雪崩)

The jutsu are registered with the elemental jutsu's tables (prepare_elemental_jutsu_art.EFFECTS) so generate_jutsu_frames.py and paint_jutsu_frames.py's
pipeline paints them the same way: the full-size picture first (output/imagegen/elemental-jutsu/singles/<stem>.png), then the six others around it.

python generate_snow_jutsu_art.py [stem ...]     existing pictures are kept. The key is read from ARK_API_KEY.
"""
import base64
import os
import sys

from build_effect_reference_library import references_for
import generate_jutsu_frames as frames
from generate_elemental_jutsu_art import PROMPT as SINGLE_STYLE
from generate_snow_movie_art import request
from prepare_elemental_jutsu_art import ART, EFFECTS, ELEMENT_OF_STEM

# stem -> (skill id, name, design); the design reads like the elemental jutsu's, up to the '; about' the single prompt cuts off
SNOW_JUTSU = {
    'black-dragon-blizzard': (9529, '冰遁·黑龙暴风雪',
                              'a huge dragon made of swirling deep-navy snow and frost, edged all round with bright ice-blue rim light, glowing pale-blue eyes, coiling forward '
                              'with a long trail of white ice crystals and blizzard particles'),
    'twin-dragon-blizzard': (9530, '冰遁·双龙暴风雪',
                             'two huge dragons made of swirling deep-navy snow and frost, edged with bright ice-blue rim light, crossing each other in an X shape from the upper left and '
                             'lower left toward the right, trails of white ice crystals and blizzard particles'),
    'wolf-avalanche': (9531, '冰遁·狼牙雪崩',
                       'a roaring avalanche of glowing white and pale-blue snow that breaks into the shapes of five wolves rushing forward, ice crystals and snow dust flying'),
    'horned-whale': (9532, '冰遁·一角白鲸',
                     'a large whale with one long straight horn, formed only of glowing translucent ice-blue crystal, leaping up out of a splash of ice shards'),
}
ICE_REFERENCE_ELEMENT = 'water'
PEAK_TEXT = frames.STAGES['4-peak']


def register() -> None:
    """Add the jutsu to the shared tables the frame painter reads."""
    for stem, (skill_id, name, design) in SNOW_JUTSU.items():
        EFFECTS.setdefault(stem, (skill_id, name, design))
        ELEMENT_OF_STEM.setdefault(stem, ICE_REFERENCE_ELEMENT)


def paint_single(api_key: str, stem: str) -> None:
    target = ART / 'singles' / f'{stem}.png'
    if target.exists():
        return
    skill_id, name, design = EFFECTS[stem]
    prompt = SINGLE_STYLE.format(name=name, design=design) + f' This picture shows one moment of the effect: {PEAK_TEXT}.'
    references = ['data:image/png;base64,' + base64.b64encode(path.read_bytes()).decode() for path in references_for(ICE_REFERENCE_ELEMENT, 3)]
    for _ in range(frames.ATTEMPTS):
        picture = request(api_key, references, prompt, frames.SIZE)
        if frames.on_black(picture):
            target.write_bytes(picture)
            print('Generated', target.name, flush=True)
            return
    print('NOT ON BLACK:', target.name, flush=True)


def main(stems: list[str]) -> None:
    register()
    chosen = stems or list(SNOW_JUTSU)
    api_key = os.environ['ARK_API_KEY']
    for stem in chosen:
        paint_single(api_key, stem)
    frames.main(chosen)


if __name__ == '__main__':
    main(sys.argv[1:])
