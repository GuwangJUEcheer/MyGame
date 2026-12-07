"""The seven movie dungeons (movie_expansion/): monsters, tile sets, map backgrounds, maps and copies, built from the table of movie_expansion/tools/movies.py and the pictures the
image model painted (movie_expansion/cache). 雪姬忍法帖 (copy 30001) is the model for all of it and is not touched.

  copies   30002-30008 (幻之地底遗迹, 魍魉篇, 羁绊, 火之意志的继承者, 失落之塔, 血狱, 忍者之路); Etc.FuBen_Hide rows of type 104 like the snow dungeon's
  maps     117010000 ... 123040000: four per movie, three sections each (snow_map_sections.assemble), 48-53 monster places per map, a tile set and four background layers of their own
  monsters 3-5 kinds, 1-3 elites, a final Boss and a hidden Boss per movie; ids 1_000_120.. and 2_100_230.. (movie 5's were added first by lost-tower-v1 and are rebuilt here, smaller)
  frames   stand 4, move 4, attack1 6, hit1 2, die1 6 for a monster (7 painted per action, the most telling ones kept); a Boss has attack2 as well. The sheets are painted facing right and
           flipped, as the game's monsters face left. Every monster takes part in the random elite affixes (the source record's `bianyi`), Bosses do not.
  swfs     written by movie_expansion/tools/swf_writer.py (no Flex compiler)
  config   tools/movie_dungeons.json: what the server needs (entrance maps, chances, Bosses, theme drops)

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import colorsys
import functools
import hashlib
import json
import statistics
import sys
from dataclasses import dataclass
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
GAME = HERE.parents[1]
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent / "balance_design"))
sys.path.insert(0, str(GAME / "movie_expansion" / "tools"))
import add_nine_tails_chaos as bundles          # noqa: E402
import add_snow_movie_dungeon as snow           # noqa: E402
import build_candidate_design as design         # noqa: E402
import build_fire_temple_gameplay as story      # noqa: E402
import build_iwagakure_art as art               # noqa: E402
import build_snow_map as maps                   # noqa: E402
import build_snow_tiles as tiles                # noqa: E402
import movies as M                              # noqa: E402
import prepare_snow_movie_layers as prep        # noqa: E402
import round2_model as ratings                  # noqa: E402
import slice_sheet                              # noqa: E402
import snow_map_sections as sections            # noqa: E402
import swf_writer                               # noqa: E402
from patch_tsuchikage_model import fields, obj, put, unpack  # noqa: E402

LIVE = story.LIVE
MARKER = "movie-expansion-v1"
CACHE = GAME / "movie_expansion" / "cache"
BOSS_SHARE_OF_SERVER = 0.8                       # the server cuts every non-elite Boss to this share of its authored values (fake_flash_server.BOSS_STAT_PERCENT)
FIRST_COPY_ID, FIRST_MAP_ID, MAP_STEP = 30_002, 117_010_000, 10_000
MOB_ID_START, BOSS_ID_START = 1_000_120, 2_100_230
TEMPLATE_MAP = snow.TEMPLATE_MAP
CLIP_FRAMES = {"stand": 4, "move": 4, "attack1": 6, "hit1": 2, "die1": 6}
BOSS_CLIP_FRAMES = {"stand": 4, "move": 5, "attack1": 5, "attack2": 5, "hit1": 2, "die1": 6}
DELAYS = {"stand": (200, 160, 200, 160), "move": (110, 90, 110, 90, 110, 90), "attack1": (140, 110, 90, 100, 110, 120), "attack2": (130, 130, 150, 150, 140, 120),
          "hit1": (150, 150), "die1": (120, 120, 150, 180, 220, 600)}
SHEETS = {"mob": (7, 5, slice_sheet.ACTIONS), "boss": (6, 6, slice_sheet.BOSS_ACTIONS)}
THEME_ITEMS = {                                    # item, min, max, chance per 10000: the dungeon's own material (mob / boss), see the review notes
    1: {"mob": [(16_000_016, 1, 2, 800), (16_000_034, 1, 1, 300)], "boss": [(15_029_001, 2, 4, 6_000), (15_028_002, 1, 1, 1_500), (16_000_016, 20, 40, 10_000)]},
    2: {"mob": [(15_012_003, 1, 1, 200)], "boss": [(15_012_008, 1, 2, 5_000), (15_012_003, 3, 5, 10_000), (15_009_005, 1, 1, 2_500)]},
    3: {"mob": [(16_000_012, 1, 2, 500)], "boss": [(16_000_012, 5, 10, 10_000), (15_010_004, 1, 1, 5_000), (11_010_091, 1, 1, 3_000)]},
    4: {"mob": [(16_000_037, 1, 2, 500)], "boss": [(16_000_037, 10, 20, 10_000), (16_000_062, 3, 6, 8_000), (11_010_100, 1, 1, 2_000)]},
    5: {"mob": [(16_000_016, 1, 2, 600)], "boss": [(16_000_062, 3, 5, 8_000), (15_029_001, 2, 3, 6_000), (11_010_100, 1, 1, 1_500)]},
    6: {"mob": [(16_000_016, 1, 2, 500)], "boss": [(11_010_014, 1, 1, 4_000), (11_010_002, 1, 1, 2_500), (11_010_101, 1, 1, 2_500)]},
    7: {"mob": [(16_000_062, 1, 1, 300)], "boss": [(11_010_091, 1, 2, 6_000), (11_010_100, 1, 1, 4_000), (15_029_001, 3, 5, 8_000), (16_000_062, 5, 8, 10_000)]},
}
HIDDEN_CHANCE_PER_10K, EXIT_SECONDS, PORTAL_SECONDS = 3_000, 60, 60


def required_level(movie: M.MovieSpec) -> int:
    """Nobody is asked for more than the level of the maps the entrance is on (and no map asks for level 150 any more, test_map_levels): 25 below the monsters' first level, at least 100."""
    return max(100, movie.levels[0] - 25)


