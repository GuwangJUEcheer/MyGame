"""失落之塔 (the fourth Naruto movie): the monsters of the first batch, from the sprite sheets the image model painted (movie_expansion/05_lost_tower).

  mobs    楼兰傀儡士兵, 重装机关傀儡, 傀儡蜘蛛, 龙脉守卫 (level 142-152) and the elites 【精英】高阶蜘蛛傀儡, 【精英】龙脉重装傀儡
  Bosses  【BOSS】百足·安禄山 (160) and the hidden 【BOSS】安禄山·龙脉巨型傀儡
  art     three painted sheets: the puppet soldier (7x5 frames), the spider (7x5) and 安禄山 (6x6). The other monsters are the same bodies changed by code (size, colour):
          the heavy puppet and the 龙脉 guard are the soldier, the elite spider is the spider, the giant puppet is 安禄山 grown, so that nothing needs a new picture.
  swf     Mob_<id>.swf (every frame a BitmapData class) and Mob_<id>_info_portrait.swf, written by movie_expansion/tools/swf_writer.py (no Flex compiler needed)

Numbers come from the balance design: a mob has the monster curve of its level, a Boss the rating of the brief (影级高阶 for 安禄山, 影级巅峰 for the hidden one) divided by the 80% the server
takes off every non-elite Boss, so what the player meets is the designed value. Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import colorsys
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
import build_candidate_design as design         # noqa: E402
import build_fire_temple_gameplay as story      # noqa: E402
import round2_model as ratings                  # noqa: E402
import slice_sheet                              # noqa: E402
import swf_writer                               # noqa: E402
from add_snow_movie_dungeon import BASIC_HIT, BASIC_RATE, JUTSU_RATE_BOSS, JUTSU_RATE_MOB, MOB_SOURCE, BOSS_SOURCE, sized_frames  # noqa: E402
from patch_tsuchikage_model import fields, obj, put, unpack  # noqa: E402

LIVE = story.LIVE
MARKER = "lost-tower-v1"
SHEETS = GAME / "movie_expansion" / "cache"
BOSS_SHARE_OF_SERVER = 0.8                       # fake_flash_server.BOSS_STAT_PERCENT / 100: the server cuts every non-elite Boss to this share of its authored values


@dataclass(frozen=True)
class Sheet:
    prefix: str                                  # the cache file's name before its hash
    columns: int
    rows: int
    actions: tuple[str, ...]
    height: int                                  # the standing figure's height in the game, in pixels

    def path(self) -> Path:
        return next(SHEETS.glob(f"{self.prefix}-*.png"))


SOLDIER = Sheet("lanran_puppet_soldier", 7, 5, slice_sheet.ACTIONS, 118)
SPIDER = Sheet("lanran_spider_puppet", 7, 5, slice_sheet.ACTIONS, 70)
ANROKUZAN = Sheet("anrokuzan_boss", 6, 6, slice_sheet.BOSS_ACTIONS, 175)


@dataclass(frozen=True)
class Figure:
    template_id: int
    name: str
    sheet: Sheet
    level: int
    scale: float = 1.0                            # the sheet's figure grown or shrunk
    tint: tuple[int, int, int] | None = None      # the colour the figure is moved towards
    tint_strength: float = 0.0
    kind: str = "mob"                             # mob, elite or boss
    speed: int = 90
    jutsu: tuple[int, ...] = ()
    hp_factor: float = 1.0
    attack_factor: float = 1.0
    defence_factor: float = 1.0
    boss_rating: str = ""                         # a Boss's label in ratings.RATING_INDEX


# jutsu: 9525 地割, 9526 岩雨, 9523 土流壁, 9517 雷龙, 9518 落雷, 9515 雷兽追牙, 9516 蛇雷
FIGURES = (
    Figure(1_000_120, "楼兰傀儡士兵", SOLDIER, 142, speed=95),
    Figure(1_000_121, "重装机关傀儡", SOLDIER, 148, 1.3, (110, 130, 170), 0.35, hp_factor=1.5, defence_factor=1.5, attack_factor=0.9, speed=70, jutsu=(9523,)),
    Figure(1_000_122, "傀儡蜘蛛", SPIDER, 146, speed=125, hp_factor=0.9, attack_factor=1.1),
    Figure(1_000_123, "龙脉守卫", SOLDIER, 152, 1.1, (70, 220, 230), 0.45, speed=100, attack_factor=1.2, jutsu=(9516,)),
    Figure(1_000_124, "【精英】高阶蜘蛛傀儡", SPIDER, 150, 1.5, (230, 190, 70), 0.35, "elite", 130, (9515,), 3.0, 1.5, 1.5),
    Figure(1_000_125, "【精英】龙脉重装傀儡", SOLDIER, 156, 1.55, (60, 210, 225), 0.4, "elite", 75, (9526, 9517), 3.5, 1.6, 1.8),
    Figure(2_100_230, "【BOSS】百足·安禄山", ANROKUZAN, 160, speed=110, jutsu=(9525, 9517, 9518), kind="boss", boss_rating="影级高阶"),
    Figure(2_100_231, "【BOSS】安禄山·龙脉巨型傀儡", ANROKUZAN, 165, 1.7, (80, 230, 190), 0.3, "boss", 100, (9526, 9518, 9517), boss_rating="影级巅峰"),
)
BASIC_ACTION = "attack1"
CLIPS = {                                                    # animation -> (action the frames come from, the length of each frame in ms)
    "stand": ("stand", (180,) * 7),
    "move": ("move", (90,) * 7),
    "attack1": ("attack1", (140, 110, 90, 100, 110, 120, 100)),
    "hit1": ("hit1", (70,) * 7),
    "die1": ("die1", (120, 120, 150, 180, 200, 250, 600)),
}
BOSS_CLIPS = {**CLIPS, "attack1": ("attack1", (140, 130, 100, 110, 120, 110)) , "attack2": ("attack2", (130, 130, 150, 150, 140, 120)),
              "stand": ("stand", (200,) * 6), "move": ("move", (110,) * 6), "hit1": ("hit1", (80,) * 6), "die1": ("die1", (130, 130, 160, 200, 260, 700))}
BOB = ()                                                     # the painted stand already breathes


# --- the pictures ---------------------------------------------------------------------------------------

def tinted(picture: Image.Image, colour: tuple[int, int, int], strength: float) -> Image.Image:
    """Move the figure's hue towards `colour`, keeping its light and dark: a recolour, not a paint-over."""
    array = np.asarray(picture).astype(np.float32) / 255
    hue, saturation, _ = colorsys.rgb_to_hsv(*(c / 255 for c in colour))
    flat = array[..., :3]
    value = flat.max(axis=2)
    lowest = flat.min(axis=2)
    own_saturation = np.where(value > 0, (value - lowest) / np.maximum(value, 1e-6), 0)
    target = np.stack([np.vectorize(lambda v, s: colorsys.hsv_to_rgb(hue, min(1.0, max(s, saturation * 0.7)), v)[k])(value, own_saturation) for k in range(3)], axis=-1)
    mixed = flat * (1 - strength) + target * strength
    return Image.fromarray(np.dstack([np.clip(mixed, 0, 1), array[..., 3]]).__mul__(255).astype(np.uint8), "RGBA")


