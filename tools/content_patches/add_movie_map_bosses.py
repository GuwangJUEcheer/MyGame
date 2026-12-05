"""A Boss for the first map of each movie dungeon (copies 30002-30008), the one map of each that had none.

Each new Boss is the character of the reference picture in Downloads/movie_boss_images, painted as a Q-version by movie_expansion/tools/boss_art.py (frames in
movie_expansion/boss_q/<art id>/). Numbers are those of the world Boss whose level is nearest to the movie's, skills are 崩掌 + one random jutsu on attack1 and 五行封印 + 暗千本
on attack2 (next to the basic attack). The Boss stands on the ground in the middle of map 1 and patrols BOSS_WALK pixels either side.

  python add_movie_map_bosses.py                    validate in memory
  python add_movie_map_bosses.py --copy-to DIR      also write the patched files into a local copy and read them back
  python add_movie_map_bosses.py --apply            write the live files (the server must be stopped and a backup must exist)

Writes tools/movie_map_bosses.json too (what the server needs: the Boss ids, their level and the numbers of their drops).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import random
import statistics
import sys
from dataclasses import dataclass
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
GAME = HERE.parents[1]
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(GAME / "movie_expansion" / "tools"))
import build_fire_temple_gameplay as story      # noqa: E402
import swf_writer                               # noqa: E402
from patch_tsuchikage_model import fields, obj, put, unpack  # noqa: E402

LIVE = story.LIVE
MARKER = "movie-map-bosses-v3"
EARLIER_MARKER = "movie-map-bosses-v1"      # the first pass (30002-30006); a second pass adds the Bosses that were missing then
ART = GAME / "movie_expansion" / "boss_q"
CONFIG = GAME / "tools" / "movie_map_bosses.json"
BASIC_HIT, BASIC_RATE, JUTSU_RATE = 8000, 100, 80
CLOSE_SKILL, SEAL_SKILL, NEEDLE_SKILL = 2003, 2001, 2002       # 崩掌, 五行封印, 暗千本
SPECIAL_POOL = tuple(i for i in range(9503, 9523) if i != 9521)   # the elemental jutsu that have art (9521 木遁·木枪 is left out: its origin is known to be off)
BOSS_WALK = 260
FRAME_ACTIONS = ("stand", "move", "attack1", "attack2", "hit1", "die1")
FIRST_MAP = 117_010_000
MAP_STEP_PER_MOVIE = 1_000_000
MAP_STEP_WITHIN_MOVIE = 10_000
LEVEL_POSITION_IN_RANGE = {1: 0.5, 2: 0.75, 3: 1.0}      # the further in, the higher in the movie's level range


@dataclass(frozen=True)
class NewBoss:
    copy_id: int
    art_id: int                       # movie_expansion/boss_q/<art_id>
    boss_id: int
    name: str
    levels: tuple[int, int]           # the movie's level range
    model_of: int | None = None       # a Boss with no art of its own wears this existing Boss's model (its record and swfs are reused)
    map_number: int = 1               # which of the movie's maps he stands in (1, 2 or 3; the 4th has the movie's final Boss)

    @property
    def map_id(self) -> int:
        return FIRST_MAP + (self.copy_id - 30_002) * MAP_STEP_PER_MOVIE + (self.map_number - 1) * MAP_STEP_WITHIN_MOVIE

    @property
    def folder(self) -> Path:
        return ART / str(self.art_id)

    @property
    def level_to_match(self) -> int:
        low, high = self.levels
        return round(low + (high - low) * LEVEL_POSITION_IN_RANGE[self.map_number])


HIDDEN_BOSS_OF_MOVIE = {30_002: 2_100_233, 30_003: 2_100_235, 30_004: 2_100_237, 30_005: 2_100_239, 30_006: 2_100_231, 30_007: 2_100_242, 30_008: 2_100_244}
NEW_BOSSES = (
    NewBoss(30_002, 2_100_233, 2_100_245, "【BOSS】兰克", (110, 130)),
    NewBoss(30_003, 2_100_235, 2_100_246, "【BOSS】鬼胎", (130, 150)),
    NewBoss(30_004, 2_100_237, 2_100_247, "【BOSS】阿玛鲁·零尾附身", (150, 170)),
    NewBoss(30_005, 2_100_239, 2_100_248, "【BOSS】壹", (160, 180)),
    NewBoss(30_006, 2_100_231, 2_100_249, "【BOSS】安禄山·蜘蛛傀儡", (140, 160)),
    NewBoss(30_007, 2_100_242, 2_100_250, "【BOSS】无为·狱主", (170, 190)),
    NewBoss(30_008, 2_100_244, 2_100_251, "【BOSS】迪达拉·爆遁", (190, 200), model_of=2_100_006),
    # maps 2 and 3 (art: the other characters of the reference pictures; a Boss whose pictures the image model refused wears a world Boss's model instead)
    NewBoss(30_002, 2_100_252, 2_100_252, "【BOSS】卡米拉", (110, 130), map_number=2),
    NewBoss(30_002, 2_100_253, 2_100_253, "【BOSS】芙盖", (110, 130), map_number=3),
    NewBoss(30_003, 2_100_254, 2_100_254, "【BOSS】枸橘", (130, 150), map_number=2),
    NewBoss(30_003, 2_100_255, 2_100_255, "【BOSS】黄泉", (130, 150), map_number=3),
    NewBoss(30_004, 2_100_256, 2_100_256, "【BOSS】空忍干部", (150, 170), map_number=2),
    NewBoss(30_004, 2_100_257, 2_100_257, "【BOSS】浮空要塞·安克尔万提安", (150, 170), map_number=3),
    NewBoss(30_005, 2_100_258, 2_100_258, "【BOSS】参", (160, 180), map_number=2),
    NewBoss(30_005, 2_100_259, 2_100_259, "【BOSS】贰", (160, 180), map_number=3),
    NewBoss(30_006, 2_100_260, 2_100_260, "【BOSS】傀儡部队长", (140, 160), model_of=2_100_052, map_number=2),
    NewBoss(30_006, 2_100_261, 2_100_261, "【BOSS】面具傀儡忍", (140, 160), map_number=3),
    NewBoss(30_007, 2_100_262, 2_100_262, "【BOSS】无垢", (170, 190), map_number=3),
    NewBoss(30_008, 2_100_263, 2_100_263, "【BOSS】角都·地怨虞", (190, 200), model_of=2_100_025, map_number=2),
    NewBoss(30_008, 2_100_264, 2_100_264, "【BOSS】飞段·邪神教徒", (190, 200), model_of=2_100_026, map_number=3),
)


def ready(boss: NewBoss) -> bool:
    """Whether the Boss's frames were painted: a Boss the image model refused has no frame table and is left out."""
    table = boss.folder / "frame_table.json"
    if boss.model_of is not None:
        return True
    return table.exists() and all((boss.folder / "frames" / f"{boss.art_id}_{action}_0.png").exists() for action in FRAME_ACTIONS)


