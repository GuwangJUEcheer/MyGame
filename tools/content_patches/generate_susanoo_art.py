"""Paints the 须佐能乎 avatar effects (BytePlus ModelArk, Seedream 5.5) as faithful recolourings of the anime pictures the owner supplied (image to image).

python generate_susanoo_art.py <form> [pose ...]   form: bones (一阶 skeleton), body (二阶 muscled torso) or complete (完全体 armoured warrior); no pose = all.
The 'stand' pose redraws the reference picture exactly (same pose, face, armour, wings, weapons) with only its colouring changed to pale, see-through, ice-blue
chakra; every other pose is the finished standing picture changed only in pose. Existing pictures are kept (delete one to paint it again).
The key is read from ARK_API_KEY. Pictures go to output/imagegen/susanoo/originals/<form>-<pose>.png; the references are in output/imagegen/susanoo/refs/.
"""
import base64
import json
import os
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ART = Path(__file__).resolve().parents[2] / 'output/imagegen/susanoo'
ENDPOINT = 'https://ark.ap-southeast.bytepluses.com/api/v3/images/generations'
MODEL = 'dola-seedream-5-5-261028'
THREADS = 3

COLOURING = ('Change ONLY the colouring: make it PALE, LIGHT and VERY TRANSPARENT ghost-like chakra in a light ice-blue (almost white with a hint of pale sky blue): hair-thin '
             'pale contour lines and a faint, 80% transparent haze as the fill, so that it looks like see-through flickering chakra. Every colour is extremely light and soft: '
             'NO dark blue, NO navy, NO purple, NO solid or opaque fill, NO dark shading. Plain pure BLACK background, nothing else: no ground, no text, no watermark, '
             'and REMOVE any small human figure, gourd or caption that is in the reference.')
EXACT = ('Redraw the FIRST reference picture EXACTLY as a clean flat anime illustration: identical composition, pose, proportions, face, armour, wings, weapons and every line, '
         'nothing added and nothing redesigned. ')
FORMS = {
    # description of what the reference shows, references (the first is the one to copy), canvas
    'bones': ('It is the first-form Susanoo: a skeleton of chakra with curved rib bands around a spine of round joints, a skull-like face with glowing eyes, bony arms and big hands. KEEP EXACTLY: both arms spread out sideways and bent outwards with the big open hands at the far left and right edges, '
              'the skull face with its two round glowing eyes, nose hole and toothed jaw bar and NO hair at all, the same wide ribcage, and the same framing cut off at the pelvis. '
              'Do not draw any person or gourd.',
              ('ref-bones.png', 'ref-bones-light.png'), '2304x1728'),
    'body': ('It is the second-form Susanoo: a huge striped body with muscular arms, ribs inside the chest, and the long-nosed tengu face. The face is shown in the second '
             'reference: keep that face exactly. KEEP EXACTLY: the framing from the head down to the hips only (NO legs), the huge vertical-striped body and shoulders, the hands crossed in front of '
             'the chest. REMOVE the pink flames, the bow, the person, the caption and the green background.', ('ref-sasuke.png', 'ref-face-tengu.png'), '1728x2304'),
    'complete': ('It is the complete Susanoo: an armoured samurai of feather plates with wings, a katana in each hand and the long-nosed tengu face. The face is shown in the second '
                 'reference: keep that face exactly. KEEP EXACTLY: the wide crouching stance, both katanas, the wing plates and the armour lines. NO clouds, NO sky texture and NO white solid areas anywhere '
                 'inside the body, wings or blades: only hair-thin pale contour lines and a very faint see-through haze, far more transparent than a solid ice figure.', ('ref-complete.png', 'ref-face-tengu.png'), '2048x2048'),
}
POSES = {
    'stand': None,
    'stand_b': 'the same picture, but breathing in: chest and shoulders raised slightly',
    'walk_a': 'the same figure leaning forward as it moves, one arm swinging forward',
    'walk_b': 'the same figure leaning forward as it moves, the other arm swinging forward',
    'attack_wind': 'the same figure winding up a huge strike, arms raised high',
    'attack_cut': 'the same figure at the moment of a huge strike, arms/blades swung forward',
    'stab_wind': 'the same figure with one arm pulled far back, ready to strike forward',
    'stab_thrust': 'the same figure with one arm thrust straight forward',
    'hit': 'the same figure recoiling from a blow, head thrown back',
    'sit': 'the same figure sitting down CROSS-LEGGED on the ground (legs crossed in front of it, upright back, calm), both katanas laid across its lap, the wings spread behind it',
    'crouch': 'the same figure crouching MUCH lower: knees deeply bent, the whole body lowered close to the ground, both katanas held ready at its sides',
}