def poses_of(figure: Figure) -> dict[str, tuple[Image.Image, tuple[int, int]]]:
    sheet = figure.sheet
    poses = slice_sheet.poses_of_sheet(sheet.path(), sheet.columns, sheet.rows, sheet.height, sheet.actions)
    result = {}
    for name, (picture, _) in poses.items():
        if figure.tint:
            picture = tinted(picture, figure.tint, figure.tint_strength)
        if figure.scale != 1.0:
            picture = picture.resize((max(1, round(picture.width * figure.scale)), max(1, round(picture.height * figure.scale))), Image.Resampling.LANCZOS)
        result[name] = (picture, (slice_sheet.foot_x(picture), picture.height))
    return result


# --- the record -----------------------------------------------------------------------------------------

def neighbours(catalog, level: int, boss: bool) -> list:
    found = []
    for map_id in catalog.map_ids:
        for spawn in catalog.get_map(map_id).monsters:
            definition = catalog.get_monster_definition(spawn.template_id)
            if definition and definition.boss == boss and abs(definition.level - level) <= 35 and not definition.name.startswith("【精英】"):
                found.append(definition)
    return found


def stats_of(figure: Figure, catalog) -> dict:
    """The record's info numbers: a mob follows the monster curve of its level, a Boss its rating (taken back up by the server's 80% cut)."""
    close = neighbours(catalog, figure.level, figure.kind == "boss")
    experience = round(statistics.median(d.experience for d in close)) if close else 1_000
    evasion = round(statistics.median(d.evasion for d in close)) if close else 1_000
    if figure.kind == "boss":
        attack, defence, hp = ratings.interpolate(ratings.RATING_INDEX[figure.boss_rating])
        attack, defence, hp = (round(v / BOSS_SHARE_OF_SERVER) for v in (attack, defence, hp))
        return dict(maxHP=hp, atk=attack, exp=round(experience * (1.5 if figure.boss_rating == '影级巅峰' else 1.0)), eva=evasion, boss=1, firstAttack=1, speed=figure.speed, level=figure.level, **{"def": defence})
    attack, defence, hp = design.monster_curve(figure.level)
    return dict(maxHP=round(hp * figure.hp_factor), atk=round(attack * figure.attack_factor), exp=experience * (4 if figure.kind == "elite" else 1), eva=evasion, boss=0,
                firstAttack=1, speed=figure.speed, level=figure.level, **{"def": round(defence * figure.defence_factor)})


