"""A random map made of 3-4 reusable parts, built on the snow dungeon's own map pieces (snow_map_sections.Platform / Ladder / Spot / Layout), so build_snow_map.py writes it unchanged.

Layers count the ground: 3 layers = ground + 2 tiers of ledges, 4 layers = ground + 3 tiers. A part is 960 px wide, stands on the one ground line, and covers one or more tiers; its ledges
are reached by ladders that join neighbouring tiers (ground = tier 0). Which parts are used, in which order, mirrored or not, shifted left or right and how high each ledge stands is
decided by the seed alone (a private random.Random: the same seed always gives the same map). A drawn map is checked (`problems`) and drawn again until it passes.

python random_map_generator.py --seeds 1 2 3 [--parts 3|4] [--layers 3|4] [--theme fire|sand|snow] [--debug folder]
"""
from __future__ import annotations

import argparse
import random
from collections import deque
from dataclasses import dataclass, field
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from snow_map_sections import (CAP_SPAN, GROUND_Y, LEFT_MARGIN, PORTAL_MARGIN, SECTION_WIDTH, SPOT_STEP_GROUND, SPOT_STEP_LEDGE, TILE, VIEW_ABOVE, VIEW_BELOW,
                               Ladder, Layout, Platform, Spot, snap_width, spots_along)

TIER_HEIGHTS = {1: 175, 2: 350, 3: 525}         # a tier's walking line above the ground; one step is the longest ladder the snow maps already use plus a little
HEIGHT_JITTER = (-10, 0, 10)
SHIFTS = (-20, 0, 20)                           # a part's content may slide this far inside its 960 px
MIN_CLEARANCE = 150                             # ledges that overlap in x stand at least this far apart in height (the lowest ledge of the snow maps, over the ground)
MIN_SAME_TIER_GAP = 40
LADDER_EDGE_MARGIN = 50                         # a ladder keeps this far from both ends of the platforms it joins
LADDER_SPACING = 80
LADDER_PORTAL_CLEAR = 40
SPOT_DECOR_CLEAR = 15                           # no monster stands this close to a piece of decoration
LADDER_SPOT_CLEAR = 60                          # no monster stands this close to a ladder's foot or top
ROPE_WIDTH_CLEAR = 15
PORTAL_X = 90
MAX_ATTEMPTS = 200
GROUND = -1


@dataclass(frozen=True)
class Ledge:
    left: int                   # in the part's own 0-960
    width: int                  # one a row of tiles can have: 120 * k + 140
    tier: int


@dataclass(frozen=True)
class Rung:
    x: int
    upper: int                  # ledge index
    lower: int                  # ledge index, or GROUND


@dataclass(frozen=True)
class PartTemplate:
    key: str
    label: str
    ledges: tuple[Ledge, ...]
    rungs: tuple[Rung, ...]
    arena: bool = False         # the open ground in the middle is where a Boss may stand

    @property
    def top_tier(self) -> int:
        return max(ledge.tier for ledge in self.ledges)

    @property
    def tiers(self) -> frozenset[int]:
        return frozenset(ledge.tier for ledge in self.ledges)


