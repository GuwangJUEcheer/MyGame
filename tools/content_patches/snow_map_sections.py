"""The ground plans of the snow dungeon's maps: six kinds of section (each 960 px wide) that join end to end on one ground line, three to a map.

   1 双层台   two ledges, a low and a high one, each with its own ladder from the ground
   2 塔楼     a wide tower with a ladder on each side, and a side ledge
   3 长台带   one long platform on ladders at both ends, and a small high ledge above it on a third ladder
   4 长桥     a low bridge and a high bridge that overlap, ladders from the ground and between them
   5 战场     open ground with a ledge at each end (for dodging); the Bosses stand here
   6 冰窟     three overlapping alcove ledges: up by two ladders, down by a third

Every platform is a row of tiles (build_snow_tiles.py): `snap_width` makes a requested width one a row can have, a ledge's walkable line is `y`, and every ledge
can be climbed to by a ladder. A map is `assemble((1, 2, 5))`; monsters stand on `spots` (a platform, a place on it, and how far from there it may walk).

python snow_map_sections.py [--debug folder]     draws every map as a schematic (platforms, ladders, spots)
"""
from __future__ import annotations

import argparse
from dataclasses import dataclass, field
from pathlib import Path

from PIL import Image, ImageDraw

GROUND_Y = 1000
SECTION_WIDTH = 960
TILE = 120
CAP_SPAN = 140                  # a row of tiles has this much more than 120 per tile: half a cap each side (the foothold marks of the end caps)
WALL_DEPTH = 38                 # a ledge's end walls reach this far below its walking line
SPOT_STEP_GROUND, SPOT_STEP_LEDGE = 90, 80
SPOT_MARGIN = 70                # monsters keep this far from a platform's ends
PORTAL_MARGIN = 150             # no monster stands this close to a portal
LEFT_MARGIN = 60                # the ground reaches this far beyond the first section's left edge
VIEW_ABOVE, VIEW_BELOW = 650, 200


def snap_width(requested: int) -> tuple[int, int]:
    """(pieces between the caps, the width a row of that many pieces and two caps spans)."""
    pieces = max(0, round((requested - CAP_SPAN) / TILE) - 1)
    return pieces, TILE * (pieces + 1) + CAP_SPAN


@dataclass(frozen=True)
class Platform:
    index: int                  # 0 is the ground
    left: int                   # where its foothold starts
    right: int
    y: int                      # its walking line
    pieces: int                 # tiles between the caps

    @property
    def first_tile(self) -> int:
        return self.left + CAP_SPAN // 2

    @property
    def last_tile(self) -> int:
        return self.first_tile + TILE * (self.pieces + 1)


@dataclass(frozen=True)
class Ladder:
    x: int
    top: int                    # the upper platform's line
    bottom: int                 # the lower platform's line


@dataclass(frozen=True)
class Spot:
    platform: int
    x: int
    y: int
    left: int                   # the walk range, in map x
    right: int


@dataclass
class Layout:
    platforms: list[Platform] = field(default_factory=list)
    ladders: list[Ladder] = field(default_factory=list)
    spots: list[Spot] = field(default_factory=list)
    width: int = 0
    boss_x: list[int] = field(default_factory=list)       # where a Boss may stand on the ground: the middle of every section 5 and 6 and the like

    @property
    def ground(self) -> Platform:
        return self.platforms[0]

    @property
    def view(self) -> tuple[int, int, int, int]:
        """VRLeft, VRRight, VRTop, VRBottom."""
        return 0, self.width, GROUND_Y - VIEW_ABOVE, GROUND_Y + VIEW_BELOW


# kind -> ledges (left, right, height above the ground) and ladders (x, top ledge index or -1, bottom ledge index or -1 for the ground), in section coordinates
SECTIONS = {
    1: dict(ledges=((60, 400, 170), (520, 900, 340)), ladders=((110, 0, -1), (850, 1, -1))),
    2: dict(ledges=((300, 680, 270), (60, 260, 200)), ladders=((330, 0, -1), (650, 0, -1), (100, 1, -1))),
    3: dict(ledges=((100, 860, 220), (380, 580, 420)), ladders=((140, 0, -1), (820, 0, -1), (420, 1, 0))),
    4: dict(ledges=((40, 520, 180), (480, 920, 360)), ladders=((80, 0, -1), (500, 1, 0))),
    5: dict(ledges=((100, 260, 200), (700, 860, 200)), ladders=((130, 0, -1), (830, 1, -1))),
    6: dict(ledges=((60, 330, 150), (230, 560, 300), (620, 900, 150)), ladders=((90, 0, -1), (290, 1, 0), (860, 2, -1))),
}
ARENAS = (5,)


