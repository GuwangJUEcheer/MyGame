"""Paints the poses of the 雪姬忍法帖 dungeon's monsters and bosses (BytePlus ModelArk, Seedream 5.5), each as the same character as its standing picture.

python generate_snow_movie_poses.py [figure ...]    no names = every figure; existing pictures are kept (delete one to paint it again).
Needs the standing pictures of generate_snow_movie_art.py. Pictures go to output/imagegen/snow-movie/poses/<figure>-<pose>.png (git-ignored).
"""
import os
import sys
from concurrent.futures import ThreadPoolExecutor

from generate_snow_movie_art import ART, BOSSES, FIGURES, FIGURE_SIZE, MOBS, data, request

POSES = {
    'walk_a': 'taking a step forward with its LEFT leg (left foot forward, right foot behind), arms swinging opposite to the legs, body leaning slightly forward',
    'walk_b': 'taking a step forward with its RIGHT leg (right foot forward, left foot behind), arms swinging opposite to the legs, body leaning slightly forward',
    'attack_wind': 'winding up its basic attack: body leaning back, its weapon or arm raised and pulled back ready to strike',
    'attack_strike': 'at the moment of its basic attack: body lunging forward, its weapon or arm swung fully forward, mouth open shouting',
    'cast': None,        # taken from SPECIAL
    'hit': 'recoiling from a blow: head thrown back, body bent backwards, eyes shut in pain',
    'die_stagger': 'staggering backwards after a deadly blow: knees buckling, arms flung out, body leaning far back',
    'die_fall': 'lying flat on the ground, defeated and motionless, completely horizontal on its back, the whole body inside the picture',
}
BOSS_POSES = {'cast_b': None}
SPECIAL = {
    'mob_armour_ninja': 'performing a ninjutsu: the spear planted in the ground with one hand, the other hand raised with two fingers, sparkles of pale-blue ice chakra around the raised hand',
    'mob_launcher_ninja': 'firing its launcher: leaning back against the recoil, the launcher pointing forward with a burst of small spinning kunai shooting out of its barrels',
    'mob_heat_machine': 'venting: its chest core blazing bright orange, both pincer arms spread wide and a big cloud of white steam bursting from its back',
    'mob_ice_blade': 'performing a ninjutsu: both ice blades crossed in front of its chest, cold blue chakra wisps curling around the blades',
    'mob_snow_wolf': 'howling: head thrown up and mouth open wide, chest swelled, a faint swirl of snow around its feet',
    'mob_seal_priest': 'performing a ninjutsu: both hands forming a hand seal in front of his chest, paper charms floating around him, a faint glow between his hands',
    'boss_nadare_roga': 'performing his avalanche technique: both claw hands raised high above his head, white snow whirling up around him, fangs bared',
    'boss_fubuki': 'performing her blizzard technique: the war fan opened wide and swept to the side, a swirl of snowflakes bursting from the fan',
    'boss_mizore': 'performing his quake technique: the iron hammer raised high above his head with both hands, snow and rubble lifting off the ground at his feet',
    'boss_doto': 'performing his first technique: one arm stretched forward with an open palm, blue chakra gathering into a spinning ring of ice spikes in front of the palm',
}
SECOND_SPECIAL = {
    'boss_nadare_roga': 'performing a leaping claw slash: body twisted in mid-air, one claw hand swung across, motion streaks',
    'boss_fubuki': 'performing a frozen-fan throw: the war fan flung out of her hand spinning forward, her arm extended, hair flying',
    'boss_mizore': 'performing a ground slam: bent far forward with the hammer smashed down on the ground, cracks spreading from it',
    'boss_doto': 'performing his second technique: the crystal necklace held up in one hand, rainbow light bursting from it, his cape billowing',
}


def poses_of(figure: str) -> dict[str, str]:
    poses = {name: text for name, text in POSES.items() if text}
    poses['cast'] = SPECIAL[figure]
    if figure in BOSSES:
        poses['cast_b'] = SECOND_SPECIAL[figure]
    return poses


def paint(api_key: str, figure: str, pose: str, what: str) -> None:
    target = ART / f'poses/{figure}-{pose}.png'
    if target.exists():
        return
    stand = ART / f'originals/{figure}.png'
    if not stand.exists():
        raise SystemExit(f'Paint {figure} first (generate_snow_movie_art.py)')
    target.parent.mkdir(parents=True, exist_ok=True)
    images = [data('ref-player.png'), 'data:image/png;base64,' + __import__('base64').b64encode(stand.read_bytes()).decode()]
    prompt = ('The SECOND reference is the finished character: draw exactly the same character (same face, clothes, colours, proportions, weapon and drawing style), '
              f'now {what}. The first reference only shows the game\'s chibi proportions. Single full-body chibi sprite, side-on three-quarter view facing left, centred, '
              'the whole body and weapon inside the picture with empty black space around, on a plain pure BLACK background, no shadow on the ground, no text, no watermark.')
    target.write_bytes(request(api_key, images, prompt, FIGURE_SIZE))
    print('Generated', target.name, flush=True)


def main(names: list[str]) -> None:
    unknown = [name for name in names if name not in FIGURES]
    if unknown:
        raise SystemExit(f'Unknown figure(s): {unknown}; known: {list(FIGURES)}')
    api_key = os.environ['ARK_API_KEY']
    jobs = [(figure, pose, what) for figure in (names or list(FIGURES)) for pose, what in poses_of(figure).items()]
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(lambda job: paint(api_key, *job), jobs))


if __name__ == '__main__':
    main(sys.argv[1:])