TEMPLATES = (
    PartTemplate('flat', '平直台', (Ledge(100, 740, 1),), (Rung(150, 0, GROUND), Rung(790, 0, GROUND))),
    PartTemplate('stagger', '错层台', (Ledge(40, 500, 1), Ledge(420, 500, 2)), (Rung(90, 0, GROUND), Rung(480, 1, 0))),
    PartTemplate('bridge', '短桥', (Ledge(60, 380, 1), Ledge(520, 380, 1)), (Rung(110, 0, GROUND), Rung(850, 1, GROUND))),
    PartTemplate('twin', '双平台', (Ledge(60, 380, 1), Ledge(520, 380, 1), Ledge(260, 500, 2)),
                 (Rung(110, 0, GROUND), Rung(850, 1, GROUND), Rung(350, 2, 0), Rung(650, 2, 1))),
    PartTemplate('tower', '塔楼', (Ledge(100, 740, 1), Ledge(200, 500, 2), Ledge(330, 260, 3)),
                 (Rung(150, 0, GROUND), Rung(790, 0, GROUND), Rung(260, 1, 0), Rung(390, 2, 1))),
    PartTemplate('notch', '凹口台', (Ledge(40, 380, 2), Ledge(540, 380, 2), Ledge(300, 380, 1)),
                 (Rung(480, 2, GROUND), Rung(360, 0, 2), Rung(610, 1, 2))),
    PartTemplate('arena', '战场', (Ledge(100, 260, 1), Ledge(600, 260, 1)), (Rung(150, 0, GROUND), Rung(810, 1, GROUND)), arena=True),
    PartTemplate('cave', '窟台', (Ledge(60, 380, 1), Ledge(260, 500, 2), Ledge(540, 380, 1)),
                 (Rung(110, 0, GROUND), Rung(350, 1, 0), Rung(640, 1, 2), Rung(870, 2, GROUND))),
    PartTemplate('stairs', '阶梯', (Ledge(40, 380, 1), Ledge(300, 380, 2), Ledge(560, 380, 3)),
                 (Rung(90, 0, GROUND), Rung(360, 1, 0), Rung(620, 2, 1))),
    PartTemplate('span', '跨台', (Ledge(40, 260, 1), Ledge(660, 260, 1), Ledge(160, 620, 2)),
                 (Rung(90, 0, GROUND), Rung(870, 1, GROUND), Rung(230, 2, 0), Rung(730, 2, 1))),
)


@dataclass(frozen=True)
class RandomMapSpec:
    seed: int
    parts: int | None = None    # 3 or 4; None lets the seed choose
    layers: int | None = None   # 3 or 4, ground included; None lets the seed choose
    theme: str | None = None    # a key of map_themes.THEMES; None puts no decoration on the map
    arenas: int = 1             # open arenas (where a Boss may stand): one per Boss the map holds


@dataclass(frozen=True)
class DecorAsset:
    """One picture of the game's object sets (Obj.<set>.<l0>.<l1>.<l2>); its record's origin is its top-left corner."""
    theme: str
    set_name: str
    l0: str
    l1: str
    l2: str
    width: int
    height: int
    label: str = ''             # a readable name for the debug picture (a painted piece's file name)

    @property
    def name(self) -> str:
        return f'{self.set_name}:{self.l0}:{self.l1}:{self.l2}'


@dataclass(frozen=True)
class Placement:
    asset: DecorAsset
    platform: int               # the platform it stands on
    left: int                   # the map x of its left edge
    top: int                    # the map y of its top edge (the record's x, y)

    @property
    def box(self) -> tuple[int, int, int, int]:
        return self.left, self.top, self.left + self.asset.width, self.top + self.asset.height


@dataclass(frozen=True)
class PlacedPart:
    number: int                 # 1-based, left to right
    template: PartTemplate
    mirrored: bool
    shift: int
    left: int                   # the 960 px this part owns, in map x
    right: int
    platforms: tuple[int, ...]  # indexes into Layout.platforms


@dataclass(frozen=True)
class Link:
    ladder: int                 # index into Layout.ladders
    upper: int                  # platform indexes
    lower: int


@dataclass
class GeneratedMap:
    spec: RandomMapSpec
    layers: int
    layout: Layout
    parts: list[PlacedPart] = field(default_factory=list)
    links: list[Link] = field(default_factory=list)
    tiers: dict[int, int] = field(default_factory=dict)         # platform index -> tier (the ground is 0)
    decor: list[Placement] = field(default_factory=list)
    missing_decor: list[str] = field(default_factory=list)      # what the theme lacks, reported instead of filled from another theme

    @property
    def spawn(self) -> tuple[int, int]:
        return PORTAL_X, self.layout.ground.y

    @property
    def east_portal_x(self) -> int:
        return self.layout.width - PORTAL_X

    def platform_name(self, index: int) -> str:
        if index == 0:
            return 'ground'
        part = next(part for part in self.parts if index in part.platforms)
        return f'{part.number}-{part.platforms.index(index) + 1}'


# --- drawing a map -------------------------------------------------------------------------------------------------------------------

