"""A reference library of the game's own skill effect pictures, sorted by element and with the duplicates taken out.

Only the original skills are read (skill id below 9000, or the seven-digit 1001001-4001xxx elemental ones; 加具土命 3206 is left out as it was painted by a model). Every picture of every effect swf is
looked at, tiny ones are dropped, and a picture is kept only if no kept picture is the same (exact copy) or looks the same (near copy). Per skill at most
FRAMES_PER_SKILL of the biggest distinct pictures stay. The library is written to output/imagegen/effect-library/<element>/ with an index.json; the
painting scripts take their style references from it (see references_for).

Run:  python build_effect_reference_library.py
"""
from __future__ import annotations

import glob
import hashlib
import json
import os
from collections import defaultdict
from pathlib import Path

import numpy as np
from PIL import Image

import build_fire_temple_gameplay as story
from gen_gear_icons import decode_bitmap
from patch_tsuchikage_model import read_swf

ROOT = Path(__file__).resolve().parents[2]            # the game folder (story.LIVE is its www/act_web_nya_208_isolated)
LIBRARY = ROOT / 'output/imagegen/effect-library'
SKILL_DIR = story.LIVE / 'swf/Skill'
MIN_SIDE = 64                 # smaller pictures are too small to teach a style
FRAMES_PER_SKILL = 2
# of 256 bits: pictures of the SAME skill that differ in no more bits than the first number are frames of one animation; of two different skills, the second
SAME_SKILL_NEAR_BITS, OTHER_SKILL_NEAR_BITS = 40, 12
ELEMENT_BY_NAME_PREFIX = {'火遁': 'fire', '水遁': 'water', '风遁': 'wind', '雷遁': 'thunder', '土遁': 'earth', '木遁': 'wood'}
ELEMENT_BY_FAMILY = {1_001: 'fire', 2_001: 'water', 3_001: 'thunder', 4_001: 'wind'}      # skill id // 1000
EXCLUDED = {3_206}


def element_of(skill_id: int, name: str) -> str:
    for prefix, element in ELEMENT_BY_NAME_PREFIX.items():
        if name.startswith(prefix):
            return element
    return ELEMENT_BY_FAMILY.get(skill_id // 1_000, 'other')


def fingerprint(picture: Image.Image) -> np.ndarray:
    """16 x 16 brightness of the picture over black, as bits: near copies share almost all of them."""
    on_black = Image.new('RGB', picture.size, (0, 0, 0))
    on_black.paste(picture, mask=picture.getchannel('A'))
    small = np.asarray(on_black.convert('L').resize((16, 16), Image.Resampling.BILINEAR), dtype=np.float32)
    return (small > small.mean()).flatten()


def pictures_of(path: str) -> list[Image.Image]:
    try:
        _, tags = read_swf(open(path, 'rb').read())
    except Exception:
        return []
    found = []
    for code, payload in tags:
        if code in (20, 35, 36):
            try:
                found.append(decode_bitmap(code, payload)[1].convert('RGBA'))
            except Exception:
                continue
    return found


def native_skills(names: dict[int, str]) -> dict[int, str]:
    return {skill_id: name for skill_id, name in names.items()
            if (skill_id < 9_000 or 1_000_000 <= skill_id < 5_000_000) and skill_id not in EXCLUDED}


def build(names: dict[int, str]) -> dict:
    kept, seen_exact, seen_fingerprints = [], set(), []
    stats = defaultdict(int)
    for skill_id, name in sorted(native_skills(names).items()):
        files = [f for f in glob.glob(str(SKILL_DIR / f'Skill_*_{skill_id:07d}*.swf')) if '_icon' not in os.path.basename(f)]
        candidates = [(picture, os.path.basename(f)) for f in sorted(files) for picture in pictures_of(f)]
        candidates.sort(key=lambda item: -item[0].width * item[0].height)
        taken = 0
        for picture, source in candidates:
            stats['seen'] += 1
            if min(picture.size) < MIN_SIDE:
                stats['too small'] += 1
                continue
            digest = hashlib.sha1(picture.tobytes()).hexdigest()
            if digest in seen_exact:
                stats['exact copy'] += 1
                continue
            bits = fingerprint(picture)
            if any(int((bits != other).sum()) <= (SAME_SKILL_NEAR_BITS if owner == skill_id else OTHER_SKILL_NEAR_BITS) for owner, other in seen_fingerprints):
                stats['near copy'] += 1
                continue
            if taken >= FRAMES_PER_SKILL:
                stats['over the per-skill limit'] += 1
                continue
            seen_exact.add(digest)
            seen_fingerprints.append((skill_id, bits))
            taken += 1
            kept.append(dict(skill_id=skill_id, name=name, element=element_of(skill_id, name), source=source, size=list(picture.size), picture=picture))
    return dict(kept=kept, stats=dict(stats))


def write(result: dict) -> list[dict]:
    index = []
    for entry in result['kept']:
        folder = LIBRARY / entry['element']
        folder.mkdir(parents=True, exist_ok=True)
        number = sum(1 for item in index if item['skill_id'] == entry['skill_id'] and item['element'] == entry['element']) + 1
        relative = f"{entry['element']}/{entry['skill_id']}_{number}.png"
        entry['picture'].save(LIBRARY / relative)
        index.append({key: value for key, value in entry.items() if key != 'picture'} | dict(file=relative))
    (LIBRARY / 'index.json').write_text(json.dumps(index, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    return index


def references_for(element: str, count: int = 3) -> list[Path]:
    """The biggest `count` library pictures of an element, from different skills where possible (for the painting scripts)."""
    index = json.loads((LIBRARY / 'index.json').read_text(encoding='utf-8'))
    rows = sorted((row for row in index if row['element'] == element), key=lambda row: -row['size'][0] * row['size'][1])
    chosen, skills = [], set()
    for row in rows:
        if row['skill_id'] not in skills:
            chosen.append(LIBRARY / row['file'])
            skills.add(row['skill_id'])
        if len(chosen) == count:
            break
    return chosen


def main() -> None:
    import sys
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
    import fake_flash_server as game
    result = build(game.GAME_DATA_CATALOG.skill_names)
    index = write(result)
    per_element = defaultdict(int)
    for row in index:
        per_element[row['element']] += 1
    print('pictures looked at', result['stats'].pop('seen'), '| dropped:', result['stats'], '| kept', len(index))
    print('per element:', dict(per_element))
    print('library:', LIBRARY)


if __name__ == '__main__':
    main()



