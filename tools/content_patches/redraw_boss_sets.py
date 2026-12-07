"""The story bosses that had only a few pictures get a full chibi set from the image model (generate_boss_sets.py), like the 木人 and the snow dungeon bosses:

  stand 4, move 4 (a run), jump, attack 6 (a two-step combo), jutsu 9 (four poses), hit 2, die 4

One set serves every template that shares the character (the ladder, world and arena versions of a Kage, the fire temple and 晓 versions of 角都 and 飞段); the first template of a
character gets the swf and the others point at its frames. Their numbers, skills and drops are not touched. Bosses look left like every monster and the server turns them to the player
they fight (FakeFlashSession._faces_its_target), so the sets face left only.

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_snow_movie_dungeon as dungeon
import build_fire_temple_gameplay as story
from generate_boss_sets import ART as SETS
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'boss-pose-sets-v1'
ANIMATIONS = ('stand', 'move', 'jump', 'attack1', 'attack2', 'hit1', 'die1')

# stem -> (standing height in pixels, the templates that share the character: the first one's record is rebuilt, the others point at its frames)
CHARACTERS = {
    'kakuzu': (150, (2_100_025, 2_100_148)),
    'hidan': (150, (2_100_026, 2_100_149)),
    'obito_white': (150, (2_100_091,)),
    'obito_six': (165, (2_100_092,)),
    'kabuto': (150, (2_100_160,)),
    'tsunade': (140, (2_100_072, 2_100_080)),
    'raikage': (160, (2_100_071, 2_100_083, 2_100_022)),
    'onoki': (125, (2_100_075, 2_100_085, 2_100_024)),
    'mei': (150, (2_100_070, 2_100_084, 2_100_023)),
}


def available() -> dict[str, tuple[int, tuple[int, ...]]]:
    """The characters whose standing picture and poses are painted."""
    return {stem: plan for stem, plan in CHARACTERS.items() if (SETS / f'originals/{stem}.png').exists() and len(list((SETS / 'poses').glob(f'{stem}-*.png'))) >= 18}


def rebuild(mobs, stem: str, height: int, templates: tuple[int, ...]) -> dict[str, bytes]:
    first = templates[0]
    figure = dungeon.Figure(first, '', stem, 0, height, (), boss=True, art=SETS)
    record = unpack(fields(mobs)[str(first)])
    swfs = dungeon.dress(record, figure)
    put(mobs, str(first), story.pack(record))
    for template in templates[1:]:
        follower = unpack(fields(mobs)[str(template)])
        for animation in ANIMATIONS:
            put(follower, animation, story.clone(fields(record)[animation]))
        put(fields(follower)['info'], 'portrait', story.clone(fields(fields(record)['info'])['portrait']))
        put(mobs, str(template), story.pack(follower))
    return swfs


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already redrawn')
    node = story.amf.Parser(raw).value()
    mobs = fields(node)['Mob']
    swfs = {}
    for stem, (height, templates) in available().items():
        swfs.update(rebuild(mobs, stem, height, templates))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swfs


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs', round(sum(map(len, swfs.values())) / 1e6), 'MB', sorted(available()))
    if not apply:
        print('validated; use --apply to write')
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
