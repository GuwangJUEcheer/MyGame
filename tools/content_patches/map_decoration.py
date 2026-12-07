"""Scenery for a random map: plants and rocks of the map's theme stand on its platforms (map_themes.py), a random share of each platform, and never on anything that must stay clear.

A piece's record x, y is its top-left corner and the pictures are cropped to their bottom, so a piece stands with its bottom a few px below the walking line (the cap strip of the tiles
starts there). Nothing is mirrored: the map records of the game have no flip field for scenery. Decoration is placed after the parts and ladders and before the monster spots, which then
leave the pieces alone. `decor_problems` checks a finished map on its own, whoever placed the pieces.
"""
from __future__ import annotations

import random

from random_map_generator import GROUND_Y, PORTAL_X, VIEW_ABOVE, DecorAsset, GeneratedMap, Placement, place_spots

SINK = 8                                        # how far a piece's bottom is below the walking line
EDGE_MARGIN = 20                                # a piece keeps this far from both ends of its platform
PIECE_GAP = 24                                  # and from the next piece
COVERAGE = (0.08, 0.18)                         # the share of a platform's length that scenery may cover
TRIES_PER_PLATFORM = 80
LEDGE_THICKNESS = 86                            # a ledge's body below its walking line (as snow_map_sections.draw)
LADDER_CLEAR = 25
PORTAL_CLEAR = 80
PORTAL_HEIGHT = 140
BOSS_CLEAR = 130


def decorate(result: GeneratedMap, assets: list[DecorAsset], missing: list[str], count: int | None = None) -> None:
    """Fill result.decor from the theme's pictures, then lay the monster spots around them. A theme with no pictures stays bare and its gaps are reported.

    By default every platform carries a share of its length (COVERAGE); with `count` the map gets only that many pieces, on platforms chosen by their length (a little scenery)."""
    result.missing_decor = list(missing)
    result.decor = []
    if assets:
        rng = random.Random(f'{result.spec.seed}:decor:{result.spec.theme}')
        if count is None:
            for platform in result.layout.platforms:
                result.decor.extend(decorate_platform(rng, result, platform.index, assets))
        else:
            result.decor = sprinkle(rng, result, assets, count)
    place_spots(result.layout, result.decor)


def sprinkle(rng: random.Random, result: GeneratedMap, assets: list[DecorAsset], count: int) -> list[Placement]:
    platforms = result.layout.platforms
    lengths = [platform.right - platform.left for platform in platforms]
    placed: list[Placement] = []
    for _ in range(count * TRIES_PER_PLATFORM):
        if len(placed) >= count:
            break
        platform, asset = rng.choices(platforms, lengths)[0], rng.choice(assets)
        low, high = platform.left + EDGE_MARGIN, platform.right - EDGE_MARGIN - asset.width
        if high < low:
            continue
        candidate = Placement(asset, platform.index, rng.randrange(low, high + 1), platform.y + SINK - asset.height)
        if not conflicts(result, candidate, [piece for piece in placed if piece.platform == platform.index]):
            placed.append(candidate)
    return placed


def decorate_platform(rng: random.Random, result: GeneratedMap, index: int, assets: list[DecorAsset]) -> list[Placement]:
    platform = result.layout.platforms[index]
    goal = rng.uniform(*COVERAGE) * (platform.right - platform.left)
    placed: list[Placement] = []
    covered = 0
    for _ in range(TRIES_PER_PLATFORM):
        if covered >= goal:
            break
        asset = rng.choice(assets)
        low, high = platform.left + EDGE_MARGIN, platform.right - EDGE_MARGIN - asset.width
        if high < low:
            continue
        candidate = Placement(asset, index, rng.randrange(low, high + 1), platform.y + SINK - asset.height)
        if not conflicts(result, candidate, placed):
            placed.append(candidate)
            covered += asset.width
    return placed


def overlap(first: tuple[int, int, int, int], second: tuple[int, int, int, int], margin: int = 0) -> bool:
    return first[0] - margin < second[2] and second[0] - margin < first[2] and first[1] < second[3] and second[1] < first[3]


def conflicts(result: GeneratedMap, piece: Placement, same_platform: list[Placement]) -> list[str]:
    """What this piece is in the way of (empty when nothing)."""
    layout, box, found = result.layout, piece.box, []
    own = layout.platforms[piece.platform]
    if not (own.left + EDGE_MARGIN <= box[0] and box[2] <= own.right - EDGE_MARGIN):
        found.append('hangs over the end of its platform')
    if box[1] < GROUND_Y - VIEW_ABOVE:
        found.append('rises above the top of the map view')
    for platform in layout.platforms:
        if platform.index != piece.platform and overlap(box, (platform.left, platform.y, platform.right, platform.y + (4000 if platform.index == 0 else LEDGE_THICKNESS))):
            found.append(f'enters platform {platform.index}')
    for number, ladder in enumerate(layout.ladders):
        if overlap(box, (ladder.x - LADDER_CLEAR, ladder.top, ladder.x + LADDER_CLEAR, ladder.bottom)):
            found.append(f'covers ladder {number}')
    for x in (PORTAL_X, result.east_portal_x):
        if overlap(box, (x - PORTAL_CLEAR, GROUND_Y - PORTAL_HEIGHT, x + PORTAL_CLEAR, GROUND_Y + SINK)):
            found.append(f'covers the portal at x={x}')
    for x in layout.boss_x:
        if overlap(box, (x - BOSS_CLEAR, GROUND_Y - 400, x + BOSS_CLEAR, GROUND_Y + SINK)):
            found.append('stands in the Boss arena')
    if any(overlap(box, other.box, PIECE_GAP) for other in same_platform):
        found.append('touches another piece')
    return found


def decor_problems(result: GeneratedMap) -> list[str]:
    """The checks on a finished map: theme, placement, and nothing left on top of a monster spot."""
    found = []
    for number, piece in enumerate(result.decor):
        if piece.asset.theme != result.spec.theme:
            found.append(f'{piece.asset.name} belongs to theme {piece.asset.theme}, not {result.spec.theme}')
        others = [other for other in result.decor[:number] if other.platform == piece.platform]
        found.extend(f'{piece.asset.name} at x={piece.left}: {message}' for message in conflicts(result, piece, others))
    for spot in result.layout.spots:
        for piece in result.decor:
            if piece.platform == spot.platform and piece.left <= spot.x <= piece.box[2]:
                found.append(f'{piece.asset.name} covers a monster spot at x={spot.x}')
    return found
