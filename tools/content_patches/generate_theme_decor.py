"""Paints the missing scenery of a theme in the game's own chibi (Q-version) style and cuts it into pictures (BytePlus ModelArk, Seedream 5.5, through movie_expansion/tools/seedream.py:
every call is priced, budgeted and cached).

The style reference is a sheet of the game's own pieces (the muye trees and bushes, shazhiguo cactus and dead tree). Each sheet is 4 x 2 props on a flat green screen; the green is keyed out, every
prop is cut from its cell and scaled to the height class its kind has in the game's own scenery. The cut pictures go to movie_expansion/theme_decor/<theme>/<group>_<n>.png (tracked: they are
the source of the Obj swf that install_theme_decor.py writes).

python generate_theme_decor.py snow|mv1..mv7 [--dry-run]     paints and cuts the scenery of the snow country or of one movie dungeon
"""
from __future__ import annotations

import argparse
import sys
from collections import deque
from dataclasses import dataclass
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

HERE = Path(__file__).resolve().parent
GAME = HERE.parents[1]
sys.path.insert(0, str(GAME / 'movie_expansion' / 'tools'))
sys.path.insert(0, str(HERE))
import build_fire_temple_gameplay as story  # noqa: E402
import build_iwagakure_art as art  # noqa: E402
import seedream  # noqa: E402
import slice_sheet  # noqa: E402
from patch_tsuchikage_model import fields, unpack  # noqa: E402

OUTPUT = GAME / 'movie_expansion' / 'theme_decor'
SHEET_SIZE = (2048, 1024)
COLUMNS, ROWS = 4, 2
STYLE = ("Hand-painted 2D side-scrolling game scenery in the exact style of the reference picture: the chibi (Q-version) cartoon look of a Naruto online game, smooth glossy gradient shading, "
         "thin soft darker outline, saturated colours, cute rounded proportions, seen from the side with no perspective, the bottom of every prop flat so it can stand on the ground. "
         "No characters, no text, no watermark, no ground, no shadow under the props. ")
GREEN = ("Paint the props as 8 separate pictures in a grid of 4 columns and 2 rows, each prop fully inside its own cell with wide empty margins, on a plain, flat, pure bright-green screen "
         "background with no green anywhere in the props themselves. ")
REFERENCE_PIECES = (('muye', '2'), ('muye', '3'), ('muye', '6'), ('shazhiguo', '10'), ('shazhiguo', '2'), ('muye', '7'))


@dataclass(frozen=True)
class Prop:
    name: str
    group: str                  # the Obj l1 the picture is filed under
    height: int                 # the height class in the game's own scenery (px)
    prompt: str


SNOW_PROPS = (
    Prop('pine_big', 'plant', 250, "a tall fir tree whose dark-green layered branches are heavily laden with thick white snow"),
    Prop('pine_mid', 'plant', 190, "a medium fir tree with green layered branches carrying snow on every tier"),
    Prop('pine_small', 'plant', 120, "a small young fir tree dusted with snow"),
    Prop('pine_bent', 'plant', 210, "a slender pine tree with a slightly bent trunk and snow-laden needle clusters"),
    Prop('shrub_frost_a', 'plant', 90, "a round shrub of bare brown twigs coated in glittering frost and ice crystals"),
    Prop('shrub_frost_b', 'plant', 80, "a low bush with a few pale-blue frosted leaves and frozen red berries under thin ice"),
    Prop('grass_drift_a', 'plant', 70, "a clump of dry yellow-brown dead grass sticking out of a small snow drift"),
    Prop('grass_drift_b', 'plant', 60, "a few tall dry reeds with snow-capped tips next to a little heap of snow"),
    Prop('icicles_a', 'ice', 110, "a cluster of three tall, pointed, translucent pale-blue icicles standing upright on a small base of ice"),
    Prop('icicles_b', 'ice', 80, "a pair of short sharp ice spikes growing from a snow-covered stone"),
    Prop('ice_crystal', 'ice', 100, "a large glowing blue ice crystal formation with faceted points"),
    Prop('snow_mound_a', 'ice', 55, "a smooth round mound of fresh white snow with a soft blue shadow side"),
    Prop('snow_mound_b', 'ice', 45, "a long low snow drift with a wavy top"),
    Prop('snow_rock_a', 'ice', 80, "a grey boulder with a thick cap of snow on top"),
    Prop('snow_rock_b', 'ice', 60, "two small grey stones half buried in snow"),
    Prop('frozen_stump', 'ice', 75, "a tree stump with a snow cap and a few small icicles hanging from its edge"),
)


def movie_props(*cells: tuple[str, int, str]) -> tuple[Prop, ...]:
    """The eight small pieces that dress one movie dungeon: (name, height, what it is); all of group 'prop'."""
    return tuple(Prop(name, 'prop', height, prompt) for name, height, prompt in cells)


