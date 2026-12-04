"""Which decoration a random map may use: a theme names the pools of the game's own object pictures that belong to its climate and ground, and nothing else.

A pool is one group of Obj.<set>.<l0>.<l1> (the plants, rocks and dunes of the 'nature' group: houses and signs are not scenery). Pieces that do not suit the climate are listed in
`exclude` (carrots and giant mushrooms are not in a temperate forest, a lotus leaf is not on dry land). A theme whose pools are missing or empty is reported (`load_assets`), never filled
from another theme.
"""
from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

import build_iwagakure_art as art
from patch_tsuchikage_model import fields, unpack
from PIL import Image
from random_map_generator import DecorAsset

STAGED = Path(__file__).resolve().parents[2] / 'movie_expansion' / 'theme_decor'     # pictures painted for a theme (generate_theme_decor.py), before install_theme_decor.py puts them in GameData


@dataclass(frozen=True)
class Pool:
    set_name: str
    l0: str
    l1: str = 'nature'
    exclude: frozenset[str] = frozenset()


@dataclass(frozen=True)
class Theme:
    key: str
    label: str
    climate: str
    pools: tuple[Pool, ...]
    needs: tuple[str, ...] = ()         # kinds of picture the theme should have and does not yet (reported with the missing pools)


THEMES = {
    'fire': Theme('fire', '火之国', 'temperate forest and meadow: broad-leaf trees, bushes, grass and wild flowers',
                  (Pool('acc', 'muye'), Pool('acc', 'grassySoil', exclude=frozenset({'3', '5', '6', '9', '11'})), Pool('acc', 'midForest', exclude=frozenset({'8'})))),
    'sand': Theme('sand', '砂之国', 'dry desert: cactus, dead trees, dry grass, dunes and rocks', (Pool('acc', 'shazhiguo'),)),
    'snow': Theme('snow', '雪之国', 'snow country: snow-laden conifers, frosted shrubs, dead grass in snow drifts, icicles',
                  (Pool('rmsnow', 'decor', 'plant'), Pool('rmsnow', 'decor', 'ice'))),
}

MOVIE_NAMES = ('幻之地底遗迹', '魍魉篇', '羁绊', '火之意志的继承者', '失落之塔', '血狱', '忍者之路')
for _index, _name in enumerate(MOVIE_NAMES, start=1):
    THEMES[f'mv{_index}'] = Theme(f'mv{_index}', _name, 'a few small props that dress a movie dungeon map', (Pool(f'rmmv{_index}', 'decor', 'prop'),))


def staged_pictures(theme: Theme, pool: Pool) -> list[Path]:
    """The painted pictures of a pool that is not in GameData yet, in the order install_theme_decor.py numbers them."""
    return sorted((STAGED / theme.key).glob(f'{pool.l1}_*.png'))


def load_assets(root, theme: Theme) -> tuple[list[DecorAsset], list[str]]:
    """(the pictures of this theme with their sizes, what is missing). `root` is the parsed GameData.

    A pool that is only painted, not installed, still gives its pictures (so the map can be drawn and checked) and is reported as not installed: maps that use it must not be written until it is."""
    assets, missing = [], []
    objects = fields(root['Obj'])
    for pool in theme.pools:
        pieces = _pool_pieces(objects, pool)
        if not pieces and staged_pictures(theme, pool):
            for l2, path in enumerate(staged_pictures(theme, pool)):
                assets.append(DecorAsset(theme.key, pool.set_name, pool.l0, pool.l1, str(l2), *Image.open(path).size, label=path.stem))
            missing.append(f'pool {pool.set_name}.{pool.l0}.{pool.l1} is painted but not installed in GameData (install_theme_decor.py)')
            continue
        if not pieces:
            missing.append(f'pool {pool.set_name}.{pool.l0}.{pool.l1} has no pictures')
        for l2, frames in pieces.items():
            if l2 in pool.exclude:
                continue
            width, height = picture_size(theme, pool, l2, fields(fields(fields(frames)['0'])['value']))
            assets.append(DecorAsset(theme.key, pool.set_name, pool.l0, pool.l1, l2, width, height, label=_label(theme, pool, l2)))
    if not theme.pools:
        missing.append(f'theme {theme.key} has no pools: {theme.climate}')
    return assets, missing


def _label(theme: Theme, pool: Pool, l2: str) -> str:
    staged = staged_pictures(theme, pool)
    return staged[int(l2)].stem if pool.set_name != 'acc' and int(l2) < len(staged) else f'{pool.l0}:{l2}'


def picture_size(theme: Theme, pool: Pool, l2: str, value) -> tuple[int, int]:
    """A piece's size from its swf; an installed-in-this-run piece has no swf on disk yet, its painted picture is the same."""
    try:
        return art.live_art(value['swfName'])[value['className']].size
    except FileNotFoundError:
        return Image.open(staged_pictures(theme, pool)[int(l2)]).size


def _pool_pieces(objects, pool: Pool) -> dict:
    if pool.set_name not in objects:
        return {}
    groups = fields(unpack(objects[pool.set_name]))
    return fields(fields(groups[pool.l0])[pool.l1]) if pool.l0 in groups and pool.l1 in fields(groups[pool.l0]) else {}