def choose_templates(rng: random.Random, parts: int, layers: int, arenas: int) -> list[PartTemplate]:
    """Parts whose tiers reach exactly layers - 1, with the wanted number of arenas and no neighbours alike."""
    usable = [template for template in TEMPLATES if template.top_tier <= layers - 1]
    for _ in range(MAX_ATTEMPTS):
        picks = [rng.choice(usable) for _ in range(parts)]
        reaches_top = max(template.top_tier for template in picks) == layers - 1
        no_twins = all(first is not second for first, second in zip(picks, picks[1:]))
        if sum(template.arena for template in picks) == arenas and reaches_top and no_twins:
            return picks
    raise ValueError(f'no {parts} parts reach {layers} layers')


def place_part(rng: random.Random, number: int, template: PartTemplate, platforms: list[Platform], tiers: dict[int, int]) -> tuple[PlacedPart, list[tuple[Ladder, int, int]]]:
    origin = LEFT_MARGIN + (number - 1) * SECTION_WIDTH
    mirrored, shift = rng.random() < 0.5, rng.choice(SHIFTS)
    flip = (lambda left, width: SECTION_WIDTH - left - width) if mirrored else (lambda left, width: left)
    first = len(platforms)
    for ledge in template.ledges:
        left = origin + shift + flip(ledge.left, ledge.width)
        pieces, width = snap_width(ledge.width)
        y = GROUND_Y - TIER_HEIGHTS[ledge.tier] - rng.choice(HEIGHT_JITTER)
        platforms.append(Platform(len(platforms), left, left + width, y, pieces))
        tiers[len(platforms) - 1] = ledge.tier
    ladders = []
    for rung in template.rungs:
        x = origin + shift + (SECTION_WIDTH - rung.x if mirrored else rung.x)
        upper = first + rung.upper
        lower = first + rung.lower if rung.lower != GROUND else 0
        ladders.append((Ladder(x, platforms[upper].y, platforms[lower].y), upper, lower))
    placed = PlacedPart(number, template, mirrored, shift, origin, origin + SECTION_WIDTH, tuple(range(first, len(platforms))))
    return placed, ladders


