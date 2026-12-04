"""Make one missing monster action from key poses (Seedream 5.5) and in-between poses (Seedream 5.0 Flash, one call each).

    python anim_samples.py keys 1000062        # the key poses, in order, each seeing the one before it
    python anim_samples.py inters 1000062      # the in-between poses, each seeing the two key poses around it
    python anim_samples.py assemble 1000062    # keyed, anchored game frames + preview sheets + frame table (no model call)

Everything goes to movie_expansion/anim_samples/<id>_<action>/. Every call is written to record.json (model, prompt, reference pictures, cost) and to generation_cost.json.
The Flash price is not published in this repository, so it is priced like 5.5 (see seedream.generate)."""
from __future__ import annotations

import json
import sys
from dataclasses import dataclass, replace
from pathlib import Path

from PIL import Image

import anim_frames
import seedream

KEY_MODEL = "dola-seedream-5-5-261028"
INBETWEEN_MODEL = "dola-seedream-5-0-flash-260915"
LEDGER_AT_START_OF_BATCH = 9.521          # generation_cost.json total when the user authorised 10 USD more for the real gaps
BATCH_BUDGET = 10.0
TOTAL_BUDGET = LEDGER_AT_START_OF_BATCH + BATCH_BUDGET
OUT = seedream.ROOT / "anim_samples"


@dataclass(frozen=True)
class Sample:
    mob_id: str
    action: str
    look: str                          # how the character is described to the model
    canvas: int                        # the original frames' square canvas
    origin: tuple[int, int]            # the original frames' origin
    delay_ms: int
    keys: dict[int, str]               # frame number -> pose description
    inbetweens: dict[int, tuple[int, int, str]]   # frame number -> (from key, to key, how far along it is)
    records: tuple[str, ...] = ()      # the Mob records that get this action (they share the art); empty = just mob_id

    @property
    def folder(self) -> Path:
        return OUT / f"{self.mob_id}_{self.action}"

    @property
    def frames(self) -> int:
        return len(self.keys) + len(self.inbetweens)


SAMPLES = {
    "1000062": Sample(
        "1000062", "attack2",
        "a pale white humanoid plant creature, a leafy olive-green leaf collar around the neck and shoulders, a white mask-like face with black eye slits, long sharp claws on both hands",
        124, (62, 111), 80,
        {0: "wind-up: crouched low, both arms raised high behind the head with the claws spread open, body leaning back",
         3: "mid-swing: both arms sweeping down in front of the head, torso leaning forward, claws at head height",
         5: "follow-through: both arms slammed down low in front, torso bent far forward, claws near the ground"},
        {1: (0, 3, "one third of the way"), 2: (0, 3, "two thirds of the way"), 4: (3, 5, "halfway")}),
    "1000100": Sample(
        "1000100", "attack2",
        "a nine-tailed fox made of orange chakra flame, nine fanned tails, white glowing eyes, flame mane",
        142, (71, 127), 80,
        {0: "wind-up: crouched back on the hind legs, head low, mouth closed, glaring, all nine tails fanned out wide behind",
         3: "mid-swing: rearing up on the hind legs, one front paw raised high with claws out, mouth open roaring, tails lifted",
         5: "follow-through: the front paw slammed down in front, body low and stretched forward, mouth open, tails swept forward"},
        {1: (0, 3, "one third of the way"), 2: (0, 3, "two thirds of the way"), 4: (3, 5, "halfway")}),
    "1000077": Sample(
        "1000077", "attack2",
        "a huge hulking grey-skinned brute with massive muscular arms, a torn brown loincloth and cloth wraps on the legs, heavy iron shackles with chains on the wrists",
        149, (75, 134), 80,
        {0: "wind-up: leaning back, the right arm pulled far back behind the body with the shackle chain trailing, the left fist guarding in front, weight on the back leg",
         3: "mid-swing: the torso twisting forward, the right arm swinging in a wide horizontal arc at chest height in front, the chain whipping behind the fist",
         5: "follow-through: the right arm fully extended forward at chest height, the body leaning far forward with one big step, the chain stretched out"},
        {1: (0, 3, "one third of the way"), 2: (0, 3, "two thirds of the way"), 4: (3, 5, "halfway")}),
}

SAMPLES["1000062"] = replace(SAMPLES["1000062"], records=("1000062", "1000070"))      # Mob_1000062 is the art of both
SAMPLES["1000077"] = replace(SAMPLES["1000077"], records=("1000069", "1000077"))      # Mob_1000069 is the art of both

STYLE = ("Keep exactly the same character design, proportions, colours, line work, shading and 2D game-sprite art style as the reference pictures. "
         "Side view, the character faces LEFT like in the references. Full body, the same size and the same foot position on the picture as in the references. "
         "Plain flat pure magenta (#FF00FF) background, no ground, no shadow, no text, no effects, nothing else in the picture.")


