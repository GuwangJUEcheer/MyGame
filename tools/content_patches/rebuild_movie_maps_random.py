"""Rebuilds the 28 maps of the seven movie dungeons (4 per movie, ids as add_movie_expansion.map_id_of) from the random map generator, in place.

What a map keeps: its id, name, level and way back, the chain of portals (targets and names), its background layers, its tile set mv<n>, the minimap record, seats/reactors/items, and the
monsters and Bosses it held (the same templates: the Bosses stand in the generated open arenas in their old order, the ordinary monsters take the spots in turn). What is new: the ground
(4 parts, 3 or 4 layers, from a fixed seed per map), the ladders, the footholds, the tile rows, the monster spots and a few small props of the movie's own scenery (install_theme_decor.py).

python rebuild_movie_maps_random.py [--debug folder] [--apply]     validates and reads back by default; --apply writes the live files (stop the server first, a backup must exist)
"""
from __future__ import annotations

import argparse
import hashlib
import json
import random
import sys
from dataclasses import dataclass
from pathlib import Path

HERE = Path(__file__).resolve().parent
GAME = HERE.parents[1]
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(GAME / 'movie_expansion' / 'tools'))
import add_random_maps as writer  # noqa: E402
import build_fire_temple_gameplay as story  # noqa: E402
import build_snow_map as maps  # noqa: E402
import install_theme_decor  # noqa: E402
import map_decoration  # noqa: E402
import map_themes  # noqa: E402
import random_map_generator as generator  # noqa: E402
import snow_map_sections as sections  # noqa: E402
from patch_tsuchikage_model import fields, obj, put, unpack  # noqa: E402

LIVE = story.LIVE
MARKER = 'movie-maps-random-v1'
FIRST_MAP_ID, MOVIE_STEP, MAP_STEP = 117_010_000, 1_000_000, 10_000
MOVIES, MAPS_PER_MOVIE = 7, 4
PARTS = 4                                   # four parts keep the number of monster spots near what the old three-section maps had
PROPS_PER_MAP = (6, 10)
FIRST_BOSS_TEMPLATE = 2_000_000             # templates from here up are Bosses, as thicken_new_maps counts them


@dataclass(frozen=True)
class MoviePlan:
    movie: int
    number: int                              # 1-4 within the movie

    @property
    def map_id(self) -> int:
        return FIRST_MAP_ID + (self.movie - 1) * MOVIE_STEP + (self.number - 1) * MAP_STEP

    @property
    def theme(self) -> str:
        return f'mv{self.movie}'

    @property
    def seed(self) -> int:
        return 700 + self.movie * 10 + self.number


def all_plans() -> list[MoviePlan]:
    return [MoviePlan(movie, number) for movie in range(1, MOVIES + 1) for number in range(1, MAPS_PER_MOVIE + 1)]


def monsters_of(record) -> tuple[list[int], list[int], object, object]:
    """(Boss templates in order, ordinary templates in order of first appearance, a Boss entry, an ordinary entry) of an existing map."""
    bosses, mobs, boss_entry, mob_entry = [], [], None, None
    for entry in fields(fields(record)['life']).values():
        template = int(fields(entry)['id'])
        if template >= FIRST_BOSS_TEMPLATE:
            bosses.append(template)
            boss_entry = boss_entry or entry
        else:
            if template not in mobs:
                mobs.append(template)
            mob_entry = mob_entry or entry
    return bosses, mobs, boss_entry, mob_entry


def make_spec(plan: MoviePlan, boss_count: int) -> generator.RandomMapSpec:
    rng = random.Random(f'movie-map:{plan.seed}')
    return generator.RandomMapSpec(plan.seed, parts=PARTS, layers=rng.choice((3, 4)), theme=plan.theme, arenas=max(1, boss_count))


def build_generated(root, plan: MoviePlan, boss_count: int) -> generator.GeneratedMap:
    result = generator.generate(make_spec(plan, boss_count))
    assets, missing = map_themes.load_assets(root, map_themes.THEMES[plan.theme])
    count = random.Random(f'movie-props:{plan.seed}').randint(*PROPS_PER_MOVIE_RANGE)
    map_decoration.decorate(result, assets, missing, count)
    problems = generator.problems(result) + map_decoration.decor_problems(result)
    if problems:
        raise ValueError(f'map {plan.map_id}: {problems}')
    return result


PROPS_PER_MOVIE_RANGE = PROPS_PER_MAP


