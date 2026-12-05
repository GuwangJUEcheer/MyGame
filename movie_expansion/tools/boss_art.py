"""Q-version (chibi) animations for the seven hidden movie Bosses, painted from the pictures in Downloads/movie_boss_images.

    python boss_art.py refs                 # the cleaned reference pictures (crops), no model call
    python boss_art.py design <id|all>      # one Q-version standing picture per Boss, from its reference picture(s)
    python boss_art.py keys <id|all>        # key poses of every action (Seedream 5.5; each call also gets the reference picture and the design)
    python boss_art.py inters <id|all>      # in-between poses (Seedream 5.0 Flash, one call each, the two key poses around it + the design)
    python boss_art.py assemble <id|all>    # keyed game frames, preview sheets, frame table (no model call)

Everything goes to movie_expansion/boss_q/<id>/ ; record.json there holds every call (model, prompt, reference pictures, estimated cost, result). Prompts describe only what the pictures show:
no work title, no character name, no genre word. A refused picture is recorded and skipped, never retried with the same prompt.
Frames per action: stand 4, move 6, attack1 8, attack2 8, hit1 2, die1 5."""
from __future__ import annotations

import json
import sys
import threading
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from pathlib import Path

from PIL import Image

import anim_frames
import seedream

SOURCE = Path.home() / "Downloads" / "movie_boss_images"
OUT = seedream.ROOT / "boss_q"
KEY_MODEL = "dola-seedream-5-5-261028"
INBETWEEN_MODEL = "dola-seedream-5-0-flash-260915"
PICTURE = 1024                       # the model's square picture; priced in the 2.6 megapixel tier
FILL = 0.8                           # the figure fills about this much of the picture height
FRAME_COUNTS = {"stand": 4, "move": 6, "attack1": 8, "attack2": 8, "hit1": 2, "die1": 5}
DELAY_MS = {"stand": 160, "move": 120, "attack1": 100, "attack2": 100, "hit1": 120, "die1": 140}

STYLE = ("A cute Q-version chibi 2D game boss sprite: a big head, short body, thick clean dark outlines, flat cel shading, bright clear colours. "
         "Keep the character's design as close to the reference picture as possible: the same silhouette, hair, costume, accessories, colour scheme and proportions of its parts. "
         "Side view, the character faces LEFT. Full body, feet on the lower part of the picture, filling about 80 percent of the picture height. "
         "Plain flat pure magenta (#FF00FF) background, no ground, no shadow, no text, no frame, no other characters, nothing else in the picture.")


@dataclass(frozen=True)
class Boss:
    boss_id: int
    copy_id: int
    references: tuple[str, ...]            # files in SOURCE
    crop: tuple[int, int, int, int] | None  # (left, top, right, bottom) of the first reference, to leave other people out
    look: str                              # what the reference shows, with no names
    attack1: str                           # what attack1 does (a close strike)
    attack2: str                           # what attack2 does (a ranged cast)

    @property
    def folder(self) -> Path:
        return OUT / str(self.boss_id)