def dress(record, figure: Figure) -> dict[str, bytes]:
    """Rebuild the record's animations and its portrait from the figure's frames; returns the swfs."""
    poses = poses_of(figure)
    pictures = {name: picture for name, (picture, _) in poses.items()}
    clips = dict(BOSS_CLIPS if figure.sheet is ANROKUZAN else CLIPS)
    clips["attack2"] = clips.get("attack2", clips["attack1"])
    bundle, made = f"Mob_{figure.template_id}", {}
    for animation, (action, delays) in clips.items():
        if animation not in fields(record):
            put(record, animation, story.clone(fields(record)["attack1"]))
        frames = sized_frames(fields(record)[animation], delays)
        source = [(f"{action}_{index}", {"x": poses[f"{action}_{index}"][1][0], "y": poses[f"{action}_{index}"][1][1]}) for index in range(len(delays))]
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


def add_monster(root, figure: Figure, catalog) -> dict[str, bytes]:
    mobs = root["Mob"]
    if str(figure.template_id) in fields(mobs):
        raise ValueError("Monster id already used")
    record = story.clone(unpack(fields(mobs)[str(BOSS_SOURCE if figure.kind == "boss" else MOB_SOURCE)]))
    info = fields(record)["info"]
    for key, value in stats_of(figure, catalog).items():
        put(info, key, value)
    put(info, "bianyi", obj())
    rows = {"0": obj(stance="attack1", skill=BASIC_HIT, skillRate=BASIC_RATE, level=1, attackAfter=600)}
    for index, skill_id in enumerate(figure.jutsu, start=1):
        rows[str(index)] = obj(stance="attack2" if figure.sheet is ANROKUZAN and index > 1 else "attack1", skill=skill_id, skillRate=JUTSU_RATE_BOSS if figure.kind == "boss" else JUTSU_RATE_MOB,
                               level=figure.level, attackAfter=700)
    put(info, "skill", obj(**rows))
    swfs = dress(record, figure)
    put(mobs, str(figure.template_id), story.pack(record))
    return swfs


# --- assembling -----------------------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    import fake_flash_server as game
    if MARKER in manifest.get("projectOverlays", ()):
        raise ValueError("Already added")
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs = {}
    for figure in FIGURES:
        swfs.update(add_monster(root, figure, game.GAME_DATA_CATALOG))
    story.add_names(root, "Mob", {figure.template_id: dict(name=figure.name) for figure in FIGURES})
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result["runtimeGameDataSha256"] = hashlib.sha256(data).hexdigest()
    result["projectOverlays"].append(MARKER)
    return data, result, swfs


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--apply", action="store_true")
    apply = parser.parse_args().apply
    raw = (LIVE / "dat/GameData.dat").read_bytes()
    manifest_path = LIVE / "nya211-gamedata-authority.json"
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding="utf-8")))
    print("sha256", manifest["runtimeGameDataSha256"], len(swfs), "swfs", round(sum(map(len, swfs.values())) / 1e6, 1), "MB")
    if not apply:
        print("validated; use --apply to write")
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / "dat/GameData.dat").write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("applied")


if __name__ == "__main__":
    main()