MOVIE_PROPS = {
    'mv1': movie_props(('crystal_small', 70, "a small cluster of glowing blue crystals growing from a chunk of sandstone"), ('pillar_stub', 110, "a broken carved sandstone pillar stump with glowing blue veins"),
                       ('grass_rubble', 55, "a dry grass tuft growing between small sandstone rubble stones"), ('crystal_pair', 90, "two tall pointed glowing blue crystal shards leaning together"),
                       ('block_pile', 65, "a small pile of carved sandstone blocks with faint blue glyphs"), ('mine_cart', 80, "a small old wooden mine cart filled with glowing blue ore"),
                       ('crystal_lantern', 100, "a short stone lantern holding a glowing blue crystal"), ('clay_urn', 75, "an ancient cracked clay urn with a carved pattern")),
    'mv2': movie_props(('cairn', 70, "a small stack of dark weathered stones, a cairn"), ('bone_pile', 50, "a small pile of weathered pale bones, cartoon style and not gory"),
                       ('dead_branch', 100, "a twisted dead black branch standing upright"), ('seal_slab', 60, "a cracked dark stone slab with a glowing violet seal glyph"),
                       ('statue_head', 90, "a broken grey stone statue soldier head resting on a stone base"), ('tendril_roots', 85, "a few thin black tendril roots sprouting from the ground"),
                       ('violet_crystal', 95, "a glowing violet crystal growing out of dark rock"), ('violet_lantern', 105, "a dark stone lantern with a violet flame")),
    'mv3': movie_props(('rope_coil', 45, "a neat coil of thick rope"), ('rail_section', 75, "a short section of steel railing with rivets"),
                       ('steam_vent', 90, "a steel pipe with a small valve and a puff of white steam"), ('cloud_puff', 60, "a small fluffy white cloud puff"),
                       ('crate_stack', 85, "a small stack of riveted steel supply crates"), ('glass_tube', 100, "a broken glass tube with glowing purple liquid on a steel base"),
                       ('cable_bundle', 50, "a bundle of thick black cables with a purple glowing connector"), ('radar_dish', 110, "a small steel radar dish on a short stand")),
    'mv4': movie_props(('rusty_barrel', 80, "a rusted oil barrel with a red stripe"), ('grass_tuft', 50, "a dry yellow grass tuft growing through gravel"),
                       ('rubble_pile', 55, "a pile of grey concrete rubble and gravel"), ('candle_bones', 60, "a small cluster of red candles melted on a stone"),
                       ('small_cage', 95, "a small rusty iron animal cage"), ('pipe_valve', 90, "a bent rusty pipe with a round valve wheel"),
                       ('wood_crates', 85, "a small stack of old wooden crates"), ('seal_stone', 100, "a standing grey stone with red sealing paper strips and a red glowing line")),
    'mv5': movie_props(('sand_mound', 45, "a smooth low mound of golden sand"), ('broken_pots', 65, "two broken clay pottery jars lying on sand"),
                       ('desert_shrub', 70, "a dry desert shrub with thorny branches"), ('bronze_gear', 80, "a large bronze gear half buried in sand with a faint cyan glow"),
                       ('sandstone_pile', 60, "a small pile of sun-baked sandstone blocks with bronze trim"), ('cyan_crystal', 95, "a glowing cyan crystal shard in a sandstone base"),
                       ('puppet_parts', 70, "a few wooden puppet arm and hand parts with bronze joints"), ('bronze_brazier', 105, "a bronze brazier with a cyan flame")),
    'mv6': movie_props(('iron_barrel', 80, "a dented black iron barrel with bands"), ('barbed_wire', 55, "a coil of barbed wire on the ground"),
                       ('cell_door', 110, "a broken piece of an iron-barred prison door"), ('chain_pile', 45, "a heap of heavy iron chains"),
                       ('bone_heap', 55, "a small heap of bone-white bones, cartoon style and not gory"), ('red_crack_stone', 70, "a cracked dark stone with glowing red cracks"),
                       ('iron_lantern', 100, "a black iron hanging-style lantern standing on a post with red light"), ('stake_fence', 85, "a short run of sharpened wooden stakes tied together")),
    'mv7': movie_props(('mirror_shards', 80, "a cluster of sharp mirror shards standing up from the ground reflecting orange light"), ('leaf_pile', 45, "a pile of orange fallen leaves"),
                       ('roof_tiles', 55, "a small pile of broken curved roof tiles"), ('orange_mushrooms', 65, "a few glowing orange mushrooms"),
                       ('twisted_root', 95, "a small twisted dark root arching up from the ground"), ('stone_lantern', 105, "a stone lantern with an orange flame"),
                       ('glow_stone', 70, "a cracked dark mirror-polished stone with orange glow in the cracks"), ('broken_sign', 90, "a broken wooden village signpost leaning over")),
}
THEME_PROPS = {'snow': SNOW_PROPS, **MOVIE_PROPS}