BOSSES = {
    2100233: Boss(2100233, 30002, ("30002_兰克.png",), None,
                  "a tall armoured woman: long light-brown hair with straight bangs, red eyes, glossy purple plate armour (big shoulder guards, a breastplate, hip plates, tall boots), a black bodysuit with long black gloves and a grey cape on her back; in this powered-up form a faint violet glow surrounds her",
                  "a fast forward lunge with a gloved fist: she crouches back, gathers, dashes forward and punches, then recovers",
                  "a ranged spell: she raises one gloved hand to the side, gathers a violet energy ball in the palm, sweeps the hand forward and throws it"),
    2100235: Boss(2100235, 30003, ("30003_鬼胎.png",), None,
                  "a huge muscular pale-skinned figure with long spiky white hair, glaring red eyes, a light teal cloth covering the lower half of the face, a dark navy sleeveless top and enormous pale muscular arms; in this complete form it is bigger and more muscular",
                  "a heavy two-handed smash: both fists raised overhead, then slammed down hard in front",
                  "a ranged blast: both arms pulled back, then thrust forward to release a wave of pale energy"),
    2100237: Boss(2100237, 30004, ("30004_阿玛鲁零尾附身形态.png",), (520, 0, 1600, 700),
                  "a huge coiled mass of glossy dark purple tentacle-like coils with glowing pink-white stripes, with a small girl in beige clothes standing in the middle of the coils with her head bowed and eyes closed",
                  "a coiling slam: the coils draw back, then one big coil whips forward and slams down in front",
                  "a ranged burst: the coils pull in tight, then several coils shoot forward like spears"),
    2100239: Boss(2100239, 30005, ("30005_壹.png",), None,
                  "a lean man with short dark-brown hair, a purple rectangle mark on his forehead, a black strap across the nose and cheeks, pale eyes, a thin smiling mouth, a black choker with a buckle, a purple sleeveless top with black buckled straps across the chest, and a grey cloak draped over one shoulder",
                  "a quick palm strike: he steps back, draws one hand back, then steps in and thrusts the open hand forward",
                  "a ranged spell: both hands raised, dark purple energy gathers between them, then he pushes both palms forward"),
    2100231: Boss(2100231, 30006, ("30006_安禄山蜘蛛傀儡.png",), None,
                  "a giant black spider-like puppet with long thin bone-coloured jointed legs, a dark glossy body, and a woman's head with short wavy brown hair, closed eyes and a huge grin full of sharp white teeth",
                  "a leg stab: it rears up on its back legs, then drives its two front legs down in front",
                  "a ranged spit: it rears its head back, then thrusts the head forward and fires a stream from the open mouth"),
    2100242: Boss(2100242, 30007, ("30007_无为.png",), None,
                  "a tall man with long straight black hair with long side locks, pale skin, calm stern eyes, a huge high-collared dark grey cloak lined with dark purple, and a high-necked brown and gold shirt with a zip; in this powered-up form dark energy crackles around him",
                  "a palm strike: he steps back, draws one hand back, then steps in and thrusts the open palm forward",
                  "a ranged spell: both hands raised, dark energy gathers between them, then he pushes both palms forward"),
    2100244: Boss(2100244, 30008, ("30008_迪达拉白绝分身.png",), None,
                  "a young man with long blond hair tied in a high ponytail with a long fringe covering one eye, a black cloak with red cloud-shaped patterns, a small hand-shaped mouth on each palm, and a pouch at the hip",
                  "a close strike: he crouches, springs forward and swings one arm across in front",
                  "a ranged throw: he reaches into the pouch, then throws a small white clay bird forward with a flick of the hand"),
}


