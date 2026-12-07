"""Paints a storyboard of the 仙法螺旋手里剑 (BytePlus ModelArk, Seedream 5.5) and joins it into a preview GIF: the thrower, the throw, the flight, the hit and the needles.

python generate_rasengan_storyboard.py [gif]     paints the missing frames (the first one is the reference of the others), then writes the GIF
Pictures go to output/imagegen/rasengan/story/<n>-<name>.png (git-ignored); the effect pictures of generate_rasengan_art.py are references.
"""
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path


sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from images_to_gif import build_gif  # noqa: E402
from generate_rasengan_art import ART, request, reference
import os
import base64

STORY = ART / 'story'
SIZE = '2304x1728'
SCENE = ('Cute chibi online-game battle scene in a simple clean cartoon style, side view, wide shot, a sandy valley with pale sky. On the left the small chibi game ninja of the first reference (keep his look exactly: face, dark hair, headband, clothes, proportions), on the right a hooded dark-robed enemy ninja standing about six metres away. No text, no watermark. ')
SHURIKEN, DOME, BURST = 'shuriken.png', 'dome.png', 'dome_burst.png'
FRAMES = {
    # name: (what happens, effect picture used as a reference); the first frame is the reference of all the others
    '01-charge': ('The ninja stands with his right arm stretched out to the side and in his hand a small glowing spinning wind shuriken: a thick white-hot swirl as in the effect '
                  'reference. The enemy waits on the right.', SHURIKEN),
    '02-windup': ('The ninja pulls his right arm back beside his head, the glowing wind shuriken in his hand growing bigger and brighter. The enemy waits.', SHURIKEN),
    '03-windup-peak': ('The ninja twists his body back, the arm cocked far behind him, the glowing wind shuriken at its biggest and brightest, wind lines around it.', SHURIKEN),
    '04-swing': ('The ninja swings his arm forward, body turning toward the enemy, the glowing wind shuriken still in his hand with a curved streak of white light behind it.', SHURIKEN),
    '05-release': ('The ninja has thrown it: arm stretched straight toward the enemy, the glowing wind shuriken just leaving his hand with a short trail of white wind.', SHURIKEN),
    '06-flight-1': ('The glowing wind shuriken flies one metre in front of the ninja, spinning, with a streak of white wind behind it. The ninja holds the throwing pose.', SHURIKEN),
    '07-flight-2': ('The glowing wind shuriken flies a third of the way to the enemy, spinning fast, with a long streak of white wind behind it.', SHURIKEN),
    '08-flight-3': ('The glowing wind shuriken flies in the middle between them, spinning fast, with a long streak of white wind. The enemy turns his head toward it.', SHURIKEN),
    '09-flight-4': ('The glowing wind shuriken is almost at the enemy, a long streak of white wind behind it; the enemy is startled and raises his arms.', SHURIKEN),
    '10-impact': ('The glowing wind shuriken hits the enemy: a blinding white flash and a bright white ring of wind exploding at his body, the enemy barely visible inside the light.', SHURIKEN),
    '11-dome-grow': ('A translucent blue-white half-sphere dome is growing out of the flash around the enemy, still small and rising, thin white needles starting to appear inside it, the enemy visible inside.', DOME),
    '12-dome-full': ('The translucent blue-white half-sphere dome now completely wraps the enemy like glass, a few thin white needles inside it, the enemy visible inside as a dark silhouette.', DOME),
    '13-dome-needles': ('The dome is full of hundreds of thin white needles flying in every direction inside it, the enemy a dark silhouette with arms thrown up and body bent.', DOME),
    '14-dome-crack': ('The dome is cracking: bright cracks run over its surface and the needles press against the glass, the enemy silhouette inside is bent over.', BURST),
    '15-burst': ('The dome bursts open and the thin white needles shoot out of it in every direction, a bright white flash in the middle, the enemy is thrown back with his arms spread.', BURST),
    '16-burst-late': ('The dome is gone, only long thin white needle streaks fading in the air, white mist on the ground, the enemy lying on the sand a little further right, the thrower watching from the left.', BURST),
}
FAT_SHURIKEN = (' The wind shuriken is BIG and FAT: a solid, thick, white-hot S-shaped pinwheel of two broad blades, almost as tall as the ninja himself, '
                'as in the effect reference; never thin blades.')
FRAME_MS = 250
LAST_FRAME_MS = 1200


def paint(api_key: str, name: str) -> None:
    target = STORY / f'{name}.png'
    if target.exists():
        return
    what, effect = FRAMES[name]
    images = [reference('ref-player.png'), _original(effect)]
    first = STORY / '01-charge.png'
    if name != '01-charge':
        images.append(_data(first))
    prompt = (SCENE + what + (FAT_SHURIKEN if effect == SHURIKEN else '') + ' The first reference is the thrower, the second shows the exact effect to draw: keep its shape, colours and see-through look.'
              + (' The third reference is the first frame of the same scene: keep the same background, characters, clothes and framing exactly.' if name != '01-charge' else ''))
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(request(api_key, images, prompt, SIZE))
    print('Generated', target.name, flush=True)


def _data(path: Path) -> str:
    return 'data:image/png;base64,' + base64.b64encode(path.read_bytes()).decode()


def _original(name: str) -> str:
    return _data(ART / 'originals' / name)


def write_gif() -> Path:
    pictures = [STORY / f'{name}.png' for name in sorted(FRAMES)]
    return build_gif(pictures, STORY / 'rasen-shuriken-preview.gif', FRAME_MS, LAST_FRAME_MS)


def main(arguments: list[str]) -> None:
    api_key = os.environ['ARK_API_KEY']
    paint(api_key, '01-charge')
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(lambda name: paint(api_key, name), sorted(FRAMES)))
    print(write_gif())


if __name__ == '__main__':
    main(sys.argv[1:])