def image_data(path: Path) -> str:
    return 'data:image/png;base64,' + base64.b64encode(path.read_bytes()).decode()


def request(api_key: str, images: list[str], prompt: str, size: str) -> bytes:
    body = {'model': MODEL, 'image': images, 'prompt': prompt,
            'size': size, 'response_format': 'b64_json', 'watermark': False}
    call = urllib.request.Request(ENDPOINT, data=json.dumps(body).encode(),
                                  headers={'Authorization': f'Bearer {api_key}', 'Content-Type': 'application/json'})
    for attempt in range(3):          # the service sometimes fails once and works on the next call
        try:
            with urllib.request.urlopen(call, timeout=300) as response:
                return base64.b64decode(json.load(response)['data'][0]['b64_json'])
        except OSError:
            if attempt == 2:
                raise


def paint(api_key: str, form: str, pose: str) -> None:
    target = ART / f'originals/{form}-{pose}.png'
    if target.exists():
        return
    description, references, size = FORMS[form]
    if pose == 'stand':
        images = [image_data(ART / 'refs' / name) for name in references]
        prompt = EXACT + description + ' ' + COLOURING
    else:
        stand = ART / f'originals/{form}-stand.png'
        if not stand.exists():
            raise SystemExit(f'Paint {form}-stand first')
        reference = ART / 'refs' / references[0]
        images = [image_data(stand)] + ([image_data(reference)] if reference.exists() else [])
        prompt = (f'The FIRST reference is the finished picture: keep its look, face, armour, colouring and transparency exactly, and draw {POSES[pose]}. '
                  'Keep the same framing and the same margins: the whole figure, including raised arms and hands, stays completely inside the picture without touching an edge. If the first reference is cut off at the waist keep exactly that cut-off with NO legs. The second reference only shows the original anime design. Plain pure BLACK background, nothing else.')
    target.write_bytes(request(api_key, images, prompt, size))
    print('Generated', target.name, flush=True)


def touch_up(form: str, instruction: str) -> None:
    """Change one thing in a finished standing picture and keep everything else; the old picture is kept in rejected/."""
    target = ART / f'originals/{form}-stand.png'
    images = [image_data(target), image_data(ART / 'refs' / FORMS[form][1][0])]
    prompt = ('The FIRST reference is a finished picture: keep it EXACTLY identical - same composition, figure, pose, face, lines, colours and transparency - and change '
              f'ONLY this: {instruction} The second reference is the original anime design, to be followed for that change. Plain pure BLACK background, nothing else.')
    picture = request(os.environ['ARK_API_KEY'], images, prompt, FORMS[form][2])
    backup = ART / f'rejected/{form}-stand-before-touch-up-{len(list((ART / "rejected").glob(form + "-stand-before*")))}.png'
    target.replace(backup)
    target.write_bytes(picture)
    print('Touched up', target.name, flush=True)


def zoom_out(form: str, share: int) -> None:
    """Redraw the finished standing picture smaller, whole, with black margins on every side (the first painting was cut off by the edges of the frame); the old one is kept in rejected/."""
    target = ART / f'originals/{form}-stand.png'
    prompt = (f'The FIRST reference is a finished picture whose figure is cut off by the edges of the frame. Draw the SAME figure with the identical look, colours, transparency, face and lines, '
              f'but ZOOMED OUT: the whole figure about {share}% of the frame height, centred, with generous plain pure BLACK margin on all four sides. Complete everything that was cut off: '
              'the tips of the flames above the head, both shoulders, both hands and fingers, and the bottom, which ends with chakra flames fading out into the black. '
              'No part of the figure may touch or cross an edge of the picture. Plain pure BLACK background, nothing else.')
    picture = request(os.environ['ARK_API_KEY'], [image_data(target)], prompt, FORMS[form][2])
    (ART / 'rejected').mkdir(parents=True, exist_ok=True)
    backup = ART / f'rejected/{form}-stand-before-zoom-out-{len(list((ART / "rejected").glob(form + "-stand-before-zoom*")))}.png'
    target.replace(backup)
    target.write_bytes(picture)
    print('Zoomed out', target.name, flush=True)


def main(form: str, names: list[str]) -> None:
    if form == 'touch-up':
        return touch_up(names[0], names[1])
    if form == 'zoom-out':
        return zoom_out(names[0], int(names[1]))
    if form not in FORMS:
        raise SystemExit(f'form must be one of {list(FORMS)}')
    unknown = [name for name in names if name not in POSES]
    if unknown:
        raise SystemExit(f'Unknown pose(s): {unknown}; known: {list(POSES)}')
    api_key = os.environ['ARK_API_KEY']
    with ThreadPoolExecutor(THREADS) as pool:
        list(pool.map(lambda name: paint(api_key, form, name), names or list(POSES)))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