# Maps 2 and 3 of each movie: the other characters of the reference pictures. Ids are the new Mob ids (add_movie_map_bosses.py).
MAP_TWO_AND_THREE_BOSSES = {
    2100252: Boss(2100252, 30002, ("30002_卡米拉.jpg",), (30, 30, 290, 270),
                  "a tall woman with very long straight light-brown hair, a teal and grey fitted battle outfit with a big pale-grey cape over her shoulders, dark gloves, and a calm confident look",
                  "a fast forward lunge with a gloved fist: she crouches back, gathers, dashes forward and punches, then recovers",
                  "a ranged spell: she raises one gloved hand to the side, gathers pale energy in the palm, sweeps the hand forward and throws it"),
    2100253: Boss(2100253, 30002, ("30002_芙盖.png",), None,
                  "a tall woman with long straight light-brown hair, glossy blue plate armour (big shoulder guards, breastplate, hip plates, tall boots), black bodysuit with long black gloves and a grey cape on her back, red eyes",
                  "a fast forward lunge with a gloved fist: she crouches back, gathers, dashes forward and punches, then recovers",
                  "a ranged spell: she stretches one arm out to the side, gathers blue energy in the palm, sweeps the hand forward and throws it"),
    2100254: Boss(2100254, 30003, ("30003_枸橘.jpg",), (40, 90, 700, 760),
                  "a slender person with short lilac hair, a sleeveless pale mint-green knee-length tunic with dark horizontal stripes on the lower part, dark gloves and boots, a utility pouch belt at the hip",
                  "a quick palm strike: steps back, draws one hand back, then steps in and thrusts the open hand forward",
                  "a ranged spell: both hands raised, pale energy gathers between them, then pushes both palms forward"),
    2100255: Boss(2100255, 30003, ("30003_黄泉.png",), None,
                  "a stern man with very long straight black hair, a goatee, narrow cold eyes, and a dark high-collared tunic with a dark robe over it",
                  "a heavy two-handed smash: both fists raised overhead, then slammed down hard in front",
                  "a ranged spell: one hand raised, dark energy gathers in it, then the hand sweeps forward and releases it"),
    2100256: Boss(2100256, 30004, ("30004_空忍干部.webp",), None,
                  "a ninja wearing a lilac hood with a metal forehead protector bearing a spiral mark, a dark face mask covering nose and mouth, thick dark eyebrows and calm grey eyes, with a light jacket and dark trousers",
                  "a close strike: crouches, springs forward and swings one arm across in front",
                  "a ranged throw: reaches behind, then throws several small blades forward with a flick of the hand"),
    2100257: Boss(2100257, 30004, ("30004_天空要塞安克尔万提安.png",), None,
                  "a squat walking stone fortress monster: a cluster of pale stone temple towers and a big carved stone face on top of a heavy rocky base, with thick stone legs underneath and dangling vines",
                  "a stomp: it lifts one front leg, then slams it down in front",
                  "a ranged burst: the carved face glows, then fires a beam of light forward"),
    2100258: Boss(2100258, 30005, ("30005_参.png",), (0, 40, 640, 688),
                  "a woman with an enormous braided coil of thick light-brown hair hanging behind her like a tail, a dark revealing two-piece outfit with a bare midriff, and a confident stance",
                  "a hair whip: the thick braid draws back, then swings forward and slams in front",
                  "a ranged spell: both hands raised, purple energy gathers, then she pushes both palms forward"),
    2100259: Boss(2100259, 30005, ("30005_贰.png",), None,
                  "a woman with long straight light-brown hair framing her face, pale grey eyes, a purple mark on her cheek, and a confident half-smile; dark outfit",
                  "a quick palm strike: steps back, draws one hand back, then steps in and thrusts the open hand forward",
                  "a ranged spell: both hands raised, dark purple energy gathers between them, then pushes both palms forward"),
    2100260: Boss(2100260, 30006, ("30006_安禄山（剧照待核）.jpg",), None,
                  "a man with spiky blond hair, a dark high-collared padded vest over a dark long-sleeved shirt, dark gloves, standing with his arms crossed and a serious look",
                  "a close strike: crouches, springs forward and swings one arm across in front",
                  "a ranged throw: reaches behind, then throws several small blades forward with a flick of the hand"),
    2100261: Boss(2100261, 30006, ("30006_傀儡忍部队.jpg",), (200, 150, 400, 330),
                  "a ninja wearing a bird-like green and purple tribal mask with a pointed beak and feathers, a dark outfit, bandaged hands",
                  "a close strike: crouches, springs forward and swings one arm across in front",
                  "a ranged throw: reaches behind, then throws several small blades forward with a flick of the hand"),
    2100262: Boss(2100262, 30007, ("30007_无垢.png",), None,
                  "a man with long straight dark-grey hair parted in the middle with long side locks, pale skin, dark half-closed eyes, bare chest under an open dark robe",
                  "a palm strike: steps back, draws one hand back, then steps in and thrusts the open palm forward",
                  "a ranged spell: both hands raised, dark energy gathers between them, then pushes both palms forward"),
}
BOSSES.update(MAP_TWO_AND_THREE_BOSSES)

_LOCK = threading.Lock()