def rebuild(old_record, result: generator.GeneratedMap, plan: MoviePlan):
    """The new record: the old one with its ground, monsters and portal places replaced."""
    record = story.clone(old_record)
    layout, info = result.layout, fields(fields(record)['info'])
    bosses, mobs, boss_entry, mob_entry = monsters_of(old_record)
    left, right, top, bottom = layout.view
    for field, value in dict(VRLeft=left, VRRight=right, VRTop=top, VRBottom=bottom).items():
        put(fields(record)['info'], field, value)
    put(record, 'foothold', maps.footholds(layout))
    rows, ropes = maps.ladders(layout)
    put(record, 'ladderRope', rows)
    maps.TILE_SET = f'mv{plan.movie}'
    tile_layer = maps.tile_layer(layout)
    put(tile_layer, 'obj', writer.decoration_objects(result))
    put(record, '0', tile_layer)
    put(record, '1', ropes)
    for layer in '234567':
        put(record, layer, obj(info=obj(), obj=obj(), tile=obj()))
    ground, floor = layout.ground, maps.top_foothold(layout.ground)
    entries = [maps.life_entry(boss_entry, template, sections.Spot(ground.index, x, ground.y, x - writer.BOSS_WALK, x + writer.BOSS_WALK), floor)
               for template, x in zip(bosses, layout.boss_x)]
    free = [spot for spot in layout.spots if all(not (spot.platform == ground.index and abs(spot.x - x) < writer.BOSS_CLEARANCE) for x in layout.boss_x)]
    entries.extend(maps.life_entry(mob_entry, mobs[index % len(mobs)], spot, maps.top_foothold(layout.platforms[spot.platform])) for index, spot in enumerate(free))
    fields(record)['life'].dynamic[:] = [(str(index), entry) for index, entry in enumerate(entries)]
    old_portals = {fields(entry)['pn']: fields(entry) for entry in fields(fields(old_record)['portal']).values()}
    template = next(iter(fields(fields(record)['portal']).values()))
    ends = {'west00': generator.PORTAL_X, 'east00': layout.width - generator.PORTAL_X}
    kept = [maps.portal_entry(template, name, old_portals[name]['tm'], old_portals[name]['tn'], x) for name, x in ends.items() if name in old_portals]
    put(record, 'portal', obj(**{str(index): entry for index, entry in enumerate(kept)}))
    return record


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already rebuilt')
    swfs = {}
    for movie in range(1, MOVIES + 1):
        raw, manifest, added = install_theme_decor.patch(raw, manifest, map_themes.THEMES[f'mv{movie}'])
        swfs.update(added)
    node = story.amf.Parser(raw).value()
    root = fields(node)
    maps_root, generated, plans = root['Map1'], {}, all_plans()
    old = {plan.map_id: unpack(fields(maps_root)[str(plan.map_id)]) for plan in plans}
    for plan in plans:
        generated[plan.map_id] = build_generated(root, plan, len(monsters_of(old[plan.map_id])[0]))
    for plan in plans:
        put(maps_root, str(plan.map_id), story.pack(rebuild(old[plan.map_id], generated[plan.map_id], plan)))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swfs, generated, old


def kept_problems(data: bytes, plans: list[MoviePlan], old: dict) -> list[str]:
    """What must not change: ids, names, portal targets, Bosses and monster kinds, background, tile set, level and way back."""
    root, found = fields(story.amf.Parser(data).value()), []
    for plan in plans:
        before, after = fields(old[plan.map_id]), fields(unpack(fields(root['Map1'])[str(plan.map_id)]))
        old_boss, old_mobs, _, _ = monsters_of(old[plan.map_id])
        new_boss, new_mobs, _, _ = monsters_of(unpack(fields(root['Map1'])[str(plan.map_id)]))
        if (old_boss, set(old_mobs)) != (new_boss, set(new_mobs)):
            found.append(f'{plan.map_id}: Bosses or monster kinds changed')
        portals = lambda record: {fields(e)['pn']: (fields(e)['tm'], fields(e)['tn']) for e in fields(record['portal']).values()}  # noqa: E731
        if portals(before) != portals(after):
            found.append(f'{plan.map_id}: portal targets changed')
        for key in ('reqLevel', 'returnMap', 'hideMinimap'):
            if fields(before['info'])[key] != fields(after['info'])[key]:
                found.append(f'{plan.map_id}: {key} changed')
        if story.amf.write(before['back']) != story.amf.write(after['back']):
            found.append(f'{plan.map_id}: background changed')
    return found


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--debug', type=Path)
    parser.add_argument('--apply', action='store_true')
    arguments = parser.parse_args()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs, generated, old = patch((LIVE / 'dat/GameData.dat').read_bytes(), json.loads(manifest_path.read_text(encoding='utf-8')))
    plans = all_plans()
    problems = writer.read_back_problems(data, [writer.RandomMapPlan(plan.map_id, '', generated[plan.map_id].spec) for plan in plans], generated) + kept_problems(data, plans, old)
    signatures = {generator.signature(result) for result in generated.values()}
    for plan in plans:
        result = generated[plan.map_id]
        print(f'map {plan.map_id} movie {plan.movie}-{plan.number} seed {plan.seed}: {result.layers} layers, {len(result.parts)} parts '
              f'[{", ".join(part.template.key for part in result.parts)}], {len(result.decor)} props, {len(result.layout.spots)} monster spots, {len(result.layout.boss_x)} arenas')
        if arguments.debug:
            arguments.debug.mkdir(parents=True, exist_ok=True)
            generator.draw_debug(result, arguments.debug / f'{plan.map_id}_mv{plan.movie}-{plan.number}.png')
    print(f'{len(signatures)} different structures in {len(plans)} maps; sha256 {manifest["runtimeGameDataSha256"]}, {len(swfs)} new swfs; problems:', problems or 'none')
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
