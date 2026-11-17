"""The 须佐能乎 of 宇智波鼬, 宇智波佐助 and 宇智波斑, twice as big as before and about four times the body.

  宇智波鼬  (2100027)  orange 十拳剑 Susanoo, 250 -> 500 pixels tall
  宇智波佐助 (5200202)  purple Susanoo, 2.2 -> 4.4 times his body height
  宇智波斑  (5400099)  had none: the purple Susanoo behind him now, 4.4 times his body height,
                       in a bundle of his own (Mob_5400099), the original 斑 art stays untouched

Each body is recomposed from its original pictures, so the script can be run again with other sizes.
Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_boss_second_phases as itachi_phase
import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
import rework_sasuke_boss as sasuke_phase
from add_boss_second_phases import compose, solid_bounds
from patch_tsuchikage_model import character_art, fields, obj, put, unpack

LIVE = story.LIVE
MARKER = 'bigger-susanoo-itachi-sasuke-madara-v1'
SASUKE_BACKUP = story.LIVE.parents[1] / 'backups/sasuke-boss-20261115-191014/GameData.dat'

ITACHI_SUSANOO_HEIGHT = 500
BODY_MULTIPLE = 4.4                     # Susanoo height / body height, for 佐助 and 斑
MADARA, MADARA_ART, MADARA_BUNDLE = 5400099, 5400098, 'Mob_5400099'
MADARA_ANIMATIONS = ('stand', 'move', 'jump', 'hit1', 'die1', 'attack1', 'attack2', 'attack3')


# --- 宇智波鼬 ---------------------------------------------------------------------------

def enlarge_itachi(root) -> dict:
    """Recompose phase two from Itachi's own art; returns the new pictures by class name."""
    itachi_phase.SUSANOO_HEIGHT = ITACHI_SUSANOO_HEIGHT
    mobs = root['Mob']
    template = story.clone(unpack(fields(mobs)[str(itachi_phase.ITACHI_ART_TEMPLATE)]))
    pictures = itachi_phase.build_itachi_art(root, template)
    record = unpack(fields(mobs)[str(itachi_phase.ITACHI_PHASE_TWO)])
    for animation in itachi_phase.ANIMATIONS:
        if animation in fields(template):
            put(record, animation, fields(template)[animation])
    put(mobs, str(itachi_phase.ITACHI_PHASE_TWO), story.pack(record))
    return pictures


# --- 宇智波佐助, phase three ------------------------------------------------------------

def enlarge_sasuke(root) -> dict:
    """Phase three recomposed from the animations as they were before the Susanoo was added."""
    sasuke_phase.SUSANOO_TO_BODY_HEIGHT = BODY_MULTIPLE
    original = story.amf.Parser(SASUKE_BACKUP.read_bytes()).value()
    original_record = unpack(fields(fields(original)['Mob'])[str(sasuke_phase.PHASE_THREE)])
    pictures = sasuke_phase.add_susanoo_art(root, original_record)
    mobs = root['Mob']
    record = unpack(fields(mobs)[str(sasuke_phase.PHASE_THREE)])
    for animation in sasuke_phase.ANIMATIONS:
        put(record, animation, fields(original_record)[animation])
    put(mobs, str(sasuke_phase.PHASE_THREE), story.pack(record))
    return pictures


# --- 宇智波斑 ---------------------------------------------------------------------------

def madara_frame(frame, picture, auras, position: int, strength: float, number: int):
    """One frame of 斑 in front of the Susanoo: its new record and picture."""
    origin = fields(fields(frame)['origin'])
    composed, (origin_x, origin_y) = compose(picture, (origin['x'], origin['y']),
                                             auras[position % len(auras)], strength)
    crop_left, crop_top, crop_right, crop_bottom = composed.getchannel('A').getbbox()
    composed = composed.crop((crop_left, crop_top, crop_right, crop_bottom))
    origin_x, origin_y = origin_x - crop_left, origin_y - crop_top
    class_name = f'{MADARA_BUNDLE}_f{number}'
    record = story.clone(frame)
    put(record, 'value', obj(swfName=MADARA_BUNDLE, className=class_name))
    put(record, 'origin', obj(x=origin_x, y=origin_y))
    if 'lt' in fields(record):
        left, top, right, bottom = solid_bounds(composed)
        put(record, 'lt', obj(x=left - origin_x, y=top - origin_y))
        put(record, 'rb', obj(x=right - origin_x, y=bottom - origin_y))
        head_x = fields(fields(record)['head'])['x'] if 'head' in fields(record) else 0
        put(record, 'head', obj(x=head_x, y=top - origin_y + sasuke_phase.HEAD_MARGIN))
    return composed, record, class_name


def add_madara_susanoo(root) -> dict:
    """斑 recomposed over the purple Susanoo into the new bundle; returns the pictures by class name."""
    sasuke_phase.SUSANOO_TO_BODY_HEIGHT = BODY_MULTIPLE
    mobs = root['Mob']
    record = unpack(fields(mobs)[str(MADARA)])
    art = character_art((LIVE / f'swf/Mob/Mob_{MADARA_ART}.swf').read_bytes())
    first = fields(fields(fields(record)['stand'])['0'])
    body = art[fields(first['value'])['className']].getchannel('A').getbbox()
    auras = sasuke_phase.aura_frames(root, body[3] - body[1])
    pictures = {}
    for animation in MADARA_ANIMATIONS:
        frames = fields(fields(record)[animation])
        rebuilt = {}
        for position, key in enumerate(sorted(frames, key=int)):
            strength = 1 - position / len(frames) if animation == sasuke_phase.FADE_ANIMATION else 1
            old = fields(fields(frames[key])['value'])['className']
            composed, new_record, class_name = madara_frame(frames[key], art[old], auras, position,
                                                            strength, len(pictures))
            rebuilt[key] = new_record
            pictures[class_name] = composed
        put(record, animation, obj(**rebuilt))
    put(mobs, str(MADARA), story.pack(record))
    return pictures


# --- assembling -------------------------------------------------------------------------

def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already enlarged')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    pictures = {
        'itachi': enlarge_itachi(root),
        'sasuke': enlarge_sasuke(root),
        'madara': add_madara_susanoo(root),
    }
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, pictures


def install_art(pictures) -> None:
    folder = LIVE / 'swf/Mob'
    itachi_phase.install_art(pictures['itachi'])
    (folder / f'{sasuke_phase.ART_BUNDLE}.swf').write_bytes(sasuke_phase.build_art_swf(pictures['sasuke']))
    (folder / f'{MADARA_BUNDLE}.swf').write_bytes(bundles.compile_swf(MADARA_BUNDLE, pictures['madara']))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, pictures = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], {name: len(group) for name, group in pictures.items()})
    if not apply:
        print('validated; use --apply to write')
        return
    install_art(pictures)
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
