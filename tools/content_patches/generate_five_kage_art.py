"""Paints the five Kage of the 四战战场 again as chibi game sprites that follow a group picture of them (BytePlus ModelArk, Seedream 5.5).

The picture itself cannot be a reference: the model refuses to draw anyone it recognises from it (OutputImageSensitiveContentDetected), so each
Kage is described from the picture in words (hair, face, clothes, colours) and drawn in the game's chibi style from the game's own player sprite.

python generate_five_kage_art.py [kage ...]    no names = all five; existing pictures are kept (delete one to paint it again).
Pictures: output/imagegen/five-kage-redo/originals/<kage>.png (standing) and poses/<kage>-<pose>.png (git-ignored); the key is read from ARK_API_KEY.
"""
import base64
import os
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from generate_snow_movie_art import FIGURE_SIZE, request
from generate_snow_movie_poses import POSES

ART = Path(__file__).resolve().parents[2] / 'output/imagegen/five-kage-redo'
STAND_STYLE = ('A single cute chibi online-game character sprite, big head and small body like the reference (the same chibi proportions and clean cartoon shading), '
               'full body from head to feet, standing, side-on three-quarter view facing left, centred, filling most of the picture, on a plain pure BLACK background, '
               'no shadow on the ground, no text, no watermark. The reference only shows the game\'s chibi style; do not copy its character. ')
KAGE = {
    'raikage': 'A huge muscular dark-skinned man with swept-back white hair and a white goatee, a bare red-brown chest, a white open cloak, a wide golden belt with a round '
               'crest, dark trousers with frayed ends and dark wristbands, a stern fierce face.',
    'tsunade': 'A young-looking woman with long blonde hair in two low ponytails, a small purple diamond mark on her forehead, a green haori coat over a grey wrap top '
               'with a dark sash, dark trousers and sandals, a confident calm face.',
    'gaara': 'A young man with short spiky red hair, dark rings around his pale eyes, a small red mark on his forehead, a maroon long-sleeved shirt under a grey-purple '
             'armoured vest, dark trousers, a big sand-coloured gourd strapped on his back, a blank cold face.',
    'onoki': 'A very short stout old man with white hair tied in a small topknot, a big white moustache and beard, a grey-green armoured vest over a brown robe, '
             'long brown trousers, a grumpy wrinkled face, arms crossed.',
    'mei': 'A tall elegant woman with extremely long auburn-orange hair that covers one eye and a tall hair ornament on top, a long deep-blue dress with wide sleeves and '
           'a pale sash, laced sandals, a gentle but sly smile.',
}
SPECIAL = {
    'raikage': 'performing his lightning armour: yellow lightning crackling all over his body and fists, his fists clenched at his sides, hair standing up',
    'tsunade': 'performing her heavy punch: one fist pulled far back and glowing with chakra, the other hand open in front, cracks of light on the ground at her feet',
    'gaara': 'performing his sand technique: one arm raised, a river of sand pouring out of the gourd and swirling around him',
    'onoki': 'performing his dust technique: both hands held up making a square with the fingers, a glowing translucent cube of dust between them',
    'mei': 'performing her acid mist: cheeks puffed and a thick cloud of greenish mist streaming from her mouth, one hand raised',
}


def encoded(path: Path) -> str:
    return 'data:image/png;base64,' + base64.b64encode(path.read_bytes()).decode()


def player() -> str:
    return encoded(ART / 'refs/ref-player.png')


def paint_stand(api_key: str, kage: str) -> None:
    target = ART / f'originals/{kage}.png'
    if not target.exists():
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(request(api_key, [player()], STAND_STYLE + 'The character: ' + KAGE[kage], FIGURE_SIZE))
        print('Generated', target.name, flush=True)


def paint_pose(api_key: str, kage: str, pose: str, what: str) -> None:
    target = ART / f'poses/{kage}-{pose}.png'
    if target.exists():
        return
    target.parent.mkdir(parents=True, exist_ok=True)
    prompt = ('The SECOND reference is the finished character: draw exactly the same character (same face, clothes, colours, proportions and drawing style), '
              f'now {what}. The first reference only shows the game\'s chibi proportions. Single full-body chibi sprite, side-on three-quarter view facing left, centred, '
              'the whole body inside the picture with empty black space around, on a plain pure BLACK background, no shadow on the ground, no text, no watermark.')
    target.write_bytes(request(api_key, [player(), encoded(ART / f'originals/{kage}.png')], prompt, FIGURE_SIZE))
    print('Generated', target.name, flush=True)


def poses_of(kage: str) -> dict[str, str]:
    poses = {name: text for name, text in POSES.items() if text}
    poses['cast'] = SPECIAL[kage]
    return poses


def main(names: list[str]) -> None:
    unknown = [name for name in names if name not in KAGE]
    if unknown:
        raise SystemExit(f'Unknown Kage: {unknown}; known: {list(KAGE)}')
    api_key = os.environ['ARK_API_KEY']
    chosen = names or list(KAGE)
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(lambda kage: paint_stand(api_key, kage), chosen))
        jobs = [(kage, pose, what) for kage in chosen for pose, what in poses_of(kage).items()]
        list(pool.map(lambda job: paint_pose(api_key, *job), jobs))


if __name__ == '__main__':
    main(sys.argv[1:])