def spots_along(platform: Platform, step: int, avoid: tuple[int, ...] = ()) -> list[Spot]:
    start, end = platform.left + SPOT_MARGIN, platform.right - SPOT_MARGIN
    count = max(1, (end - start) // step + 1)
    xs = [start + round(index * (end - start) / max(1, count - 1)) for index in range(count)] if count > 1 else [(start + end) // 2]
    return [Spot(platform.index, x, platform.y, start, end) for x in xs if all(abs(x - blocked) >= PORTAL_MARGIN for blocked in avoid)]


def assemble(kinds: tuple[int, ...]) -> Layout:
    layout = Layout(width=LEFT_MARGIN * 2 + SECTION_WIDTH * len(kinds))
    ground_pieces, ground_width = snap_width(layout.width)
    layout.width = ground_width
    layout.platforms.append(Platform(0, 0, ground_width, GROUND_Y, ground_pieces))
    for position, kind in enumerate(kinds):
        origin = LEFT_MARGIN + position * SECTION_WIDTH
        plan = SECTIONS[kind]
        first = len(layout.platforms)
        for left, right, height in plan['ledges']:
            pieces, width = snap_width(right - left)
            start = origin + left + (right - left - width) // 2
            layout.platforms.append(Platform(len(layout.platforms), start, start + width, GROUND_Y - height, pieces))
        for x, top, bottom in plan['ladders']:
            upper = layout.platforms[first + top]
            lower = layout.platforms[first + bottom] if bottom >= 0 else layout.ground
            layout.ladders.append(Ladder(origin + x, upper.y, lower.y))
        if kind in ARENAS:
            layout.boss_x.append(origin + SECTION_WIDTH // 2)
    portals = (90, layout.width - 90)
    layout.spots.extend(spots_along(layout.ground, SPOT_STEP_GROUND, portals))
    for platform in layout.platforms[1:]:
        layout.spots.extend(spots_along(platform, SPOT_STEP_LEDGE))
    return layout


def draw(layout: Layout, target: Path, title: str) -> None:
    scale = 0.4
    top, bottom = GROUND_Y - VIEW_ABOVE, GROUND_Y + VIEW_BELOW
    image = Image.new('RGB', (round(layout.width * scale) + 20, round((bottom - top) * scale) + 30), (200, 225, 245))
    pen = ImageDraw.Draw(image)
    place = lambda x, y: (10 + x * scale, 20 + (y - top) * scale)   # noqa: E731
    for platform in layout.platforms:
        pen.rectangle((*place(platform.left, platform.y), *place(platform.right, platform.y + (bottom - platform.y if platform.index == 0 else 86))), fill=(230, 240, 250), outline=(60, 90, 160))
    for ladder in layout.ladders:
        pen.line((*place(ladder.x, ladder.top), *place(ladder.x, ladder.bottom)), fill=(150, 90, 30), width=3)
    for spot in layout.spots:
        x, y = place(spot.x, spot.y)
        pen.ellipse((x - 3, y - 7, x + 3, y - 1), fill=(200, 40, 40))
    for x in layout.boss_x:
        pen.rectangle((*place(x - 20, GROUND_Y - 120), *place(x + 20, GROUND_Y)), outline=(120, 0, 160))
    pen.text((12, 4), title, fill=(0, 0, 0))
    image.save(target)


MAP_PLANS = {'coast': (1, 2, 3), 'tunnel': (2, 4, 5), 'fortress': (6, 4, 5), 'icewall': (3, 6, 5)}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--debug', type=Path)
    arguments = parser.parse_args()
    for name, kinds in MAP_PLANS.items():
        layout = assemble(kinds)
        print(name, kinds, 'width', layout.width, 'platforms', len(layout.platforms), 'ladders', len(layout.ladders), 'spots', len(layout.spots))
        if arguments.debug:
            arguments.debug.mkdir(parents=True, exist_ok=True)
            draw(layout, arguments.debug / f'{name}.png', f'{name} {kinds}')


if __name__ == '__main__':
    main()
