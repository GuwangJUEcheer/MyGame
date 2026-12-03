"""What the game's own data gives a generated person: an outfit that exists as art, skills of its level, a map to hunt in, and the in-memory character built from it.

Equipment is only a look: the worn items are never put in a bag, so they add no strength; the strength of a simulated player is the attribute budget of its level and
nothing else. An outfit is only made of items of the person's job, within its level, whose art file exists.
"""
from __future__ import annotations

import random
from dataclasses import dataclass
from pathlib import Path
from typing import Any

from simulated_player_generator import SimulatedPerson

# the item id's category (id // 10000) -> the equipment slot it is worn in, for the slots that show on the body
LOOK_SLOT_OF_CATEGORY = {101: -1, 102: -2, 103: -3, 104: -4, 106: -6, 107: -7}   # weapon, gloves, clothes, headband, shoes, hat
ALWAYS_WORN = (-1, -3)                       # a weapon and clothes; the other pieces are worn by chance
OTHER_PIECE_CHANCE = 0.6
BEST_OF = 3                                  # the piece is one of the best this many that the level allows
MAX_SKILLS = 4
MIN_HUNTING_MONSTERS = 5
WEALTH_MICE = (4_100_000, 4_100_019)          # the players' prize: simulated players neither fight them nor count them as monsters to hunt
TOWN_MAP_ID = 100_000_000                     # the maps a player can walk to from here through portals are the open world; copies, towers and event grounds are not


@dataclass(frozen=True)
class Wardrobe:
    """The lists the game's data makes (built once from a GameDataCatalog and the art folder)."""

    pieces: dict[tuple[int, int], tuple[tuple[int, int], ...]]     # (job, slot) -> (required level, item id), lowest level first
    skills: tuple[tuple[int, int], ...]                           # (required level, skill id) of plain attack skills that have art
    hunting_maps: tuple[tuple[float, int, int], ...]              # (average monster level, map id, level the map asks for)

    @classmethod
    def from_game_data(cls, catalog: Any, swf_folder: Path) -> "Wardrobe":
        return cls(_pieces(catalog, swf_folder), _skills(catalog, swf_folder), _hunting_maps(catalog))

    def outfit(self, rng: random.Random, person: SimulatedPerson) -> tuple[tuple[int, int], ...]:
        """(slot, item id) of what the person wears; the same person always gets the same outfit from the same rng."""
        worn = []
        for slot in sorted(set(LOOK_SLOT_OF_CATEGORY.values()), reverse=True):
            fitting = [item for level, item in self.pieces.get((person.job, slot), ()) if level <= person.level]
            if not fitting or (slot not in ALWAYS_WORN and rng.random() > OTHER_PIECE_CHANCE):
                continue
            worn.append((slot, rng.choice(fitting[-BEST_OF:])))
        return tuple(worn)

    def skills_for(self, rng: random.Random, person: SimulatedPerson) -> tuple[int, ...]:
        """Plain attack skills its level has reached: a few more as it grows."""
        usable = [skill for level, skill in self.skills if level <= person.level]
        count = min(len(usable), 1 + person.level // 25, MAX_SKILLS)
        return tuple(sorted(rng.sample(usable, count)))

    def hunting_map_for(self, rng: random.Random, person: SimulatedPerson, spread: int = 3) -> int:
        """A map whose monsters are about the person's level (one of the `spread` closest)."""
        open_to_it = [entry for entry in self.hunting_maps if entry[2] <= person.level]
        ordered = sorted(open_to_it, key=lambda entry: abs(entry[0] - person.level))
        return rng.choice(ordered[:spread])[1] if ordered else 0


def _pieces(catalog: Any, swf_folder: Path) -> dict[tuple[int, int], tuple[tuple[int, int], ...]]:
    found: dict[tuple[int, int], list[tuple[int, int]]] = {}
    for key, raw in catalog.raw_item_sections.get("ZhuangBei", {}).items():
        item_id = int(key)
        slot = LOOK_SLOT_OF_CATEGORY.get(item_id // 10_000)
        info = catalog._decode_section(raw).get("info", {})
        if slot is None or not (swf_folder / "ZhuangBei" / f"ZhuangBei_{item_id:08d}_info.swf").is_file():
            continue
        found.setdefault((int(info.get("reqJob", 0)), slot), []).append((int(info.get("reqLevel", 0)), item_id))
    return {key: tuple(sorted(items)) for key, items in found.items()}


def _skills(catalog: Any, swf_folder: Path) -> tuple[tuple[int, int], ...]:
    rows = []
    for skill_id in catalog.skill_names:
        definition = catalog.get_skill_definition(skill_id)
        plain = (
            definition is not None and definition.effect_type == "attack" and definition.book_item_id > 0 and definition.required_skill_id == 0
            and not (definition.required_mai or definition.required_xielunyan or definition.required_family_contribution)
        )
        if plain and (swf_folder / "Skill" / f"Skill_000_skill_{skill_id:07d}.swf").is_file():
            rows.append((definition.required_level, skill_id))
    return tuple(sorted(rows))


def _open_world(catalog: Any) -> set[int]:
    """Every map reachable from the town by walking through portals."""
    seen, todo = {TOWN_MAP_ID}, [TOWN_MAP_ID]
    while todo:
        current = catalog.get_map(todo.pop())
        for portal in (current.portals.values() if current is not None else ()):
            if portal.target_map_id not in seen and catalog.get_map(portal.target_map_id) is not None:
                seen.add(portal.target_map_id)
                todo.append(portal.target_map_id)
    return seen


def _hunting_maps(catalog: Any) -> tuple[tuple[float, int, int], ...]:
    rows = []
    for map_id in sorted(_open_world(catalog)):
        levels = [
            definition.level
            for monster in (catalog.get_map(map_id).monsters if catalog.get_map(map_id) else ())
            if (definition := catalog.get_monster_definition(monster.template_id)) is not None and not definition.boss and not WEALTH_MICE[0] <= monster.template_id <= WEALTH_MICE[1]
        ]
        if len(levels) >= MIN_HUNTING_MONSTERS:
            rows.append((sum(levels) / len(levels), map_id, catalog.get_map(map_id).required_level))
    return tuple(rows)


def build_state(server: Any, person: SimulatedPerson, character_id: int, map_id: int, x: int, y: int, skills: tuple[int, ...]) -> Any:
    """A character in memory for the person: its level, attribute points, life and chakra, skills; no bag, no pets, no equipment."""
    state = server.SinglePlayerState.default()
    character = state.character
    character.character_id, character.name = character_id, person.name
    character.level, character.job, character.face, character.hair, character.skin_color = person.level, person.job, person.face, person.hair, person.skin_color
    character.gender = 1 if person.job in (200, 400) else 0
    character.max_hp = character.hp = person.max_hp
    character.max_mp = character.mp = person.max_mp
    for field_name, points in person.attribute_points.items():
        setattr(character, field_name, points)
    character.remaining_ap = 0
    character.map_id, character.x, character.y = map_id, x, y
    state.skills = {skill_id: server.SkillState(skill_id=skill_id, level=max(1, min(20, person.level // 8))) for skill_id in skills}
    state.inventory.clear()
    state.pets.clear()
    return state
