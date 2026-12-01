"""Look resources up by name, id, category or game object, and from a resource back to its owners."""
from __future__ import annotations

from collections import defaultdict
from fnmatch import fnmatchcase

OBJECT_TYPE_ALIASES = {
    "skill": "Skill", "mob": "Mob", "monster": "Mob", "equip": "ZhuangBei", "equipment": "ZhuangBei",
    "map": "Map", "pet": "Pet", "npc": "Npc",
}


def same_id(left: str, right: str) -> bool:
    """GameData ids are zero-padded strings ('01210441'); accept '1210441' too."""
    return (left.lstrip("0") or "0") == (right.lstrip("0") or "0")


def parse_object(spec: str) -> tuple[str, str]:
    """'skill:2001003' -> ('Skill', '2001003'); unknown prefixes are taken as GameData section names."""
    object_type, _, object_id = spec.partition(":")
    if not object_id:
        raise ValueError(f"expected <type>:<id> such as skill:2001003, got {spec!r}")
    return OBJECT_TYPE_ALIASES.get(object_type.lower(), object_type), object_id


class ResourceIndex:
    def __init__(self, rows: list[dict], links: list[dict]):
        self.rows = rows
        self.rows_by_base: dict[str, list[dict]] = defaultdict(list)
        for row in rows:
            self.rows_by_base[row["base_name"]].append(row)
        self.links = links
        self.links_by_swf: dict[str, list[dict]] = defaultdict(list)
        for link in links:
            self.links_by_swf[link["swf"]].append(link)

    def resources_of_object(self, object_type: str, object_id: str) -> list[dict]:
        found = []
        for link in self.links:
            if link["object_type"] == object_type and same_id(link["object_id"], object_id):
                files = self.rows_by_base.get(link["swf"], [])
                found.append({**link, "resolved": bool(files), "files": [row["path"] for row in files]})
        return found

    def owners_of(self, query: str) -> list[dict]:
        """Game objects that use the SWF named `query`, or any SWF whose name contains the numeric id `query`."""
        stem = query.removesuffix(".swf")
        if stem in self.rows_by_base or stem in self.links_by_swf:
            names = {stem}
        elif query.isdigit():
            names = {row["base_name"] for row in self.rows if any(same_id(i, query) for i in row["numeric_ids"])}
        else:
            names = {row["base_name"] for row in self.rows if query.lower() in row["name"].lower()}
        return [link for name in sorted(names) for link in self.links_by_swf.get(name, [])]

    def find_rows(self, name: str) -> list[dict]:
        stem = name.removesuffix(".swf")
        return self.rows_by_base.get(stem) or [row for row in self.rows if row["name"] == stem]

    def select_rows(self, categories=(), names=(), ids=(), objects=(), text: str = "") -> list[dict]:
        """Rows matching ALL given filters; each filter accepts several values, any of which may match."""
        rows = self.rows
        if categories:
            rows = [r for r in rows if r["category"] in set(categories)]
        if names:
            rows = [r for r in rows if any(fnmatchcase(r["base_name"], n) or fnmatchcase(r["name"], n) for n in names)]
        if ids:
            rows = [r for r in rows if any(same_id(i, wanted) for i in r["numeric_ids"] for wanted in ids)]
        if objects:
            wanted_swfs = {link["swf"] for spec in objects for link in self.resources_of_object(*parse_object(spec))}
            rows = [r for r in rows if r["base_name"] in wanted_swfs]
        if text:
            rows = [r for r in rows if text.lower() in r["path"].lower()]
        return rows