def canvas_of(boss: Boss) -> int:
    """The game frame is square; its side is the Boss's old drawn height divided by FILL, so the new figure is as tall as the one it replaces."""
    heights = {2100233: 292, 2100235: 300, 2100237: 250, 2100239: 240, 2100231: 314, 2100242: 300, 2100244: 213}
    return round(heights.get(boss.boss_id, 300) / FILL)


def origin_of(boss: Boss) -> tuple[int, int]:
    side = canvas_of(boss)
    return side // 2, side - 8


def refs_dir(boss: Boss) -> Path:
    return boss.folder / "refs"


def reference_files(boss: Boss) -> list[Path]:
    return [refs_dir(boss) / f"ref{n}.png" for n in range(len(boss.references))]


def make_refs(boss: Boss) -> None:
    refs_dir(boss).mkdir(parents=True, exist_ok=True)
    for number, name in enumerate(boss.references):
        picture = Image.open(SOURCE / name).convert("RGB")
        if number == 0 and boss.crop:
            picture = picture.crop(boss.crop)
        picture.thumbnail((1280, 1280))
        picture.save(refs_dir(boss) / f"ref{number}.png")


def record_call(boss: Boss, step: str, model: str, prompt: str, references: list[Path], outcome: dict) -> None:
    with _LOCK:
        record = boss.folder / "record.json"
        rows = json.loads(record.read_text(encoding="utf-8")) if record.exists() else []
        rows.append({"step": step, "model": model, "prompt": prompt, "references": [str(p.relative_to(seedream.ROOT)) for p in references],
                     "estimated_usd": seedream.estimate(PICTURE, PICTURE, len(references)), **outcome})
        record.write_text(json.dumps(rows, ensure_ascii=False, indent=2), encoding="utf-8")


class Refused(RuntimeError):
    pass


def call(boss: Boss, step: str, model: str, prompt: str, references: list[Path], target: Path) -> Path:
    if target.exists():
        return target
    try:
        path = seedream.generate(f"boss_{boss.boss_id}_{step}", prompt, (PICTURE, PICTURE), references, model=model)
    except RuntimeError as error:
        text = str(error)
        record_call(boss, step, model, prompt, references, {"status": "failed", "error": text[:300]})
        if "SensitiveContent" in text or "PolicyViolation" in text or "sensitive" in text.lower():
            raise Refused(f"{boss.boss_id} {step}: refused") from error
        raise
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(path.read_bytes())
    record_call(boss, step, model, prompt, references, {"status": "ok", "output": str(target.relative_to(seedream.ROOT))})
    print(f"{boss.boss_id} {step} ok", flush=True)
    return target


def design_path(boss: Boss) -> Path:
    return boss.folder / "design.png"


def key_path(boss: Boss, action: str, number: int) -> Path:
    return boss.folder / "keys" / f"{action}_{number}.png"


def inter_path(boss: Boss, action: str, number: int) -> Path:
    return boss.folder / "inbetween" / f"{action}_{number}.png"


def key_poses(boss: Boss) -> dict[str, dict[int, str]]:
    return {
        "stand": {0: "standing still in a relaxed idle pose, chest slightly raised as if breathing in",
                  2: "standing still in the same idle pose, body slightly lower as if breathing out, a tiny sway"},
        "move": {0: "a walking step, the front foot reaching forward, the back foot behind, body leaning slightly forward (contact pose of a walk cycle)",
                 2: "mid-stride of the walk, the feet passing each other, the body at its highest point (passing pose)",
                 4: "the opposite walking step, the other foot reaching forward, body leaning slightly forward (the other contact pose)"},
        "attack1": {0: f"wind-up of this attack: {boss.attack1}. This frame is the first part: drawing back and crouching, anticipation",
                    3: f"charge of this attack: {boss.attack1}. This frame: gathering power at the fullest wind-up, about to release",
                    5: f"impact of this attack: {boss.attack1}. This frame: the strike at its farthest reach, the moment of hitting",
                    7: f"recovery of this attack: {boss.attack1}. This frame: straightening back up after the strike"},
        "attack2": {0: f"wind-up of this attack: {boss.attack2}. This frame is the first part: drawing back, anticipation",
                    3: f"charge of this attack: {boss.attack2}. This frame: gathering power at its fullest, about to release",
                    5: f"release of this attack: {boss.attack2}. This frame: the moment the attack is fired out, at its farthest reach",
                    7: f"recovery of this attack: {boss.attack2}. This frame: lowering and settling back after the attack"},
        "hit1": {0: "getting hit: flinching, the head and body jerked back a little, eyes squeezed",
                 1: "getting hit: recoiling hard, leaning far back with the head thrown back, off balance"},
        "die1": {0: "defeated: staggering, hunched over, one knee or leg buckling",
                 2: "defeated: falling, the body tipping over backwards, arms flung out",
                 4: "defeated: lying flat and motionless on the ground, completely collapsed, the final settled pose"},
    }