# --- ids ------------------------------------------------------------------------------------------------

def allocate_ids() -> dict[tuple[int, str], int]:
    """(movie index, figure name) -> template id: monsters from 1_000_120, Bosses from 2_100_230, in the table's order (movie 5 first keeps the ids it already has)."""
    ids, mob, boss = {}, MOB_ID_START, BOSS_ID_START
    for movie in sorted(M.MOVIES, key=lambda m: m.index != 5):        # movie 5 first: its eight ids are the ones already in the game
        for figure in movie.figures:
            if figure.kind == "boss":
                ids[(movie.index, figure.name)], boss = boss, boss + 1
            else:
                ids[(movie.index, figure.name)], mob = mob, mob + 1
    return ids


# --- the pictures ---------------------------------------------------------------------------------------

def cached(name: str) -> Path:
    return next(CACHE.glob(f"{name}-*.png"))


def tinted(picture: Image.Image, colour: tuple[int, int, int], strength: float) -> Image.Image:
    """Move the figure's hue towards `colour`, keeping its light and dark: a recolour, not a paint-over."""
    array = np.asarray(picture).astype(np.float32) / 255
    hue, saturation, _ = colorsys.rgb_to_hsv(*(c / 255 for c in colour))
    flat = array[..., :3]
    value = flat.max(axis=2)
    own = np.where(value > 0, (value - flat.min(axis=2)) / np.maximum(value, 1e-6), 0)
    goal = np.maximum(own, saturation * 0.7).clip(0, 1)
    sector = (hue * 6) % 6
    chroma = value * goal
    x = chroma * (1 - np.abs(sector % 2 - 1))
    base = value - chroma
    palette = [(chroma, x, 0 * x), (x, chroma, 0 * x), (0 * x, chroma, x), (0 * x, x, chroma), (x, 0 * x, chroma), (chroma, 0 * x, x)][int(sector) % 6]
    target = np.stack([palette[0] + base, palette[1] + base, palette[2] + base], axis=-1)
    mixed = flat * (1 - strength) + target * strength
    return Image.fromarray((np.dstack([np.clip(mixed, 0, 1), array[..., 3]]) * 255).astype(np.uint8), "RGBA")


@functools.lru_cache(maxsize=None)
def sliced(sheet_key: str, kind: str, height: int) -> dict[str, tuple[Image.Image, tuple[int, int]]]:
    columns, rows, actions = SHEETS[kind]
    return slice_sheet.poses_of_sheet(cached(sheet_key), columns, rows, height, actions)


