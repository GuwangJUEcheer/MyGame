"""Writes random maps (random_map_generator.py) into GameData: the records of build_snow_map.py (footholds, tile rows, ladders and ropes, monster places, portals) plus the theme's scenery
as objects of layer 0, on the tile set and background the snow dungeon already has. Nothing of an existing map is touched.

  python add_random_maps.py --theme snow --seeds 101 102 103 [--first-id 130010000] [--debug folder] [--apply]

Without --apply the maps are built, checked and read back from the new GameData, and a picture of each is written to --debug; --apply writes the live files (stop the server first, a backup
must exist). A theme whose scenery is painted but not installed (install_theme_decor.py) is installed in the same run. A map needs a way in: it has none here (no copy entry), it is reached by a GM warp.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from dataclasses import dataclass
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import build_fire_temple_gameplay as story  # noqa: E402
import build_snow_map as maps  # noqa: E402
import install_theme_decor  # noqa: E402
import map_decoration  # noqa: E402
import map_themes  # noqa: E402
import random_map_generator as generator  # noqa: E402
import snow_map_sections as sections  # noqa: E402
from patch_tsuchikage_model import fields, obj, put, unpack  # noqa: E402

LIVE = story.LIVE
FIRST_MAP_ID, MAP_STEP = 130_010_000, 10_000
TEMPLATE_MAP = 101_030_000                       # every new map starts from this record (seats, reactors, items ...), as the snow dungeon's maps do
RETURN_MAP = 104_010_000
REQUIRED_LEVEL = 40
BOSS_WALK = 260
BOSS_CLEARANCE = 130
SNOW_MOBS = (1_000_110, 1_000_111, 1_000_112, 1_000_113, 1_000_114, 1_000_115)
SNOW_BOSSES = (2_100_210, 2_100_211, 2_100_212, 2_100_213)
ASSETS_OF_THEME = {'snow': dict(tile_set='snowice', back_from_map=116_010_000, mobs=SNOW_MOBS, bosses=SNOW_BOSSES)}


@dataclass(frozen=True)
class RandomMapPlan:
    map_id: int
    name: str
    spec: generator.RandomMapSpec


def marker_of(plans: list[RandomMapPlan]) -> str:
    return f'random-maps-{plans[0].map_id}-{len(plans)}-v1'


def make_plans(theme: str, seeds: list[int], first_id: int) -> list[RandomMapPlan]:
    label = map_themes.THEMES[theme].label
    return [RandomMapPlan(first_id + index * MAP_STEP, f'{label}随机图{seed}', generator.RandomMapSpec(seed, theme=theme)) for index, seed in enumerate(seeds)]


def build_generated(root, plan: RandomMapPlan) -> generator.GeneratedMap:
    """The map of the plan's seed with its scenery from what GameData holds (or what is painted and will be installed in this run)."""
    result = generator.generate(plan.spec)
    assets, missing = map_themes.load_assets(root, map_themes.THEMES[plan.spec.theme])
    map_decoration.decorate(result, assets, missing)
    problems = generator.problems(result) + map_decoration.decor_problems(result)
    if problems:
        raise ValueError(f'seed {plan.spec.seed}: {problems}')
    return result


def decoration_objects(result: generator.GeneratedMap):
    return obj(**{str(index): obj(oS=piece.asset.set_name, l0=piece.asset.l0, l1=piece.asset.l1, l2=piece.asset.l2, x=piece.left, y=piece.top, z=0, zM=0)
                  for index, piece in enumerate(result.decor)})


def lay_out(game_map, result: generator.GeneratedMap, plan: RandomMapPlan, theme_assets: dict) -> None:
    layout = result.layout
    info = fields(game_map)['info']
    left, right, top, bottom = layout.view
    for field, value in dict(VRLeft=left, VRRight=right, VRTop=top, VRBottom=bottom, reqLevel=REQUIRED_LEVEL, returnMap=RETURN_MAP, hideMinimap=0).items():
        put(info, field, value)
    put(game_map, 'foothold', maps.footholds(layout))
    rows, ropes = maps.ladders(layout)
    put(game_map, 'ladderRope', rows)
    tile_layer = maps.tile_layer(layout)
    put(tile_layer, 'obj', decoration_objects(result))
    put(game_map, '0', tile_layer)
    put(game_map, '1', ropes)
    for layer in '234567':
        put(game_map, layer, obj(info=obj(), obj=obj(), tile=obj()))
    mob_entry = next(entry for entry in fields(fields(game_map)['life']).values() if fields(entry).get('type') == 'm')
    ground, floor = layout.ground, maps.top_foothold(layout.ground)
    boss = theme_assets['bosses'][plan.spec.seed % len(theme_assets['bosses'])]
    entries = [maps.life_entry(mob_entry, boss, sections.Spot(ground.index, x, ground.y, x - BOSS_WALK, x + BOSS_WALK), floor) for x in layout.boss_x]
    free = [spot for spot in layout.spots if all(not (spot.platform == ground.index and abs(spot.x - x) < BOSS_CLEARANCE) for x in layout.boss_x)]
    pool = theme_assets['mobs']
    for index, spot in enumerate(free):
        entries.append(maps.life_entry(mob_entry, pool[index % len(pool)], spot, maps.top_foothold(layout.platforms[spot.platform])))
    fields(game_map)['life'].dynamic[:] = [(str(index), entry) for index, entry in enumerate(entries)]
    template = next(iter(fields(fields(game_map)['portal']).values()))
    put(game_map, 'portal', obj(**{'0': maps.portal_entry(template, 'west00', RETURN_MAP, 'sp', generator.PORTAL_X),
                                   '1': maps.portal_entry(template, 'east00', RETURN_MAP, 'sp', layout.width - generator.PORTAL_X)}))