def world_boss_for(level: int, mobs, catalog) -> tuple[int, dict]:
    """The world Boss nearest in level (the lower one on a tie), the one with the least life among those of that level: (template id, its info section as a plain dict)."""
    found = []
    for entry in catalog.wang_boss_entries():
        template_id = int(entry.get("mobId") or 0)
        definition = catalog.get_monster_definition(template_id)
        if definition is not None and definition.boss:
            found.append((definition.level, definition.max_hp, template_id))
    best_level = min({level_ for level_, _, _ in found}, key=lambda value: (abs(value - level), value))
    same = sorted((hp, template_id) for level_, hp, template_id in found if level_ == best_level)
    template_id = same[0][1]
    return template_id, fields(fields(unpack(mobs[str(template_id)]))["info"])


def frame_node(row: dict, swf_name: str, class_name: str):
    return obj(value=obj(swfName=swf_name, className=class_name), origin=obj(x=row["origin"][0], y=row["origin"][1]), delay=row["delay"],
               lt=obj(x=row["lt"][0], y=row["lt"][1]), rb=obj(x=row["rb"][0], y=row["rb"][1]), head=obj(x=row["head"][0], y=row["head"][1]))


def special_skill(boss: NewBoss, catalog) -> int:
    usable = [skill_id for skill_id in SPECIAL_POOL
              if catalog.get_skill_definition(skill_id) is not None and (LIVE / "swf" / "Skill" / f"Skill_000_skill_{skill_id:07d}.swf").exists()]
    return random.Random(boss.boss_id).choice(usable)