def poses_of(movie: M.MovieSpec, figure: M.FigureSpec) -> dict[str, tuple[Image.Image, tuple[int, int]]]:
    sheet = next(s for s in movie.sheets if s.key == figure.sheet)
    poses = sliced(sheet.key, sheet.kind, sheet.height)
    result = {}
    for name, (picture, _) in poses.items():
        if figure.tint:
            picture = tinted(picture, figure.tint, figure.tint_strength)
        if figure.scale != 1.0:
            picture = picture.resize((max(1, round(picture.width * figure.scale)), max(1, round(picture.height * figure.scale))), Image.Resampling.LANCZOS)
        result[name] = (picture, (slice_sheet.foot_x(picture), picture.height))
    return result


# --- the monsters ---------------------------------------------------------------------------------------

@functools.lru_cache(maxsize=None)
def neighbours(catalog, level: int, boss: bool) -> list:
    found = []
    for map_id in catalog.map_ids:
        for spawn in catalog.get_map(map_id).monsters:
            definition = catalog.get_monster_definition(spawn.template_id)
            if definition and definition.boss == boss and abs(definition.level - level) <= 35 and not definition.name.startswith("【精英】"):
                found.append(definition)
    return found


def stats_of(figure: M.FigureSpec, catalog) -> dict:
    """A mob follows the monster curve of its level, a Boss its rating (taken back up by the server's 80% cut): the designed value is what the player meets."""
    close = neighbours(catalog, figure.level, figure.kind == "boss")
    experience = round(statistics.median(d.experience for d in close)) if close else 1_000
    evasion = round(statistics.median(d.evasion for d in close)) if close else 1_000
    if figure.kind == "boss":
        attack, defence, hp = (round(v / BOSS_SHARE_OF_SERVER) for v in ratings.interpolate(ratings.RATING_INDEX[figure.boss_rating]))
        return dict(maxHP=hp, atk=attack, exp=round(experience * (1.5 if figure.hidden else 1.0)), eva=evasion, boss=1, firstAttack=1, speed=figure.speed, level=figure.level, **{"def": defence})
    attack, defence, hp = design.monster_curve(figure.level)
    return dict(maxHP=round(hp * figure.hp_factor), atk=round(attack * figure.attack_factor), exp=experience * (4 if figure.kind == "elite" else 1), eva=evasion, boss=0,
                firstAttack=1, speed=figure.speed, level=figure.level, **{"def": round(defence * figure.defence_factor)})