def reference_sheet() -> Path:
    """The game's own pieces side by side: the model's picture of what this style looks like. Built once and kept, so the requests (cached by their inputs) stay the same."""
    target = OUTPUT / 'style-reference.png'
    if target.exists():
        return target
    root = fields(story.amf.Parser((story.LIVE / 'dat/GameData.dat').read_bytes()).value())
    acc = fields(unpack(fields(root['Obj'])['acc']))
    sheet, x = Image.new('RGB', (1800, 420), (0, 200, 0)), 10
    for l0, l2 in REFERENCE_PIECES:
        value = fields(fields(fields(fields(fields(acc[l0])['nature'])[l2])['0'])['value'])
        piece = art.live_art(value['swfName'])[value['className']].convert('RGBA')
        piece.thumbnail((290, 400), Image.Resampling.LANCZOS)
        sheet.paste(piece, (x, 410 - piece.height), piece)
        x += piece.width + 20
    target.parent.mkdir(parents=True, exist_ok=True)
    sheet.crop((0, 0, x, 420)).save(target)
    return target


def sheet_prompt(props: tuple[Prop, ...]) -> str:
    listing = ' '.join(f'Cell {index}: {prop.prompt}.' for index, prop in enumerate(props, start=1))
    return f'{STYLE}{GREEN}Left to right, top row first: {listing}'


def paint(theme: str, props: tuple[Prop, ...], reference: Path) -> list[Path]:
    sheets = []
    for number, start in enumerate(range(0, len(props), COLUMNS * ROWS)):
        chunk = props[start:start + COLUMNS * ROWS]
        sheets.append(seedream.generate(f'{theme}_decor_{number}', sheet_prompt(chunk), SHEET_SIZE, [reference]))
    return sheets


def main_parts(keyed: Image.Image) -> Image.Image:
    """Keep the prop and the pieces that belong to it (a drift beside a reed), drop specks and stray fragments: parts of at least a sixth of the biggest one's area stay."""
    solid = np.asarray(keyed.getchannel('A')) > 40
    joined = np.asarray(Image.fromarray(solid.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(15))) > 0
    labels = np.zeros(joined.shape, dtype=np.int32)
    areas = [0]
    for start in zip(*np.nonzero(joined)):
        if labels[start]:
            continue
        areas.append(0)
        labels[start] = len(areas) - 1
        queue = deque([start])
        while queue:
            y, x = queue.popleft()
            areas[-1] += 1
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < joined.shape[0] and 0 <= nx < joined.shape[1] and joined[ny, nx] and not labels[ny, nx]:
                    labels[ny, nx] = labels[y, x]
                    queue.append((ny, nx))
    keep = [index for index, area in enumerate(areas) if index and area >= max(areas) / 6]
    result = np.asarray(keyed).copy()
    result[..., 3] = np.where(np.isin(labels, keep), result[..., 3], 0)
    return Image.fromarray(result, 'RGBA')


def cut(sheet: Path, props: tuple[Prop, ...], folder: Path) -> list[Path]:
    """Key out the green, take each prop from its cell, trim to its picture and scale to its height class."""
    image = Image.open(sheet).convert('RGB')
    cell_width, cell_height = image.width // COLUMNS, image.height // ROWS
    written = []
    for index, prop in enumerate(props):
        column, row = index % COLUMNS, index // COLUMNS
        cell = image.crop((column * cell_width, row * cell_height, (column + 1) * cell_width, (row + 1) * cell_height))
        keyed = main_parts(slice_sheet.key_green(cell))
        box = keyed.getchannel('A').point(lambda value: 255 if value > 40 else 0).getbbox()
        if box is None:
            raise ValueError(f'{prop.name}: nothing in its cell')
        piece = keyed.crop(box)
        scale = prop.height / piece.height
        piece = piece.resize((max(1, round(piece.width * scale)), prop.height), Image.Resampling.LANCZOS)
        target = folder / f'{prop.group}_{prop.name}.png'
        piece.save(target)
        written.append(target)
    return written


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('theme', choices=sorted(THEME_PROPS))
    parser.add_argument('--dry-run', action='store_true', help='print the prompt and the price, call nothing')
    arguments = parser.parse_args()
    props = THEME_PROPS[arguments.theme]
    if arguments.dry_run:
        for start in range(0, len(props), COLUMNS * ROWS):
            print(sheet_prompt(props[start:start + COLUMNS * ROWS]), '\nprice', seedream.estimate(*SHEET_SIZE, 1))
        return
    folder = OUTPUT / arguments.theme
    folder.mkdir(parents=True, exist_ok=True)
    sheets = paint(arguments.theme, props, reference_sheet())
    for number, sheet in enumerate(sheets):
        written = cut(sheet, props[number * COLUMNS * ROWS:(number + 1) * COLUMNS * ROWS], folder)
        print(sheet, '->', [path.name for path in written])


if __name__ == '__main__':
    main()