def dress(record, boss: NewBoss) -> dict[str, bytes]:
    """Replace the six action sections with the painted frames and return the swfs: one with every frame and one for the portrait."""
    table = json.loads((boss.folder / "frame_table.json").read_text(encoding="utf-8"))
    bundle, pictures = f"Mob_{boss.boss_id}", {}
    for action in FRAME_ACTIONS:
        frames = {}
        for row in table[action]:
            class_name = f"{bundle}_{action}_{row['frame']}"
            pictures[class_name] = Image.open(boss.folder / "frames" / f"{boss.art_id}_{action}_{row['frame']}.png").convert("RGBA")
            frames[str(row["frame"])] = frame_node(row, bundle, class_name)
        put(record, action, obj(**frames))
    stand = table["stand"][0]
    put(record, "jump", obj(**{"0": frame_node(stand, bundle, f"{bundle}_stand_0")}))
    portrait_name = f"{bundle}_info_portrait"
    portrait = pictures[f"{bundle}_stand_0"].copy()
    portrait.thumbnail((60, 60), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (62, 62))
    canvas.alpha_composite(portrait, ((62 - portrait.width) // 2, 61 - portrait.height))
    put(fields(record)["info"], "portrait", obj(value=obj(swfName=portrait_name, className=portrait_name), origin=obj(x=31, y=31)))
    return {f"swf/Mob/{bundle}.swf": swf_writer.build_swf(pictures), f"swf/Mob/{portrait_name}.swf": swf_writer.build_swf({portrait_name: canvas})}


def skill_rows(boss_level: int, special: int):
    rows = [("attack1", BASIC_HIT, BASIC_RATE, 1, 600), ("attack1", CLOSE_SKILL, JUTSU_RATE, boss_level, 700), ("attack1", special, JUTSU_RATE, boss_level, 700),
            ("attack2", SEAL_SKILL, JUTSU_RATE, boss_level, 700), ("attack2", NEEDLE_SKILL, JUTSU_RATE, boss_level, 700)]
    return obj(**{str(index): obj(stance=stance, skill=skill, skillRate=rate, level=level, attackAfter=after) for index, (stance, skill, rate, level, after) in enumerate(rows)})


def add_boss(root, boss: NewBoss, catalog) -> tuple[dict[str, bytes], dict]:
    mobs = fields(root["Mob"])
    if str(boss.boss_id) in mobs:
        raise ValueError(f"Monster id {boss.boss_id} already used")
    world_id, world_info = world_boss_for(boss.level_to_match, mobs, catalog)
    record = story.clone(unpack(mobs[str(boss.model_of or HIDDEN_BOSS_OF_MOVIE[boss.copy_id])]))      # the Boss whose model is reused, or the movie's hidden Boss (it has every action, a portrait and a jump)
    info = fields(record)["info"]
    for key in ("maxHP", "atk", "def", "exp", "eva", "bsk", "speed", "level"):
        if key in world_info:
            put(info, key, world_info[key])
    put(info, "boss", 1)
    put(info, "bianyi", obj())
    special = special_skill(boss, catalog)
    put(info, "skill", skill_rows(int(world_info["level"]), special))
    swfs = {} if boss.model_of is not None else dress(record, boss)
    put(root["Mob"], str(boss.boss_id), story.pack(record))
    return swfs, {"worldBossId": world_id, "level": int(world_info["level"]), "special": special}


def add_to_map(root, boss: NewBoss) -> int:
    """One life entry: the Boss on the ground in the middle of the map, patrolling BOSS_WALK either side. Returns his x."""
    maps_root = root["Map1"]
    game_map = unpack(fields(maps_root)[str(boss.map_id)])
    life = fields(game_map)["life"]
    entries = {key: fields(entry) for key, entry in fields(life).items()}
    if any(str(entry.get("id")) == str(boss.boss_id) for entry in entries.values()):
        raise ValueError(f"map {boss.map_id} already has Boss {boss.boss_id}")
    ground_y = max(entry["y"] for entry in entries.values())
    ground = [entry for entry in entries.values() if entry["y"] == ground_y]
    middle = statistics.median(entry["x"] for entry in ground)
    spot = min(ground, key=lambda entry: abs(entry["x"] - middle))
    x = int(spot["x"])
    entry = obj(cy=spot["cy"], y=spot["y"], x=x, fh=spot["fh"], mobTime=0, type="m", id=str(boss.boss_id), rx0=x - BOSS_WALK, rx1=x + BOSS_WALK)
    life.dynamic.append((str(len(entries)), entry))
    put(maps_root, str(boss.map_id), story.pack(game_map))
    return x


def patch(raw: bytes, manifest: dict):
    import fake_flash_server as game
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    already = json.loads(CONFIG.read_text(encoding="utf-8")) if CONFIG.exists() else {}
    node = story.amf.Parser(raw).value()
    root = fields(node)
    catalog = game.GAME_DATA_CATALOG
    swfs, config, names, skipped = {}, {}, {}, []
    for boss in NEW_BOSSES:
        if str(boss.boss_id) in already:
            continue
        if not ready(boss):
            skipped.append(boss.boss_id)
            continue
        boss_swfs, facts = add_boss(root, boss, catalog)
        swfs.update(boss_swfs)
        facts["x"] = add_to_map(root, boss)
        facts.update(copyId=boss.copy_id, mapId=boss.map_id, mapNumber=boss.map_number, name=boss.name)
        config[str(boss.boss_id)] = facts
        names[boss.boss_id] = dict(name=boss.name)
    story.add_names(root, "Mob", names)
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, swfs, {**already, **config}, skipped


def read_back_problems(directory: Path, config: dict) -> list[str]:
    sys.path.insert(0, str(GAME / "movie_expansion" / "tools"))
    import extract_mob_refs
    problems = []
    data = (directory / "dat/GameData.dat").read_bytes()
    manifest = json.loads((directory / "nya211-gamedata-authority.json").read_text(encoding="utf-8"))
    if hashlib.sha256(data).hexdigest() != manifest["runtimeGameDataSha256"]:
        problems.append("GameData sha256 differs from the manifest")
    root = fields(story.amf.Parser(data).value())
    for boss_id, facts in config.items():
        record = fields(unpack(fields(root["Mob"])[boss_id]))
        own_swf = directory / "swf" / "Mob" / f"Mob_{boss_id}.swf"
        if own_swf.exists():
            classes = set(extract_mob_refs.frames_of(own_swf))
            for action in FRAME_ACTIONS:
                for number, frame in fields(record[action]).items():
                    name = fields(fields(frame)["value"])["className"]
                    if name not in classes:
                        problems.append(f"{boss_id}/{action}/{number}: class {name} is not in the swf")
            counts = {action: len(fields(record[action])) for action in FRAME_ACTIONS}
            if counts != {"stand": 4, "move": 6, "attack1": 8, "attack2": 8, "hit1": 2, "die1": 5}:
                problems.append(f"{boss_id}: frame counts {counts}")
        skills = [fields(row)["skill"] for row in fields(fields(record["info"])["skill"]).values()]
        if sorted(skills) != sorted([BASIC_HIT, CLOSE_SKILL, facts["special"], SEAL_SKILL, NEEDLE_SKILL]):
            problems.append(f"{boss_id}: skills {skills}")
        life = fields(fields(unpack(fields(root["Map1"])[str(facts["mapId"])]))["life"])
        if sum(1 for entry in life.values() if str(fields(entry).get("id")) == boss_id) != 1:
            problems.append(f"{boss_id}: not exactly once in map {facts['mapId']}")
    return problems


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--copy-to", type=Path)
    parser.add_argument("--apply", action="store_true")
    arguments = parser.parse_args()
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, swfs, config, skipped = patch((LIVE / "dat/GameData.dat").read_bytes(), json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"], "|", len(config), "Bosses", sorted(config), "| left out (no frames):", skipped)
    for boss_id, facts in config.items():
        print(" ", boss_id, facts)
    if arguments.copy_to:
        target = arguments.copy_to
        (target / "dat").mkdir(parents=True, exist_ok=True)
        for relative, body in swfs.items():
            (target / relative).parent.mkdir(parents=True, exist_ok=True)
            (target / relative).write_bytes(body)
        (target / "dat/GameData.dat").write_bytes(data)
        (target / "nya211-gamedata-authority.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        problems = read_back_problems(target, config)
        print("read back:", "no problems" if not problems else "\n  " + "\n  ".join(problems))
    if arguments.apply:
        for relative, body in swfs.items():
            (LIVE / relative).write_bytes(body)
        (LIVE / "dat/GameData.dat").write_bytes(data)
        manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        CONFIG.write_text(json.dumps(config, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print("applied")
    elif not arguments.copy_to:
        print("validated; use --copy-to DIR for a local copy or --apply to write")


if __name__ == "__main__":
    main()
