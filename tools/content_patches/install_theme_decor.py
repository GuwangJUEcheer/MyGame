"""Puts a theme's painted scenery (movie_expansion/theme_decor/<theme>/<group>_<name>.png, from generate_theme_decor.py) into the game: one Obj set `rm<theme>` with the record
decor.<group>.<n> (the origin of a piece is its top-left corner, as the game's own scenery) and one swf per picture, Obj_rm<theme>_<group>_<n>.swf, written like the other Obj swfs.

python install_theme_decor.py snow [--apply]     validates and prints by default; --apply writes the live files (stop the server first, a backup must exist)
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import build_fire_temple_gameplay as story  # noqa: E402
import build_iwagakure_art as art  # noqa: E402
import map_themes  # noqa: E402
from patch_tsuchikage_model import fields, obj, put  # noqa: E402

LIVE = story.LIVE


def set_name(theme: map_themes.Theme) -> str:
    return f'rm{theme.key}'


def marker(theme: map_themes.Theme) -> str:
    return f'theme-decor-{theme.key}-v1'


def pieces_of(theme: map_themes.Theme) -> dict[str, list[Path]]:
    """group -> its pictures, numbered in this order."""
    return {pool.l1: map_themes.staged_pictures(theme, pool) for pool in theme.pools}


def patch(raw: bytes, manifest: dict, theme: map_themes.Theme):
    if marker(theme) in manifest.get('projectOverlays', ()):
        raise ValueError('Already installed')
    groups = pieces_of(theme)
    if not any(groups.values()):
        raise ValueError(f'no painted pictures for theme {theme.key}')
    node = story.amf.Parser(raw).value()
    section = fields(node)['Obj']
    if set_name(theme) in fields(section):
        raise ValueError(f'Obj set {set_name(theme)} already exists')
    swfs, record_groups = {}, {}
    for group, paths in groups.items():
        frames = {}
        for number, path in enumerate(paths):
            name = f'Obj_{set_name(theme)}_{group}_{number}'
            swfs[f'swf/Obj/{name}.swf'] = art.single_swf(Image.open(path).convert('RGBA'), name)
            frames[str(number)] = obj(**{'0': obj(value=obj(swfName=name, className=name), origin=obj(x=0, y=0), delay=1000)})
        record_groups[group] = obj(**frames)
    put(section, set_name(theme), story.pack(obj(decor=obj(**record_groups))))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(marker(theme))
    return data, result, swfs


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('theme', choices=sorted(map_themes.THEMES))
    parser.add_argument('--apply', action='store_true')
    arguments = parser.parse_args()
    theme = map_themes.THEMES[arguments.theme]
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs = patch((LIVE / 'dat/GameData.dat').read_bytes(), json.loads(manifest_path.read_text(encoding='utf-8')), theme)
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs')
    if not arguments.apply:
        print('validated; use --apply to write')
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
