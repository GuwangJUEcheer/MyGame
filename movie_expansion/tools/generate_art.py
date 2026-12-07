"""Paint everything the seven movie dungeons need, in parallel, within the budget: monster sheets, tile textures and map layers (the skies are gradients drawn by code).

    python generate_art.py [movie_key ...]     no keys = all; existing pictures (cache hits) cost nothing

Writes movie_expansion/<movie>/art_manifest.json: label -> cache file. Failures are listed at the end and do not stop the others.
"""
from __future__ import annotations

import json
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import movies as M                                  # noqa: E402
from extract_mob_refs import frames_of              # noqa: E402
from seedream import ROOT, generate                 # noqa: E402

GAME = ROOT.parent
STYLE_REFERENCE = ROOT / "references" / "mob_1000110_sheet.png"
LAYER_SIZE, TILE_SIZE = (2560, 1440), (2304, 1728)
MOB_SIZE, BOSS_SIZE = (2048, 1456), (2048, 2048)
LAYER_STYLE = ("A layer of a 2D side-scrolling online-game background, soft hand-painted game art exactly like the reference: gentle painterly shading, simple shapes, "
               "soft edges, NO black outlines, NO perspective or depth, seen flat from the front, no characters, no text, no watermark. ")
GREEN = " Paint it on a plain, flat, pure bright-green screen background (like a green screen) with no green anywhere in the scenery itself."
LAYER_KIND = {
    "far": "The far layer: a distant panorama strip across the middle of the picture that fades into haze at its bottom edge, flat and soft, lots of empty green space above and below it. ",
    "mid": "The middle layer: a wide strip of nearer scenery in the lower half of the picture, a little more detailed than the far layer, flat bottom edge, empty green space above it. ",
    "near": "The near layer: a low strip along the bottom of the picture with foreground details, flat bottom edge, empty green space above it, details only in the lowest fifth. ",
}
LAYER_REFERENCE = {"far": ("Back_bozhiguo_back_1", "swf/Back/Back_bozhiguo_back_1.swf"), "mid": ("Back_grassySoil_back_2", "swf/Back/Back_grassySoil_back_2.swf"),
                   "near": ("Back_grassySoil_back_6", "swf/Back/Back_grassySoil_back_6.swf")}
TILE_STYLE = "Hand-painted cartoon game tileset art in a clean, bright, slightly chunky side-scrolling platformer style, no characters, no text, no watermark. "
BOSS_ATTACKS = ("a heavy melee strike: wind-up, strike, impact, recover", "casting a signature ninja technique with both hands: gather power, cast, release, recover")


def tile_prompts(material: str) -> dict[str, str]:
    return {
        "top": TILE_STYLE + f"A wide horizontal strip of the top of a floating ledge made of {material}, seen straight from the side: a bumpy lighter top surface layer on top of the solid material below it, "
                            "soft shadows and a few thin cracks. The strip runs the whole width of the picture, left to right, and looks the same at both ends so it can repeat; it is about one quarter of the "
                            "picture high and sits in the middle. Everything above its top edge is pure flat green.",
        "under": TILE_STYLE + f"A wide horizontal strip of the underside of a floating ledge made of {material}, seen straight from the side: the darker bottom of the ledge with short hanging "
                              "jagged pieces of different lengths along the bottom edge, running the whole width of the picture, left to right, looking the same at both ends so it can repeat; about one fifth "
                              "of the picture high, in the middle. Everything below the hanging pieces is pure flat green.",
        "fill": TILE_STYLE + f"A flat seamless texture of blocks of {material} with thin cracks and a few worn patches, filling the whole picture edge to edge, no border, no perspective, "
                             "the same at all four edges so it can repeat.",
    }


def layer_reference(kind: str) -> Path:
    name, relative = LAYER_REFERENCE[kind]
    target = ROOT / "references" / f"{name}.png"
    if not target.exists():
        frames = frames_of(GAME / "www" / "act_web_nya_208_isolated" / relative)
        frames[max(frames, key=lambda k: frames[k].width * frames[k].height)].convert("RGB").save(target)
    return target


def sheet_prompt(sheet: M.SheetSpec) -> tuple[str, tuple[int, int]]:
    if sheet.kind == "boss":
        return M.GRID_BOSS + M.STYLE + sheet.character + " " + M.boss_notes(*BOSS_ATTACKS), BOSS_SIZE
    rows = M.ROWS_MOB[sheet.action_notes if sheet.action_notes in M.ROWS_MOB else "humanoid"]
    return M.GRID_MOB + M.STYLE + sheet.character + " " + rows, MOB_SIZE


def jobs_for(movie: M.MovieSpec) -> list:
    jobs = []
    for sheet in movie.sheets:
        if sheet.character:                               # movie 5's three sheets exist already (their character text is empty here)
            prompt, size = sheet_prompt(sheet)
            jobs.append((f"sheet:{sheet.key}", sheet.key, prompt, size, [STYLE_REFERENCE]))
    for kind, prompt in tile_prompts(movie.tile_style).items():
        jobs.append((f"tile:{kind}", f"{movie.key}_tile_{kind}", prompt, TILE_SIZE, []))
    for number, game_map in enumerate(movie.maps, start=1):
        for layer in ("far", "mid", "near"):
            prompt = LAYER_STYLE + LAYER_KIND[layer] + f"Scenery: {getattr(game_map, layer)}." + GREEN
            jobs.append((f"layer:map{number}-{layer}", f"{movie.key}_map{number}_{layer}", prompt, LAYER_SIZE, [layer_reference(layer)]))
    return jobs


def main() -> None:
    keys = sys.argv[1:] or [movie.key for movie in M.MOVIES]
    work, results = [], {}
    for movie in M.MOVIES:
        if movie.key in keys:
            manifest = ROOT / movie.key / "art_manifest.json"
            results[movie.key] = json.loads(manifest.read_text(encoding="utf-8")) if manifest.exists() else {}
            work.extend((movie.key, job) for job in jobs_for(movie))
    failures = []

    def run(item):
        key, (label, name, prompt, size, references) = item
        try:
            results[key][label] = str(generate(name, prompt, size, references).relative_to(ROOT))
            print("ok", name, flush=True)
        except Exception as exc:
            failures.append((name, str(exc)[:200]))
            print("FAILED", name, str(exc)[:160], flush=True)

    with ThreadPoolExecutor(max_workers=6) as pool:
        list(pool.map(run, work))
    for key, done in results.items():
        (ROOT / key).mkdir(exist_ok=True)
        (ROOT / key / "art_manifest.json").write_text(json.dumps(done, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("failures:", failures)


if __name__ == "__main__":
    main()
