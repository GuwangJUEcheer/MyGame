"""Paints a full set of chibi poses for the story bosses that had only a few pictures (BytePlus ModelArk, Seedream 5.5), like the 木人's and the snow dungeon bosses':

  角都 飞段 橙面具带土 白面具带土 六道带土 仙人兜 and the Kage 纲手 我爱罗 雷影 大野木 照美冥

First a standing picture from a description in words (the model refuses to draw anyone it recognises from a picture, so no picture of the character is ever a reference; the game's own
chibi player sprite sets the style); then every pose with that standing picture as the reference: walking and running, a leap, a two-step basic attack, four jutsu poses, a hit, and the fall.

python generate_boss_sets.py stand [name ...]     the standing pictures (a name the model refuses is reported, nothing else is tried)
python generate_boss_sets.py poses [name ...]     the poses of the bosses whose standing picture exists
Pictures go to output/imagegen/boss-sets/originals/<name>.png and poses/<name>-<pose>.png (git-ignored). The key is read from ARK_API_KEY.
"""
import base64
import os
import sys
import urllib.error
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from generate_snow_movie_art import FIGURE_SIZE, request
from generate_snow_movie_poses import POSES, RUN

ART = Path(__file__).resolve().parents[2] / 'output/imagegen/boss-sets'
PLAYER = Path(__file__).resolve().parents[2] / 'output/imagegen/five-kage-redo/refs/ref-player.png'
STAND_STYLE = ('A single cute chibi online-game character sprite, big head and small body like the reference (the same chibi proportions and clean cartoon shading), '
               'full body from head to feet, standing, side-on three-quarter view facing left, centred, filling most of the picture, on a plain pure BLACK background, '
               'no shadow on the ground, no text, no watermark. The reference only shows the game\'s chibi style; do not copy its character. The character: ')
GENERIC_EXTRA = {
    **RUN,
    'leap': 'leaping through the air toward a target, body stretched, arms and weapon thrust ahead, legs trailing behind, mouth open shouting',
    'slash_a': 'the first strike of a two-step attack: one hand or weapon swung across from the left to the right, body twisting, a bright curved streak in the air',
    'slash_b': 'the second strike of a two-step attack: the other hand or weapon swung up from below, body turning the other way, a bright curved streak in the air',
}
# name -> (height in game pixels, description, the four jutsu poses cast, cast_b, cast_c, cast_d)
BOSSES = {
    'kakuzu': (150, 'A tall man in a long black cloak with red cloud patterns and a high collar, a dark hood, a cloth mask over his nose and mouth, a forehead protector with a scratched mark, '
                    'green eyes with red pupils, arms and neck covered in thick black stitches.',
               ('performing his thread jutsu: black thread-like tendrils shooting out of both arms and swirling around him', 'wearing a fierce mask of black threads rising from his back, ready to strike',
                'hurling a big ball of fire from one raised hand, flames licking his cloak', 'sending a bolt of lightning crackling out of his outstretched hand')),
    'hidan': (150, 'A man with slicked-back silver-grey hair and a confident grin, in a long black cloak with red cloud patterns open at the chest, a necklace with a round pendant with a triangle in it, '
                   'a huge red three-bladed scythe on a long chain.',
              ('drawing a white ritual circle with a triangle on the ground around him, grinning', 'standing inside the circle painted black and white like a skeleton, hands spread',
               'swinging the three-bladed scythe in a wide arc by its chain', 'flinging the scythe far ahead on its chain, the blades flashing')),
    'obito_orange': (145, 'A person in a long black cloak with red cloud patterns, wearing an orange spiral mask with a single eye hole, spiky black hair, a hand held up playfully.',
                     ('opening a swirling dark spiral of space in front of him, the mask glowing', 'half sinking into the swirl, becoming see-through',
                      'sending a rushing fireball out of the spiral', 'pulling a swirl of dust and objects into the mask')),
    'obito_white': (150, 'A figure in a dark hooded cloak with a high purple-blue collar, wearing a plain white mask with a large circle around one glowing eye hole and a little ribbon, holding a long dark staff, '
                         'a purple glow from the eye hole.',
                    ('opening a dark purple spiral of space in front of him', 'summoning a chain of black spikes out of the ground',
                     'sending a giant ball of fire from his mouth', 'holding the staff up as a big black sphere gathers above it')),
    'obito_six': (165, 'A young man with spiky white hair, pale cracked skin, black ripple-pattern eyes, a long white-grey robe with a black pattern on the back, six round black orbs floating behind him in a ring.',
                  ('holding up his hand as a big black sphere grows between two floating orbs', 'sending all six floating orbs spinning outward around him',
                   'pushing his hand forward and shoving away everything in front of him with a shock wave', 'pulling everything toward him with a swirling black vortex')),
    'kabuto': (150, 'A pale blue-grey snake-like man with short grey-teal hair, round glasses, purple markings around his eyes, two white horns on each side of his head, cracked scaly skin on his bare chest, '
                    'a long white snake tail, a wide fanged smile.',
               ('spreading his arms as snakes burst out of the ground all around him', 'whipping a long white snake out of his sleeve',
                'blowing a huge cloud of pale green poison mist out of his mouth', 'stretching one palm forward as a big glowing green sphere forms in it')),
    'tsunade': (140, 'A young-looking woman with long blonde hair in two low ponytails, a small purple diamond mark on her forehead, a green haori coat over a grey wrap top with a dark sash, dark trousers and sandals.',
                ('pulling one fist far back, glowing with chakra', 'slamming the fist into the ground, cracks racing out from it',
                 'holding up two fingers on her forehead as the diamond mark glows and lines spread over her face', 'kicking up a huge slab of rock and hurling it ahead')),
    'gaara': (140, 'A young man with short spiky red hair, dark rings around his pale eyes, a small mark on his forehead, a maroon long-sleeved shirt under a grey-purple armoured vest, dark trousers, '
                   'a big sand-coloured gourd strapped on his back.',
              ('raising one arm as a river of sand pours out of the gourd and swirls around him', 'forming a wall of sand in front of him with a flat palm',
               'sending a huge wave of sand crashing forward over the ground', 'closing his raised hand as a sphere of sand folds shut over an unseen target')),
    'raikage': (160, 'A huge muscular dark-skinned man with swept-back white hair and a white goatee, a bare red-brown chest, a white open cloak, a wide golden belt with a round crest, dark trousers and dark wristbands, '
                     'a stern fierce face.',
                ('crackling with yellow lightning all over his body and fists', 'dashing forward as a blur of lightning with one fist out',
                 'thrusting a lightning-sheathed arm ahead like a spear', 'slamming a lightning-wrapped fist into the ground, a ring of sparks racing out')),
    'onoki': (125, 'A very short stout old man with white hair tied in a small topknot, a big white moustache and beard, a grey-green armoured vest over a brown robe, long brown trousers, '
                   'a grumpy wrinkled face, arms crossed.',
              ('holding both hands up making a square with the fingers as a glowing cube of dust forms between them', 'floating a little off the ground with his arms spread',
               'sweeping the cube across in a wide arc that turns everything in its path to dust', 'stamping a foot as a big block of earth rises to protect him')),
    'mei': (150, 'A tall elegant woman with extremely long auburn-orange hair that covers one eye and a tall hair ornament on top, a long deep-blue dress with wide sleeves and a pale sash, laced sandals, '
                 'a gentle but sly smile.',
            ('blowing a thick cloud of greenish acid mist from her mouth, one hand raised', 'blowing out a rush of pink steaming lava from her puffed cheeks',
             'swinging an arm as a wave of boiling water sweeps ahead', 'raising both hands as a rolling mist wall rises around her')),
}