def draw_map(rng: random.Random, spec: RandomMapSpec) -> GeneratedMap:
    layers = spec.layers or rng.choice((3, 4))
    parts = spec.parts or rng.choice((3, 4))
    ground_pieces, ground_width = snap_width(LEFT_MARGIN * 2 + SECTION_WIDTH * parts)
    layout = Layout(width=ground_width)
    layout.platforms.append(Platform(0, 0, ground_width, GROUND_Y, ground_pieces))
    result = GeneratedMap(spec, layers, layout, tiers={0: 0})
    for number, template in enumerate(choose_templates(rng, parts, layers, spec.arenas), start=1):
        placed, ladders = place_part(rng, number, template, layout.platforms, result.tiers)
        result.parts.append(placed)
        for ladder, upper, lower in ladders:
            result.links.append(Link(len(layout.ladders), upper, lower))
            layout.ladders.append(ladder)
        if template.arena:
            layout.boss_x.append(placed.left + SECTION_WIDTH // 2)
    place_spots(layout)
    return result


def place_spots(layout: Layout, decor: list[Placement] = ()) -> None:
    """Monster spots along every platform, except at a ladder and under a piece of decoration."""
    portals = (PORTAL_X, layout.width - PORTAL_X)
    spots = spots_along(layout.ground, SPOT_STEP_GROUND, portals)
    for platform in layout.platforms[1:]:
        spots.extend(spots_along(platform, SPOT_STEP_LEDGE))
    layout.spots = [spot for spot in spots if not near_a_ladder(layout, spot) and not under_decor(spot, decor)]


def under_decor(spot: Spot, decor: list[Placement]) -> bool:
    return any(piece.platform == spot.platform and piece.left - SPOT_DECOR_CLEAR <= spot.x <= piece.box[2] + SPOT_DECOR_CLEAR for piece in decor)


def near_a_ladder(layout: Layout, spot: Spot) -> bool:
    return any(abs(spot.x - ladder.x) < LADDER_SPOT_CLEAR and spot.y in (ladder.top, ladder.bottom) for ladder in layout.ladders)


def generate(spec: RandomMapSpec) -> GeneratedMap:
    """The map of this seed: drawn again from the same random stream until it passes every check."""
    rng = random.Random(spec.seed)
    found: list[str] = []
    for _ in range(MAX_ATTEMPTS):
        result = draw_map(rng, spec)
        found = problems(result)
        if not found:
            return result
    raise ValueError(f'seed {spec.seed}: no playable map in {MAX_ATTEMPTS} draws; last problems: {found}')


# --- the checks ----------------------------------------------------------------------------------------------------------------------

def check_shape(result: GeneratedMap) -> list[str]:
    found = []
    if len(result.parts) not in (3, 4):
        found.append(f'{len(result.parts)} parts, wanted 3 or 4')
    measured = 1 + len({tier for tier in result.tiers.values() if tier})
    if measured != result.layers or set(result.tiers.values()) != set(range(result.layers)):
        found.append(f'layers {measured} measured, {result.layers} wanted, tiers {sorted(set(result.tiers.values()))}')
    return found


def check_tiles(result: GeneratedMap) -> list[str]:
    layout, found = result.layout, []
    for platform in layout.platforms:
        pieces, width = snap_width(platform.right - platform.left)
        if (pieces, width) != (platform.pieces, platform.right - platform.left):
            found.append(f'platform {platform.index} is not a width a row of tiles can have')
        if platform.left < 0 or platform.right > layout.width:
            found.append(f'platform {platform.index} reaches outside the map')
    return found


def check_spacing(result: GeneratedMap) -> list[str]:
    """Platforms that meet in x (with a gap of margin) stand at least MIN_CLEARANCE apart in height: no two ledges of one tier touch, and nothing is low-roofed."""
    found, platforms = [], result.layout.platforms
    for index, first in enumerate(platforms):
        for second in platforms[index + 1:]:
            meet = first.left - MIN_SAME_TIER_GAP < second.right and second.left - MIN_SAME_TIER_GAP < first.right
            if meet and abs(first.y - second.y) < MIN_CLEARANCE:
                found.append(f'platforms {first.index} and {second.index} are too close')
    return found


def check_ladders(result: GeneratedMap) -> list[str]:
    layout, found = result.layout, []
    for link in result.links:
        ladder, upper, lower = layout.ladders[link.ladder], layout.platforms[link.upper], layout.platforms[link.lower]
        for platform in (upper, lower):
            if not platform.left + LADDER_EDGE_MARGIN <= ladder.x <= platform.right - LADDER_EDGE_MARGIN:
                found.append(f'ladder {link.ladder} is not on platform {platform.index}')
        if result.tiers[link.upper] - result.tiers[link.lower] != 1:
            found.append(f'ladder {link.ladder} does not join neighbouring tiers')
        if abs(ladder.x - PORTAL_X) < LADDER_PORTAL_CLEAR or abs(ladder.x - result.east_portal_x) < LADDER_PORTAL_CLEAR:
            found.append(f'ladder {link.ladder} stands in a portal')
        for platform in layout.platforms:
            crosses = ladder.top < platform.y < ladder.bottom and platform.left - ROPE_WIDTH_CLEAR <= ladder.x <= platform.right + ROPE_WIDTH_CLEAR
            if crosses:
                found.append(f'ladder {link.ladder} passes through platform {platform.index}')
    for index, first in enumerate(layout.ladders):
        for second_index, second in enumerate(layout.ladders[index + 1:], start=index + 1):
            shares_height = first.top < second.bottom and second.top < first.bottom
            if shares_height and abs(first.x - second.x) < LADDER_SPACING:
                found.append(f'ladders {index} and {second_index} lie on each other')
    return found


def reachable_platforms(result: GeneratedMap) -> set[int]:
    """Everything a player can walk to from the spawn on the ground, over the ladders in either direction."""
    neighbours: dict[int, set[int]] = {index: set() for index in result.tiers}
    for link in result.links:
        neighbours[link.upper].add(link.lower)
        neighbours[link.lower].add(link.upper)
    seen, queue = {0}, deque([0])
    while queue:
        for nxt in neighbours[queue.popleft()] - seen:
            seen.add(nxt)
            queue.append(nxt)
    return seen


def check_reachability(result: GeneratedMap) -> list[str]:
    unreached = set(result.tiers) - reachable_platforms(result)
    return [f'platform {index} cannot be reached from the spawn' for index in sorted(unreached)]


def check_spawn_and_spots(result: GeneratedMap) -> list[str]:
    layout, found = result.layout, []
    portals = (PORTAL_X, result.east_portal_x)
    if not all(layout.ground.left < x < layout.ground.right for x in portals):
        found.append('a portal is off the ground')
    for spot in layout.spots:
        platform = layout.platforms[spot.platform]
        if spot.y != platform.y or not platform.left < spot.x < platform.right:
            found.append(f'a monster spot at x={spot.x} is off platform {platform.index}')
        if spot.platform == 0 and any(abs(spot.x - x) < PORTAL_MARGIN for x in portals):
            found.append(f'a monster spot at x={spot.x} stands at a portal')
        if near_a_ladder(layout, spot):
            found.append(f'a monster spot at x={spot.x} blocks a ladder')
    return found


CHECKS = (check_shape, check_tiles, check_spacing, check_ladders, check_reachability, check_spawn_and_spots)


def problems(result: GeneratedMap) -> list[str]:
    return [message for check in CHECKS for message in check(result)]


# --- reading and drawing a map -------------------------------------------------------------------------------------------------------

def describe(result: GeneratedMap) -> str:
    lines = [f'seed {result.spec.seed}: {result.layers} layers, {len(result.parts)} parts, width {result.layout.width}, {len(result.layout.platforms)} platforms, '
             f'{len(result.layout.ladders)} ladders, {len(result.layout.spots)} monster spots']
    for part in result.parts:
        tiers = sorted(part.template.tiers)
        lines.append(f'  part {part.number} {part.template.key} ({part.template.label}) covers tiers {tiers}, {"mirrored" if part.mirrored else "as drawn"}, shift {part.shift:+d}')
    if result.spec.theme:
        counts = {}
        for piece in result.decor:
            counts[piece.asset.name] = counts.get(piece.asset.name, 0) + 1
        lines.append(f'  theme {result.spec.theme}: {len(result.decor)} decorations {dict(sorted(counts.items()))}')
        lines.extend(f'  MISSING {name}' for name in result.missing_decor)
    for link in result.links:
        lines.append(f'  ladder {link.ladder}: {result.platform_name(link.lower)} -> {result.platform_name(link.upper)} at x={result.layout.ladders[link.ladder].x}')
    return '\n'.join(lines)


def signature(result: GeneratedMap) -> tuple:
    """What makes two maps different in structure (not in monsters or decoration)."""
    parts = tuple((part.template.key, part.mirrored, part.shift) for part in result.parts)
    return result.layers, parts, tuple(ladder.x for ladder in result.layout.ladders)


PART_COLOURS = ((255, 235, 200), (210, 235, 255), (220, 255, 215), (245, 220, 250))
SCALE = 0.4


def label_font() -> ImageFont.ImageFont:
    try:
        return ImageFont.truetype('C:/Windows/Fonts/msyh.ttc', 14)
    except OSError:
        return ImageFont.load_default()


def small_font() -> ImageFont.ImageFont:
    try:
        return ImageFont.truetype('C:/Windows/Fonts/msyh.ttc', 10)
    except OSError:
        return ImageFont.load_default()


def draw_debug(result: GeneratedMap, target: Path) -> None:
    layout = result.layout
    top, bottom = GROUND_Y - VIEW_ABOVE, GROUND_Y + VIEW_BELOW
    image = Image.new('RGB', (round(layout.width * SCALE) + 20, round((bottom - top) * SCALE) + 50), (235, 245, 255))
    pen, font = ImageDraw.Draw(image), label_font()
    place = lambda x, y: (10 + x * SCALE, 40 + (y - top) * SCALE)   # noqa: E731
    for part in result.parts:
        pen.rectangle((*place(part.left, top), *place(part.right, bottom)), fill=PART_COLOURS[part.number - 1], outline=(120, 120, 120))
        pen.text((place(part.left, top)[0] + 4, 42), f'part {part.number}: {part.template.key} {part.template.label}', fill=(0, 0, 0), font=font)
    for platform in layout.platforms:
        thickness = bottom - platform.y if platform.index == 0 else 86
        pen.rectangle((*place(platform.left, platform.y), *place(platform.right, platform.y + thickness)), fill=(250, 250, 255), outline=(60, 90, 160))
        pen.text((place(platform.left, platform.y)[0] + 2, place(platform.left, platform.y)[1] - 15), f'{result.platform_name(platform.index)} T{result.tiers[platform.index]}',
                 fill=(40, 60, 140), font=font)
    for link in result.links:
        ladder = layout.ladders[link.ladder]
        pen.line((*place(ladder.x, ladder.top), *place(ladder.x, ladder.bottom)), fill=(150, 90, 30), width=3)
        pen.text((place(ladder.x, ladder.top)[0] + 4, place(ladder.x, (ladder.top + ladder.bottom) // 2)[1]), f'L{link.ladder}', fill=(110, 60, 10), font=font)
    for piece in result.decor:
        box_left, box_top, box_right, box_bottom = piece.box
        pen.rectangle((*place(box_left, box_top), *place(box_right, box_bottom)), outline=(30, 130, 60))
        pen.text((place(box_left, box_top)[0] + 1, place(box_left, box_top)[1]), piece.asset.label or f'{piece.asset.l0}:{piece.asset.l2}', fill=(20, 100, 40), font=small_font())
    for spot in layout.spots:
        x, y = place(spot.x, spot.y)
        pen.ellipse((x - 3, y - 7, x + 3, y - 1), fill=(200, 40, 40))
    for x in layout.boss_x:
        pen.rectangle((*place(x - 20, GROUND_Y - 120), *place(x + 20, GROUND_Y)), outline=(120, 0, 160), width=2)
    spawn_x, east_x = place(PORTAL_X, GROUND_Y)[0], place(result.east_portal_x, GROUND_Y)[0]
    ground_y = place(0, GROUND_Y)[1]
    pen.polygon([(spawn_x, ground_y - 22), (spawn_x - 7, ground_y - 4), (spawn_x + 7, ground_y - 4)], fill=(0, 160, 60))
    pen.polygon([(east_x, ground_y - 22), (east_x - 7, ground_y - 4), (east_x + 7, ground_y - 4)], fill=(0, 100, 200))
    pen.text((12, 4), f'seed {result.spec.seed}  layers {result.layers}  parts {len(result.parts)}  theme {result.spec.theme or "-"}   green = spawn, blue = exit, red = monsters, purple = Boss', fill=(0, 0, 0), font=font)
    image.save(target)


def decorate_from_game_data(result: GeneratedMap) -> None:
    """The scenery of the map's theme from the live GameData (imported here: map_themes and map_decoration import this module)."""
    import build_fire_temple_gameplay as story
    import map_decoration
    import map_themes
    from patch_tsuchikage_model import fields
    root = fields(story.amf.Parser((story.LIVE / 'dat/GameData.dat').read_bytes()).value())
    assets, missing = map_themes.load_assets(root, map_themes.THEMES[result.spec.theme])
    map_decoration.decorate(result, assets, missing)
    found = map_decoration.decor_problems(result)
    if found:
        raise ValueError(f'seed {result.spec.seed}: {found}')


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--seeds', type=int, nargs='+', required=True)
    parser.add_argument('--parts', type=int, choices=(3, 4))
    parser.add_argument('--layers', type=int, choices=(3, 4))
    parser.add_argument('--theme', choices=('fire', 'sand', 'snow'))
    parser.add_argument('--debug', type=Path)
    arguments = parser.parse_args()
    for seed in arguments.seeds:
        result = generate(RandomMapSpec(seed, arguments.parts, arguments.layers, arguments.theme))
        if arguments.theme:
            decorate_from_game_data(result)
        print(describe(result))
        if arguments.debug:
            arguments.debug.mkdir(parents=True, exist_ok=True)
            draw_debug(result, arguments.debug / f'seed{seed}.png')


if __name__ == '__main__':
    main()