def dress(record, movie: M.MovieSpec, figure: M.FigureSpec, template_id: int) -> dict[str, bytes]:
    poses = poses_of(movie, figure)
    total = {name.rsplit("_", 1)[0]: 0 for name in poses}
    for name in poses:
        total[name.rsplit("_", 1)[0]] += 1
    pictures = {name: picture for name, (picture, _) in poses.items()}
    counts = BOSS_CLIP_FRAMES if figure.kind == "boss" else CLIP_FRAMES
    bundle, made = f"Mob_{template_id}", {}
    clips = dict(counts)
    clips.setdefault("attack2", counts["attack1"])
    for animation, count in clips.items():
        action = animation if animation in total else "attack1"
        picks = [round(i * (total[action] - 1) / max(1, count - 1)) for i in range(count)]
        delays = DELAYS[animation] if len(DELAYS[animation]) == count else tuple(DELAYS[animation][:count]) + (DELAYS[animation][-1],) * max(0, count - len(DELAYS[animation]))
        if animation not in fields(record):
            put(record, animation, story.clone(fields(record)["attack1"]))
        frames = snow.sized_frames(fields(record)[animation], delays)
        source = [(f"{action}_{index}", {"x": poses[f"{action}_{index}"][1][0], "y": poses[f"{action}_{index}"][1][1]}) for index in picks]
        rebuilt, new = bundles.rebuild_animation(fields(frames), animation, source, pictures, 1.0, bundle, len(made))
        put(record, animation, rebuilt)
        made.update(new)
    portrait_name = f"{bundle}_info_portrait"
    portrait = pictures["stand_0"].copy()
    portrait.thumbnail((60, 60), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (62, 62))
    canvas.alpha_composite(portrait, ((62 - portrait.width) // 2, 61 - portrait.height))
    put(fields(record)["info"], "portrait", obj(value=obj(swfName=portrait_name, className=portrait_name), origin=obj(x=31, y=31)))
    return {f"swf/Mob/{bundle}.swf": swf_writer.build_swf(made), f"swf/Mob/{portrait_name}.swf": swf_writer.build_swf({portrait_name: canvas})}


def add_monster(root, movie: M.MovieSpec, figure: M.FigureSpec, template_id: int, catalog) -> dict[str, bytes]:
    mobs = root["Mob"]
    if str(template_id) in fields(mobs) and movie.index != 5:
        raise ValueError(f"Monster id {template_id} already used")
    record = story.clone(unpack(fields(mobs)[str(snow.BOSS_SOURCE if figure.kind == "boss" else snow.MOB_SOURCE)]))
    info = fields(record)["info"]
    for key, value in stats_of(figure, catalog).items():
        put(info, key, value)
    if figure.kind == "boss":
        put(info, "bianyi", obj())                   # a Boss does not take the random affixes; an ordinary monster and an elite keep the source record's
    rows = {"0": obj(stance="attack1", skill=snow.BASIC_HIT, skillRate=snow.BASIC_RATE, level=1, attackAfter=600)}
    for index, skill_id in enumerate(figure.jutsu, start=1):
        rows[str(index)] = obj(stance="attack2" if figure.kind == "boss" and index > 1 else "attack1", skill=skill_id,
                               skillRate=snow.JUTSU_RATE_BOSS if figure.kind == "boss" else snow.JUTSU_RATE_MOB, level=figure.level, attackAfter=700)
    put(info, "skill", obj(**rows))
    swfs = dress(record, movie, figure, template_id)
    put(mobs, str(template_id), story.pack(record))
    return swfs


# --- tile set and map layers ----------------------------------------------------------------------------

def stage_art(movie: M.MovieSpec) -> Path:
    """Copy this movie's tile textures and map layers out of the cache into the folder layout the snow builders read; the skies are drawn here."""
    folder = GAME / "movie_expansion" / movie.key / "art"
    (folder / "tiles").mkdir(parents=True, exist_ok=True)
    (folder / "layers").mkdir(exist_ok=True)
    for kind in ("top", "under", "fill"):
        Image.open(cached(f"{movie.key}_tile_{kind}")).save(folder / "tiles" / f"{kind}.png")
    for number, game_map in enumerate(movie.maps, start=1):
        for layer in ("far", "mid", "near"):
            Image.open(cached(f"{movie.key}_map{number}_{layer}")).save(folder / "layers" / f"map{number}-{layer}.png")
        top, bottom = (np.array(colour, dtype=np.float32) for colour in game_map.sky)
        gradient = np.linspace(0, 1, 512)[:, None, None] * (bottom - top) + top
        noise = np.random.default_rng(number).normal(0, 1.5, (512, 64, 1))
        Image.fromarray(np.clip(np.broadcast_to(gradient, (512, 64, 3)) + noise, 0, 255).astype(np.uint8), "RGB").save(folder / "layers" / f"map{number}-sky.png")
    return folder


def back_layers(root, stem: str, map_name: str, game_map, layout) -> dict[str, bytes]:
    """The four layers of a map's background: their Back swfs, the Back record and the map's own `back` entries (as the snow dungeon makes them)."""
    _, _, view_top, view_bottom = layout.view
    swfs, records, entries = {}, {}, {}
    for number, layer in enumerate(snow.LAYER_ORDER):
        picture = prep.ready(map_name, layer)
        if layer == "sky":
            picture = picture.resize((picture.width, view_bottom - view_top + snow.SKY_OVER), Image.Resampling.LANCZOS)
        name = f"Back_{stem}_back_{number}"
        swfs[f"swf/Back/{name}.swf"] = art.single_swf(picture, name, opaque=layer == "sky")
        half_height = picture.height // 2
        records[str(number)] = obj(z=0, value=obj(swfName=name, className=name), origin=obj(x=picture.width // 2, y=half_height))
        bottom = view_bottom if snow.LAYER_BOTTOM[layer] is None else sections.GROUND_Y + snow.LAYER_BOTTOM[layer]
        entries[str(number)] = obj(a=255, cx=0, rx=snow.LAYER_PARALLAX[layer], type=1, cy=0, ry=0, bS=stem, no=number, y=bottom - view_bottom - half_height, front=0, x=0, f=0)
    put(root["Back"], stem, story.pack(obj(back=obj(**records))))
    put(game_map, "back", obj(**entries))
    return swfs


def lay_out(spec: M.MapSpec, template_ids: dict[str, int], layout, game_map, required_level: int, return_map: int) -> None:
    info = fields(game_map)["info"]
    left, right, top, bottom = layout.view
    for field, value in dict(VRLeft=left, VRRight=right, VRTop=top, VRBottom=bottom, reqLevel=required_level, returnMap=return_map, hideMinimap=1).items():
        put(info, field, value)
    put(game_map, "foothold", maps.footholds(layout))
    rows, ropes = maps.ladders(layout)
    put(game_map, "ladderRope", rows)
    put(game_map, "0", maps.tile_layer(layout))
    put(game_map, "1", ropes)
    for layer in "234567":
        put(game_map, layer, obj(info=obj(), obj=obj(), tile=obj()))
    mob_entry = next(entry for entry in fields(fields(game_map)["life"]).values() if fields(entry).get("type") == "m")
    ground = layout.ground
    ground_floor = maps.top_foothold(ground)
    boss_places = [(template_ids[name], snow.section_middle(layout, section)) for name, section in spec.bosses]
    entries = [maps.life_entry(mob_entry, boss, sections.Spot(ground.index, x, ground.y, x - snow.BOSS_WALK, x + snow.BOSS_WALK), ground_floor) for boss, x in boss_places]
    free = [spot for spot in layout.spots if all(not (spot.platform == ground.index and abs(spot.x - x) < snow.BOSS_CLEARANCE) for _, x in boss_places)]
    pool = [template_ids[name] for name in spec.mobs]
    for index, spot in enumerate(free):
        entries.append(maps.life_entry(mob_entry, pool[index % len(pool)], spot, maps.top_foothold(layout.platforms[spot.platform])))
    fields(game_map)["life"].dynamic[:] = [(str(index), entry) for index, entry in enumerate(entries)]


def map_id_of(movie: M.MovieSpec, number: int) -> int:
    return FIRST_MAP_ID + (movie.index - 1) * 1_000_000 + (number - 1) * MAP_STEP


def add_movie_maps(root, movie: M.MovieSpec, template_ids: dict[str, int]) -> dict[str, bytes]:
    folder = stage_art(movie)
    prep.ART = tiles.ART = folder
    tile_set = f"mv{movie.index}"
    tiles.TILE_SET = maps.TILE_SET = tile_set
    maps_root, swfs, built = root["Map1"], {}, {}
    return_map = movie.trigger_maps[0]
    for number, spec in enumerate(movie.maps, start=1):
        map_id = map_id_of(movie, number)
        if str(map_id) in fields(maps_root):
            raise ValueError(f"Map id {map_id} already used")
        layout = sections.assemble(spec.plan)
        game_map = story.clone(unpack(fields(maps_root)[str(TEMPLATE_MAP)]))
        swfs.update(back_layers(root, f"mv{movie.index}m{number}", f"map{number}", game_map, layout))
        lay_out(spec, template_ids, layout, game_map, required_level(movie), return_map)
        built[map_id] = (game_map, layout)
    ids = list(built)
    for position, map_id in enumerate(ids):
        game_map, layout = built[map_id]
        template = next(iter(fields(fields(game_map)["portal"]).values()))
        entries = {"0": maps.portal_entry(template, "west00", return_map if position == 0 else ids[position - 1], "sp" if position == 0 else "east00", 90)}
        if position + 1 < len(ids):
            entries["1"] = maps.portal_entry(template, "east00", ids[position + 1], "west00", layout.width - 90)
        put(game_map, "portal", obj(**entries))
        put(maps_root, str(map_id), story.pack(game_map))
    story.add_names(root, "Map", {map_id: dict(mapName=movie.maps[position].name) for position, map_id in enumerate(ids)})
    if tile_set in fields(root["Tile"]):
        raise ValueError("Tile set already used")
    put(root["Tile"], tile_set, story.pack(tiles.tile_record(root)))
    swfs[f"swf/Tile/Tile_{tile_set}.swf"] = tiles.swf()
    return swfs


def add_copy(root, movie: M.MovieSpec) -> int:
    copy_id = FIRST_COPY_ID + movie.index - 1
    etc = root["Etc"]
    table = unpack(fields(etc)["FuBen_Hide"])
    if str(copy_id) in fields(table):
        raise ValueError(f"Copy id {copy_id} already used")
    strings = obj(beginCopyMessage=f"穿过{movie.maps[0].name}，一路打到{movie.maps[-1].name}，击败最后的首领！", finishCopyMessage=f"恭喜通关{movie.name}！")
    put(table, str(copy_id), obj(name=movie.name, desc="", prizeDesc="", reqLevel=str(required_level(movie)), teamType="2", enter=obj(free=0, freeVip=0, needItemId=0), prize=obj(), stars=3.5,
                                 maps=obj(**{str(i): obj(mapid=float(map_id_of(movie, i + 1)), isFinishMap=int(i == len(movie.maps) - 1)) for i in range(len(movie.maps))}),
                                 type=104, returnMap=movie.trigger_maps[0], string=strings, id=copy_id))
    put(etc, "FuBen_Hide", story.pack(table))
    return copy_id


# --- assembling -----------------------------------------------------------------------------------------

def dungeon_row(movie: M.MovieSpec, ids: dict[tuple[int, str], int]) -> dict:
    final = next(f for f in movie.figures if f.final)
    hidden = next((f for f in movie.figures if f.hidden), None)
    return {"name": movie.name, "portalMaps": list(movie.trigger_maps), "chancePer10k": movie.chance_per_10k, "portalSeconds": PORTAL_SECONDS, "exitSeconds": EXIT_SECONDS,
            "finalBossId": ids[(movie.index, final.name)], "hiddenBossId": ids[(movie.index, hidden.name)] if hidden else 0, "hiddenChancePer10k": movie.hidden_chance_per_10k,
            "announcement": movie.theme, "themeItems": {kind: [list(row) for row in rows] for kind, rows in THEME_ITEMS[movie.index].items()}}


def patch(raw: bytes, manifest: dict, only: tuple[int, ...] = ()):
    import fake_flash_server as game
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    bundles.compile_swf = lambda bundle, pictures: swf_writer.build_swf(pictures)      # the Flex compiler is gone; the writer makes the same kind of file
    node = story.amf.Parser(raw).value()
    root = fields(node)
    catalog, ids = game.GAME_DATA_CATALOG, allocate_ids()
    swfs, dungeons = {}, {}
    for movie in (m for m in M.MOVIES if not only or m.index in only):
        template_ids = {figure.name: ids[(movie.index, figure.name)] for figure in movie.figures}
        for figure in movie.figures:
            swfs.update(add_monster(root, movie, figure, template_ids[figure.name], catalog))
        story.add_names(root, "Mob", {template_id: dict(name=name) for name, template_id in template_ids.items()})
        swfs.update(add_movie_maps(root, movie, template_ids))
        dungeons[add_copy(root, movie)] = dungeon_row(movie, ids)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, swfs, dungeons


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--only", type=int, nargs="*", default=(), help="build only these movies (a trial run; never with --apply)")
    arguments = parser.parse_args()
    apply = arguments.apply
    if apply and arguments.only:
        raise SystemExit("--only is for trial runs")
    raw = (LIVE / "dat/GameData.dat").read_bytes()
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, swfs, dungeons = patch(raw, json.loads(manifest_path.read_text(encoding="utf-8")), tuple(arguments.only))
    print("sha256", manifest["runtimeGameDataSha256"], len(swfs), "swfs", round(sum(map(len, swfs.values())) / 1e6, 1), "MB")
    if not apply:
        print("validated; use --apply to write")
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (GAME / "tools" / "movie_dungeons.json").write_text(json.dumps(dungeons, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