def inbetween_plan(poses: dict[int, str], count: int, loops: bool = False) -> dict[int, tuple[int, int, str]]:
    """frame -> (key before, key after, how far along). In a looping action (stand, move) the frames after the last key lead back to the first key."""
    plan = {}
    first, last = min(poses), max(poses)
    for frame in range(count):
        if frame in poses:
            continue
        start = max(p for p in poses if p < frame)
        later = [p for p in poses if p > frame]
        if later:
            end = min(later)
            span = end - start
        elif loops:
            end, span = first, count - start
        else:
            raise ValueError(f"frame {frame} lies after the last key {last} of a non-looping action")
        plan[frame] = (start, end, f"{round(100 * (frame - start) / span)} percent of the way")
    return plan


LOOPING_ACTIONS = ("stand", "move")


def make_design(boss: Boss) -> None:
    make_refs(boss)
    prompt = (f"The picture(s) show one character. Draw this character as a Q-version chibi game boss sprite. The character: {boss.look}. "
              f"Pose: standing still in a relaxed idle pose. {STYLE}")
    call(boss, "design", KEY_MODEL, prompt, reference_files(boss), design_path(boss))


def make_keys(boss: Boss) -> None:
    for action, poses in key_poses(boss).items():
        previous: Path | None = None
        for number, pose in poses.items():
            target = key_path(boss, action, number)
            if action == "stand" and number == 0:
                target.parent.mkdir(parents=True, exist_ok=True)
                if not target.exists():
                    target.write_bytes(design_path(boss).read_bytes())
                previous = target
                continue
            references = [*reference_files(boss), design_path(boss)] + ([previous] if previous else [])
            prompt = (f"The first {len(references) - (1 if previous else 1)} pictures show the original character and its Q-version design; "
                      + ("the last picture is the previous key pose of this animation. " if previous else "")
                      + f"Draw ONE new key pose of the animation '{action}' of the same Q-version character, same design, same size. The character: {boss.look}. Pose: {pose}. {STYLE}")
            call(boss, f"{action}_key{number}", KEY_MODEL, prompt, references, target)
            previous = target


def make_inbetweens(boss: Boss) -> None:
    poses = key_poses(boss)
    refused: list[str] = []
    for action, keys in poses.items():
        for number, (start, end, along) in inbetween_plan(keys, FRAME_COUNTS[action], action in LOOPING_ACTIONS).items():
            references = [key_path(boss, action, start), key_path(boss, action, end), design_path(boss)]
            prompt = (f"Two key poses of the animation '{action}' of one Q-version character: the first picture is the starting pose ({keys[start]}), the second picture is the ending pose "
                      f"({keys[end]}); the third picture is the character's design. Draw ONE in-between pose that is {along} from the first pose to the second, as a smooth middle step "
                      f"of the same movement, without changing the character. The character: {boss.look}. {STYLE}")
            try:
                call(boss, f"{action}_inter{number}", INBETWEEN_MODEL, prompt, references, inter_path(boss, action, number))
            except Refused:
                refused.append(f"{action}_inter{number}")          # recorded in record.json; this picture is not asked for again, the other frames go on
    if refused:
        raise Refused(f"{boss.boss_id}: refused frames {refused}")