def build_map(root, plan: RandomMapPlan, result: generator.GeneratedMap):
    theme_assets = ASSETS_OF_THEME[plan.spec.theme]
    maps_root = root['Map1']
    game_map = story.clone(unpack(fields(maps_root)[str(TEMPLATE_MAP)]))
    source_back = fields(unpack(fields(maps_root)[str(theme_assets['back_from_map'])]))['back']
    put(game_map, 'back', story.clone(source_back))
    maps.TILE_SET = theme_assets['tile_set']
    lay_out(game_map, result, plan, theme_assets)
    return game_map


def patch(raw: bytes, manifest: dict, plans: list[RandomMapPlan]):
    marker = marker_of(plans)
    if marker in manifest.get('projectOverlays', ()):
        raise ValueError('Already added')
    swfs = {}
    theme = map_themes.THEMES[plans[0].spec.theme]
    if install_theme_decor.set_name(theme) not in fields(fields(story.amf.Parser(raw).value())['Obj']) and any(install_theme_decor.pieces_of(theme).values()):
        raw, manifest, swfs = install_theme_decor.patch(raw, manifest, theme)
    node = story.amf.Parser(raw).value()
    root = fields(node)
    maps_root, generated = root['Map1'], {}
    for plan in plans:
        if str(plan.map_id) in fields(maps_root):
            raise ValueError(f'Map id {plan.map_id} already used')
        generated[plan.map_id] = build_generated(root, plan)
    for plan in plans:
        put(maps_root, str(plan.map_id), story.pack(build_map(root, plan, generated[plan.map_id])))
    story.add_names(root, 'Map', {plan.map_id: dict(mapName=plan.name) for plan in plans})
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(marker)
    return data, result, swfs, generated


def read_back_problems(data: bytes, plans: list[RandomMapPlan], generated: dict) -> list[str]:
    """Reads the new GameData again and checks each written map against the layout it came from."""
    root = fields(story.amf.Parser(data).value())
    found = []
    for plan in plans:
        record = fields(unpack(fields(root['Map1'])[str(plan.map_id)]))
        layout = generated[plan.map_id].layout
        footholds = fields(fields(fields(record['foothold'])['0'])['0'])
        if len(footholds) != 3 * len(layout.platforms):
            found.append(f'{plan.map_id}: {len(footholds)} foothold segments for {len(layout.platforms)} platforms')
        for key, segment in footholds.items():
            for link in ('prev', 'next'):
                target = fields(segment)[link]
                if target and str(target) not in footholds:
                    found.append(f'{plan.map_id}: foothold {key} {link} {target} does not exist')
        if len(fields(record['ladderRope'])) != len(layout.ladders):
            found.append(f'{plan.map_id}: ladder rows do not match')
        for entry in fields(record['life']).values():
            if str(fields(entry)['fh']) not in footholds or str(fields(entry)['id']) not in fields(root['Mob']):
                found.append(f'{plan.map_id}: a monster place points at a missing foothold or monster')
        found.extend(f'{plan.map_id}: {message}' for message in decoration_reference_problems(root, record))
        if str(fields(fields(record['0'])['info'])['tS']) not in fields(root['Tile']):
            found.append(f'{plan.map_id}: tile set is missing')
        if not all(fields(entry)['bS'] in fields(root['Back']) for entry in fields(record['back']).values()):
            found.append(f'{plan.map_id}: a background set is missing')
    return found


def decoration_reference_problems(root, record) -> list[str]:
    found = []
    for entry in fields(fields(record['0'])['obj']).values():
        piece = fields(entry)
        groups = fields(unpack(fields(root['Obj'])[piece['oS']]))
        if piece['l1'] not in fields(groups.get(piece['l0'], obj())) or piece['l2'] not in fields(fields(groups[piece['l0']])[piece['l1']]):
            found.append(f'decoration {piece["oS"]}.{piece["l0"]}.{piece["l1"]}.{piece["l2"]} does not exist')
    return found


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--theme', choices=sorted(ASSETS_OF_THEME), required=True)
    parser.add_argument('--seeds', type=int, nargs='+', required=True)
    parser.add_argument('--first-id', type=int, default=FIRST_MAP_ID)
    parser.add_argument('--debug', type=Path)
    parser.add_argument('--apply', action='store_true')
    arguments = parser.parse_args()
    plans = make_plans(arguments.theme, arguments.seeds, arguments.first_id)
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs, generated = patch((LIVE / 'dat/GameData.dat').read_bytes(), json.loads(manifest_path.read_text(encoding='utf-8')), plans)
    problems = read_back_problems(data, plans, generated)
    for plan in plans:
        print(f'map {plan.map_id} {plan.name}\n{generator.describe(generated[plan.map_id])}')
        if arguments.debug:
            arguments.debug.mkdir(parents=True, exist_ok=True)
            generator.draw_debug(generated[plan.map_id], arguments.debug / f'{plan.map_id}_{arguments.theme}_seed{plan.spec.seed}.png')
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'new swfs; read-back problems:', problems or 'none')
    if problems:
        raise SystemExit(1)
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