class Refused(RuntimeError):
    """The model refused this picture (moderation). Not billed; the group is skipped, the prompt is not reworded to get round it."""


def spent() -> tuple[float, float]:
    """(estimated spend since the batch was authorised, ledger total). The ledger prices Flash like 5.5, so this is an estimate, not the bill."""
    total = seedream.load_ledger()["total_usd"]
    return round(total - LEDGER_AT_START_OF_BATCH, 4), total


def call(sample: Sample, step: str, model: str, prompt: str, references: list[Path]) -> Path:
    size = sample.canvas * anim_frames.SCALE
    cost = seedream.estimate(size, size, len(references))
    done, total = spent()
    if done + cost > BATCH_BUDGET or total + cost > TOTAL_BUDGET:
        raise SystemExit(f"STOP: this call ({cost:.3f}) would pass a limit (since authorised {done:.3f}/{BATCH_BUDGET}, ledger {total:.3f}/{TOTAL_BUDGET})")
    try:
        path = seedream.generate(f"anim_{sample.mob_id}_{step}", prompt, (size, size), references, model=model)
    except RuntimeError as error:
        if "SensitiveContent" in str(error) or "PolicyViolation" in str(error):
            raise Refused(f"{step}: {str(error)[:200]}") from error
        raise
    record = sample.folder / "record.json"
    records = json.loads(record.read_text(encoding="utf-8")) if record.exists() else []
    records.append({"step": step, "model": model, "prompt": prompt, "references": [str(p.relative_to(seedream.ROOT)) for p in references], "estimated_usd": cost, "output": str(path.relative_to(seedream.ROOT))})
    record.write_text(json.dumps(records, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"{step}: {model} {cost:.3f} USD -> {path.name}   (since authorised {spent()[0]:.3f}/{BATCH_BUDGET}, ledger {spent()[1]:.3f}/{TOTAL_BUDGET})", flush=True)
    return path


def extract_sources(sample: Sample) -> dict:
    """The Mob record's own attack1 and stand frames as PNGs, plus a table of their canvas, origin and delay (read-only on the game files)."""
    import extract_mob_refs
    import anim_package
    root = anim_package.fields(anim_package.story.amf.Parser((anim_package.story.LIVE / "dat/GameData.dat").read_bytes()).value())
    raw = anim_package.fields(root["Mob"])[sample.mob_id]
    record = anim_package.fields(anim_package.unpack(raw)) if isinstance(raw, (bytes, bytearray)) else anim_package.fields(raw)
    folder = sample.folder / "source"
    folder.mkdir(parents=True, exist_ok=True)
    swfs: dict[str, dict] = {}
    for action in ("attack1", "stand"):
        for key, frame in sorted(anim_package.fields(record[action]).items(), key=lambda kv: int(kv[0])):
            frame = anim_package.plain(frame)
            swf = frame["value"]["swfName"]
            images = swfs.setdefault(swf, extract_mob_refs.frames_of(anim_package.story.LIVE / "swf" / "Mob" / f"{swf}.swf"))
            name = frame["value"]["className"]
            images[name].save(folder / f"{name}.png")
            if action == "attack1" and key == "0":
                first = {"canvas": images[name].width, "origin": (frame["origin"]["x"], frame["origin"]["y"]), "delay": int(frame.get("delay") or 80)}
    first["frames"] = len(anim_package.fields(record["attack1"]))
    return first


def plan(mob_id: str, action: str, look: str, poses: tuple[str, str, str], records: tuple[str, ...]) -> Sample:
    """A Sample for a gap group: the geometry comes from the Mob's own attack1 (canvas, origin, delay, frame count), the key poses are the three given ones."""
    first = extract_sources(Sample(mob_id, action, look, 0, (0, 0), 80, {}, {}))
    count = first["frames"]
    positions = (0, count // 2, count - 1)
    keys = dict(zip(positions, poses))
    inbetweens = {}
    for frame in range(count):
        if frame in keys:
            continue
        start = max(p for p in positions if p < frame)
        end = min(p for p in positions if p > frame)
        inbetweens[frame] = (start, end, f"{round(100 * (frame - start) / (end - start))} percent of the way")
    return Sample(mob_id, action, look, first["canvas"], first["origin"], first["delay"], keys, inbetweens, records)


def original_reference(sample: Sample, name: str) -> Path:
    target = sample.folder / "refs" / f"{name}.png"
    if not target.exists():
        source = next((sample.folder / "source").glob(f"*_{name}.png"))
        target.parent.mkdir(parents=True, exist_ok=True)
        anim_frames.on_key(Image.open(source)).save(target)
    return target


def key_path(sample: Sample, number: int) -> Path:
    return sample.folder / "keys" / f"key_{number}.png"


ORIGINAL_STYLE = ("A single 2D side-view game monster sprite in a clean cel-shaded anime game art style with dark outlines and flat colours. "
                  "The monster faces LEFT, is shown full body with its feet on the lower part of the picture, and fills about 80 percent of the picture height. "
                  "Plain flat pure magenta (#FF00FF) background, no ground, no shadow, no text, no effects, nothing else in the picture.")


def make_keys(sample: Sample, text_only: bool = False) -> None:
    """text_only: no picture of an existing monster is sent. The first key pose comes from the description alone; each later one sees only the key pose before it (a picture this run made)."""
    (sample.folder / "keys").mkdir(parents=True, exist_ok=True)
    references = [] if text_only else [original_reference(sample, "attack1_0"), original_reference(sample, "stand_0")]
    earlier: list[Path] = []
    for number, pose in sample.keys.items():
        if key_path(sample, number).exists():
            earlier = [key_path(sample, number)]
            continue
        if text_only:
            prompt = (f"{ORIGINAL_STYLE} The monster: {sample.look}. "
                      + ("The picture shows this same monster in the previous key pose of an attack animation; draw this same monster, same design and same size, in a new pose. " if earlier else "")
                      + f"Pose: {pose}.")
            path = call(sample, f"key{number}", KEY_MODEL, prompt, references + earlier)
            key_path(sample, number).write_bytes(path.read_bytes())
            earlier = [key_path(sample, number)]
            continue
        prompt = (f"The first two pictures show the same game monster: {sample.look}. "
                  + (f"The last picture is the previous key pose of the new attack animation. " if earlier else "")
                  + f"Draw ONE new key pose of a new attack animation of this same monster. Pose: {pose}. " + STYLE)
        path = call(sample, f"key{number}", KEY_MODEL, prompt, references + earlier)
        key_path(sample, number).write_bytes(path.read_bytes())
        earlier = [key_path(sample, number)]


def make_inbetweens(sample: Sample) -> None:
    (sample.folder / "inbetween").mkdir(parents=True, exist_ok=True)
    for number, (start, end, along) in sample.inbetweens.items():
        target = sample.folder / "inbetween" / f"frame_{number}.png"
        if target.exists():
            continue
        prompt = (f"Two key poses of one attack animation of {sample.look}: the first picture is the starting pose ({sample.keys[start]}), "
                  f"the second picture is the ending pose ({sample.keys[end]}). Draw ONE in-between pose that is {along} from the first pose to the second, "
                  "as a smooth middle step of the same movement, without changing the character. " + STYLE)
        path = call(sample, f"inbetween{number}", INBETWEEN_MODEL, prompt, [key_path(sample, start), key_path(sample, end)])
        target.write_bytes(path.read_bytes())


def assemble(sample: Sample) -> None:
    """Keyed frames in order, the original attack1 beside them for scale, and the table the SWF step will read."""
    original = [Image.open(p).convert("RGBA") for p in sorted((sample.folder / "source").glob("*_attack1_*.png"))]
    feet_y = max(f.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox()[3] for f in original) - 1
    centre_x = sum(anim_frames.mass_centre_x(f) for f in original) / len(original)
    frames, table = [], []
    for number in range(sample.frames):
        picture = key_path(sample, number) if number in sample.keys else sample.folder / "inbetween" / f"frame_{number}.png"
        frame = anim_frames.to_game_frame(Image.open(picture), (sample.canvas, sample.canvas), feet_y, centre_x)
        (sample.folder / "frames").mkdir(exist_ok=True)
        frame.save(sample.folder / "frames" / f"{sample.mob_id}_{sample.action}_{number}.png")
        lt_x, lt_y, rb_x, rb_y = anim_frames.body_rect(frame, sample.origin)
        table.append({"frame": number, "kind": "key" if number in sample.keys else "inbetween", "size": list(frame.size), "origin": list(sample.origin), "delay": sample.delay_ms,
                      "lt": [lt_x, lt_y], "rb": [rb_x, rb_y], "head": [0, -94]})
        frames.append(frame)
    (sample.folder / "frame_table.json").write_text(json.dumps(table, indent=2), encoding="utf-8")
    cell = sample.canvas * 2
    for name, row in (("preview_new", frames), ("preview_original_attack1", original)):
        sheet = Image.new("RGBA", (cell * len(row), cell), (200, 200, 200, 255))
        for i, frame in enumerate(row):
            sheet.alpha_composite(frame.resize((cell, cell), Image.NEAREST), (i * cell, 0))
        sheet.save(sample.folder / f"{name}.png")
    print(f"{sample.mob_id}: {len(frames)} frames, feet on row {feet_y}", flush=True)


if __name__ == "__main__":
    stage, mob_id = sys.argv[1], sys.argv[2]
    {"sources": extract_sources, "keys": make_keys, "inters": make_inbetweens, "assemble": assemble}[stage](SAMPLES[mob_id])