def frame_picture(boss: Boss, action: str, number: int) -> Path:
    keys = key_poses(boss)[action]
    return key_path(boss, action, number) if number in keys else inter_path(boss, action, number)


def keep_colours(rgb, strength: float = 0.9):
    """The cast removal of anim_frames turns purple armour and pink skin grey, and these Q pictures have both: the matte un-mixing alone takes the background colour out of the rim."""
    return rgb


anim_frames.remove_magenta_cast = keep_colours


def game_frame(picture: Image.Image, side: int) -> Image.Image:
    return anim_frames.keep_main_figure(anim_frames.key_out(picture).resize((side, side), Image.LANCZOS))


def assemble(boss: Boss) -> None:
    side, origin = canvas_of(boss), origin_of(boss)
    feet_y = origin[1] - 1
    table: dict[str, list[dict]] = {}
    (boss.folder / "frames").mkdir(parents=True, exist_ok=True)
    sheet_rows = []
    for action, count in FRAME_COUNTS.items():
        frames = [game_frame(Image.open(frame_picture(boss, action, n)), side) for n in range(count)]
        centres = [anim_frames.mass_centre_x(f) for f in frames]
        mean = sum(centres) / len(centres) if action in ("attack1", "attack2") else None
        placed = []
        for number, frame in enumerate(frames):
            box = frame.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox()
            dx = round(origin[0] - (mean if mean is not None else centres[number]))
            shifted = Image.new("RGBA", (side, side), (0, 0, 0, 0))
            shifted.paste(frame, (dx, feet_y - (box[3] - 1)))
            shifted.save(boss.folder / "frames" / f"{boss.boss_id}_{action}_{number}.png")
            left, top, right, bottom = anim_frames.body_rect(shifted, origin)
            table.setdefault(action, []).append({"frame": number, "size": [side, side], "origin": list(origin), "delay": DELAY_MS[action],
                                                 "lt": [left, top], "rb": [right, bottom], "head": [0, top - 4]})
            placed.append(shifted)
        sheet_rows.append(placed)
    (boss.folder / "frame_table.json").write_text(json.dumps(table, indent=2), encoding="utf-8")
    cell = 160
    width = max(len(r) for r in sheet_rows)
    sheet = Image.new("RGBA", (cell * width, cell * len(sheet_rows)), (200, 200, 200, 255))
    for y, row in enumerate(sheet_rows):
        for x, frame in enumerate(row):
            sheet.alpha_composite(frame.resize((cell, cell), Image.LANCZOS), (x * cell, y * cell))
    sheet.save(boss.folder / "preview.png")
    print(f"{boss.boss_id}: {sum(FRAME_COUNTS.values())} frames, canvas {side}, origin {origin}", flush=True)


STAGES = {"design": make_design, "keys": make_keys, "inters": make_inbetweens, "assemble": assemble}


def run(stage: str, selected: list[Boss]) -> None:
    def one(boss: Boss) -> str:
        try:
            STAGES[stage](boss)
            return f"{boss.boss_id} {stage}: done"
        except Refused as error:
            return f"{boss.boss_id} {stage}: REFUSED {error}"
        except Exception as error:   # keep the other Bosses going; the message says what stopped this one
            return f"{boss.boss_id} {stage}: STOPPED {type(error).__name__}: {str(error)[:200]}"
    with ThreadPoolExecutor(max_workers=len(selected)) as pool:
        for line in pool.map(one, selected):
            print(line, flush=True)


if __name__ == "__main__":
    stage = sys.argv[1]
    chosen = list(BOSSES.values()) if len(sys.argv) < 3 or sys.argv[2] == "all" else [BOSSES[int(number)] for number in sys.argv[2].split(",")]
    if stage == "refs":
        for item in chosen:
            make_refs(item)
        print("refs written")
    else:
        run(stage, chosen)
