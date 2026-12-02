"""The records of a snow-dungeon map made from its ground plan (snow_map_sections.Layout): footholds, tiles, ladders and ropes, monster spots and portals.

A platform is three footholds (its left wall, its top, its right wall, chained) and a row of tiles: the end caps, the top strip, and for a ledge the underside strip (for the
ground a filler of blocks down to the bottom of the map). A ladder is a ladderRope row plus the rope pictures (the game's own 'connect' rope 5) stacked along it.
"""
from __future__ import annotations

import build_fire_temple_gameplay as story
from patch_tsuchikage_model import fields, obj, put
from snow_map_sections import CAP_SPAN, GROUND_Y, TILE, WALL_DEPTH, Layout, Platform, Spot

TILE_SET = 'snowice'
TOP_HEIGHT, UNDER_HEIGHT = 61, 25
LINE_BELOW_TILE_TOP = 44            # a tile row's origin is this far below the walking line
GROUND_WALL_DEPTH = 300
PORTAL_RISE = 17
STRIP_VARIANTS, FILL_VARIANTS = 4, 5
ROPE_SET, ROPE_STYLE, ROPE_TOP_OFFSET, ROPE_STEP, ROPE_FIRST_STEP, ROPE_BOTTOM_OFFSET, ROPE_X_SHIFT = 'connect', '5', 9, 81, 78, 6, 3
LADDER_ABOVE_TOP, LADDER_ABOVE_BOTTOM = 5, 3


def top_foothold(platform: Platform) -> int:
    """The id of a platform's top segment (the one monsters and players stand on)."""
    return 3 * platform.index + 2


def footholds(layout: Layout):
    segments = {}
    for platform in layout.platforms:
        first = 3 * platform.index + 1
        depth = GROUND_WALL_DEPTH if platform.index == 0 else WALL_DEPTH
        segments[str(first)] = obj(x1=platform.left, x2=platform.left, y1=platform.y + depth, y2=platform.y, prev=0, next=first + 1)
        segments[str(first + 1)] = obj(x1=platform.left, x2=platform.right, y1=platform.y, y2=platform.y, prev=first, next=first + 2)
        segments[str(first + 2)] = obj(x1=platform.right, x2=platform.right, y1=platform.y, y2=platform.y + depth, prev=first + 1, next=0)
    return obj(**{'0': obj(**{'0': obj(**segments)})})


def tile_layer(layout: Layout):
    """The tiles of the map's first layer, as entries numbered from 1."""
    tiles = []

    def put_tile(piece: str, variant: int, x: int, y: int) -> None:
        tiles.append(obj(no=variant, u=piece, x=x, y=y, zM=0))

    bottom = layout.view[3]
    for platform in layout.platforms:
        row_y = platform.y + LINE_BELOW_TILE_TOP
        put_tile('edU', 0, platform.first_tile, row_y)
        for step in range(platform.pieces + 1):
            x = platform.first_tile + TILE * step
            put_tile('enH0', step % STRIP_VARIANTS, x, row_y)
            if platform.index:
                put_tile('enH1', step % STRIP_VARIANTS, x, row_y)
        put_tile('edU', 1, platform.last_tile, row_y)
        if platform.index:
            put_tile('edD', 0, platform.first_tile, row_y)
            put_tile('edD', 1, platform.last_tile, row_y)
        else:
            rows = range(row_y, bottom + TOP_HEIGHT, TOP_HEIGHT)
            for row, y in enumerate(rows):
                for step in range(platform.pieces + 2):
                    put_tile('bsc', (row + step) % FILL_VARIANTS, platform.first_tile + TILE * step, y)
    return obj(info=obj(tS=TILE_SET), obj=obj(), tile=obj(**{str(index): tile for index, tile in enumerate(tiles, start=1)}))


def ladders(layout: Layout):
    """(the ladderRope rows, the rope pictures of the second layer)."""
    rows, pictures = {}, []
    for index, ladder in enumerate(layout.ladders, start=1):
        top, bottom = ladder.top - LADDER_ABOVE_TOP, ladder.bottom - LADDER_ABOVE_BOTTOM
        rows[str(index)] = obj(l=0, uf=1, x=ladder.x, y1=top, y2=bottom, page=1)
        x = ladder.x - ROPE_X_SHIFT
        placed = [(top + ROPE_TOP_OFFSET, '0')]
        y = top + ROPE_TOP_OFFSET + ROPE_FIRST_STEP
        while y < bottom - 60:
            placed.append((y, '1'))
            y += ROPE_STEP
        placed.append((bottom - ROPE_BOTTOM_OFFSET, '2'))
        pictures.extend(obj(l0='rope', l1=ROPE_STYLE, l2=kind, oS=ROPE_SET, x=x, y=y, z=0, zM=0) for y, kind in placed)
    return obj(**rows), obj(info=obj(), obj=obj(**{str(index): picture for index, picture in enumerate(pictures)}), tile=obj())


def life_entry(template_entry, template_id: int, spot: Spot, foothold: int):
    entry = story.clone(template_entry)
    for field, value in dict(id=str(template_id), x=spot.x, y=spot.y, cy=spot.y, fh=foothold, mobTime=0,
                             rx0=spot.left - spot.x, rx1=spot.right - spot.x).items():
        put(entry, field, value)
    return entry


def portal_entry(template_entry, name: str, to_map: int, to_name: str, x: int):
    entry = story.clone(template_entry)
    for field, value in dict(pn=name, tm=to_map, tn=to_name, x=x, y=GROUND_Y - PORTAL_RISE).items():
        put(entry, field, value)
    return entry
