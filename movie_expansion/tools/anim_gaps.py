"""The real action gaps of the Mob section, grouped by art: python anim_gaps.py  ->  movie_expansion/anim_samples/gap_groups.json

A gap: a skill row of a Mob (info.skill[n].stance) names an action (attack1..attack6) that the Mob, or the Mob its info.link points to, has no frames for.
One group = one (swf of the donor's attack1 frames, missing action): one painting serves every Mob record in it. `placed` counts the records that stand on some map."""
from __future__ import annotations

import collections
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "tools" / "content_patches"))
import build_fire_temple_gameplay as story  # noqa: E402
from patch_tsuchikage_model import fields, unpack  # noqa: E402

OUT = HERE.parent / "anim_samples" / "gap_groups.json"


def plain(node):
    return {k: plain(v) for k, v in fields(node).items()} if type(node).__name__ == "Obj" else node


def survey() -> list[dict]:
    root = fields(story.amf.Parser((story.LIVE / "dat/GameData.dat").read_bytes()).value())
    mobs = fields(root["Mob"])

    def record(mob_id: str) -> dict:
        raw = mobs[mob_id]
        return fields(unpack(raw)) if isinstance(raw, (bytes, bytearray)) else fields(raw)

    def actions_of(f: dict) -> dict:
        return {k: v for k, v in f.items() if k != "info" and not isinstance(v, (str, int, float, bytes))}

    placed: dict[str, set] = collections.defaultdict(set)
    for map_id, raw in fields(root["Map1"]).items():
        try:
            life = fields(fields(unpack(raw))["life"])
        except Exception:
            continue
        for entry in life.values():
            placed[str(fields(entry).get("id"))].add(map_id)
    groups: dict[tuple, dict] = {}
    for mob_id in mobs:
        try:
            f = record(mob_id)
            info = fields(f["info"])
        except Exception:
            continue
        donor_id = mob_id if actions_of(f) else str(info.get("link") or "")
        if donor_id not in mobs:
            continue
        donor = actions_of(record(donor_id))
        if not donor:
            continue
        stances = {str(fields(v).get("stance")) for v in fields(info["skill"]).values() if fields(v).get("stance")} if "skill" in info else set()
        for stance in sorted(s for s in stances if s not in donor):
            frame0 = plain(fields(donor["attack1"])["0"])
            swf = frame0["value"]["swfName"]
            group = groups.setdefault((swf, stance), {"swf": swf, "action": stance, "records": [], "attack1_frames": len(fields(donor["attack1"])),
                                                       "origin": frame0["origin"], "donor": donor_id, "placed_maps": {}})
            if plain(frame0)["origin"] != group["origin"]:
                group["origin_differs"] = True
            group["records"].append({"mob": mob_id, "boss": int(info.get("boss", 0) or 0), "level": info.get("level")})
            if placed.get(mob_id):
                group["placed_maps"][mob_id] = sorted(placed[mob_id])[:3]
    return sorted(groups.values(), key=lambda g: (g["swf"], g["action"]))


if __name__ == "__main__":
    found = survey()
    OUT.write_text(json.dumps(found, ensure_ascii=False, indent=1), encoding="utf-8")
    print(len(found), "groups,", sum(len(g["records"]) for g in found), "records ->", OUT)
    print("origin differs inside a group:", [g["swf"] for g in found if g.get("origin_differs")])