def encoded(path: Path) -> str:
    return 'data:image/png;base64,' + base64.b64encode(path.read_bytes()).decode()


def poses_of(name: str) -> dict[str, str]:
    poses = {pose: text for pose, text in POSES.items() if text}
    poses.update(GENERIC_EXTRA)
    cast, cast_b, cast_c, cast_d = BOSSES[name][2]
    poses.update(cast=cast, cast_b=cast_b, cast_c=cast_c, cast_d=cast_d)
    return poses


def paint_stand(api_key: str, name: str) -> None:
    target = ART / f'originals/{name}.png'
    if target.exists():
        return
    target.parent.mkdir(parents=True, exist_ok=True)
    try:
        target.write_bytes(request(api_key, [encoded(PLAYER)], STAND_STYLE + BOSSES[name][1], FIGURE_SIZE))
    except urllib.error.HTTPError as refusal:
        print('REFUSED', name, refusal.read()[:120], flush=True)
        return
    print('Generated', target.name, flush=True)


def paint_pose(api_key: str, name: str, pose: str, what: str) -> None:
    target = ART / f'poses/{name}-{pose}.png'
    if target.exists():
        return
    target.parent.mkdir(parents=True, exist_ok=True)
    prompt = ('The SECOND reference is the finished character: draw exactly the same character (same face, clothes, colours, proportions, weapon and drawing style), '
              f'now {what}. The first reference only shows the game\'s chibi proportions. Single full-body chibi sprite, side-on three-quarter view facing left, centred, '
              'the whole body inside the picture with empty black space around, on a plain pure BLACK background, no shadow on the ground, no text, no watermark.')
    try:
        target.write_bytes(request(api_key, [encoded(PLAYER), encoded(ART / f'originals/{name}.png')], prompt, FIGURE_SIZE))
    except urllib.error.HTTPError as refusal:
        print('REFUSED', name, pose, refusal.read()[:100], flush=True)
        return
    print('Generated', target.name, flush=True)


def main(arguments: list[str]) -> None:
    if not arguments or arguments[0] not in {'stand', 'poses'}:
        raise SystemExit(__doc__)
    names = arguments[1:] or list(BOSSES)
    unknown = [name for name in names if name not in BOSSES]
    if unknown:
        raise SystemExit(f'Unknown boss(es): {unknown}; known: {list(BOSSES)}')
    api_key = os.environ['ARK_API_KEY']
    with ThreadPoolExecutor(4) as pool:
        if arguments[0] == 'stand':
            list(pool.map(lambda name: paint_stand(api_key, name), names))
        else:
            jobs = [(name, pose, what) for name in names if (ART / f'originals/{name}.png').exists() for pose, what in poses_of(name).items()]
            list(pool.map(lambda job: paint_pose(api_key, *job), jobs))


if __name__ == '__main__':
    main(sys.argv[1:])
