"""Link game objects (skills, monsters, equipment, maps ...) to the SWF resources they use.

Every link carries its evidence, so nothing is guessed:
  gamedata:swfName        the object's own GameData record names the SWF (icons, effects, frames ...)
  gamedata:Mob.info.link  a monster's `link` field is the id of its Mob_<link>.swf model
  gamedata:Map.back.bS    a map layer names a Back record, whose records name the background SWFs
  convention:Map_<id>     the map's own SWF, only emitted when that file exists
"""
from __future__ import annotations

import json
import re
from collections import defaultdict
from dataclasses import dataclass
from typing import Any, Callable, Iterator

from .config import PipelinePaths
from .gamedata import GameData, swf_references

NUMBERED_MAP_SECTION = re.compile(r"Map\d+")


@dataclass(frozen=True)
class GameObject:
    object_type: str
    object_id: str
    record: Any


@dataclass(frozen=True)
class Link:
    object_type: str
    object_id: str
    swf: str
    role: str
    evidence: str


LinkRule = Callable[[GameObject, "LinkContext"], Iterator[Link]]


@dataclass
class LinkContext:
    known_swf_names: set[str]
    back_swfs: dict[str, list[str]]  # Back record name -> SWFs it references


def iter_game_objects(game_data: GameData) -> Iterator[GameObject]:
    for section in game_data.section_names():
        object_type = "Map" if NUMBERED_MAP_SECTION.fullmatch(section) else section
        for key, record in game_data.records(section):
            if section == "Skill":  # a Skill record is a skill group; each skill inside is its own object
                for skill_id, skill in (record.get("skill") or {}).items():
                    yield GameObject("Skill", str(skill_id), skill)
            else:
                yield GameObject(object_type, key, record)


def role_of(path: str) -> str:
    """'effect.0.value' -> 'effect'; 'info.icon.value' -> 'info.icon'."""
    return ".".join(part for part in path.split(".") if not part.isdigit() and part != "value")


def explicit_references(obj: GameObject, context: LinkContext) -> Iterator[Link]:
    for path, swf, _ in swf_references(obj.record):
        yield Link(obj.object_type, obj.object_id, swf, role_of(path), "gamedata:swfName")


def monster_model(obj: GameObject, context: LinkContext) -> Iterator[Link]:
    link = obj.record.get("info", {}).get("link") if obj.object_type == "Mob" else None
    if link is not None:
        yield Link("Mob", obj.object_id, f"Mob_{link}", "model", "gamedata:Mob.info.link")


def map_own_file(obj: GameObject, context: LinkContext) -> Iterator[Link]:
    swf = f"Map_{obj.object_id}"
    if obj.object_type == "Map" and swf in context.known_swf_names:
        yield Link("Map", obj.object_id, swf, "map", "convention:Map_<id>")


def map_backgrounds(obj: GameObject, context: LinkContext) -> Iterator[Link]:
    if obj.object_type != "Map":
        return
    for layer in (obj.record.get("back") or {}).values():
        back_name = layer.get("bS") if isinstance(layer, dict) else None
        for swf in context.back_swfs.get(back_name, ()):
            yield Link("Map", obj.object_id, swf, f"back:{back_name}", "gamedata:Map.back.bS")


LINK_RULES: tuple[LinkRule, ...] = (explicit_references, monster_model, map_own_file, map_backgrounds)


def build_links(game_data: GameData, known_swf_names: set[str]) -> list[dict]:
    back_swfs = {
        key: sorted({swf for _, swf, _ in swf_references(record)})
        for key, record in game_data.records("Back")
    } if "Back" in game_data.root else {}
    context = LinkContext(known_swf_names, back_swfs)
    roles: dict[tuple, set[str]] = defaultdict(set)
    for obj in iter_game_objects(game_data):
        for rule in LINK_RULES:
            for link in rule(obj, context):
                roles[(link.object_type, link.object_id, link.swf, link.evidence)].add(link.role)
    return [
        {"object_type": t, "object_id": i, "swf": swf, "roles": sorted(r), "evidence": evidence}
        for (t, i, swf, evidence), r in sorted(roles.items())
    ]


def write_links(paths: PipelinePaths, links: list[dict]) -> None:
    paths.manifest_dir.mkdir(parents=True, exist_ok=True)
    paths.links_json.write_text(json.dumps(links, ensure_ascii=False, indent=0), encoding="utf-8")


def load_links(paths: PipelinePaths) -> list[dict]:
    return json.loads(paths.links_json.read_text(encoding="utf-8")) if paths.links_json.exists() else []
