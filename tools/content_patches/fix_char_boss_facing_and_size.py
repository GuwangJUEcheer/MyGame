"""Bosses built from player-model (Char) art stood too tall and faced right, away from the player.

Monsters face LEFT by default, so every Char-built boss is redrawn mirrored, and scaled to a standing height
that fits beside the other bosses (the models were 1.8x, up to 209 px against 110-125 px for the rest).

Run with --apply to write the live files (a backup must already exist).
"""
from __future__ import annotations

import argparse
import hashlib
import json

import add_five_kage_battlefield as battlefield
import add_four_war_zone as zone
import add_hidden_mist_village as mist
import add_nine_tails_chaos as bundles
import build_fire_temple_gameplay as story
from PIL import Image

from patch_tsuchikage_model import character_art, fields, put, unpack

LIVE = story.LIVE
MARKER = 'char-boss-facing-and-size-v1'
BOSS_HEIGHT = 135             # the standing height of a Kage-class boss, in pixels
CHAR_BOSSES = {               # template id -> transform-card model
    2100052: 10_000_025,      # 干柿鬼鲛
    2100072: 10_000_009,      # 纲手 (the world 纲手 shares this art)
    2100073: 10_000_007,      # 我爱罗 (the world 我爱罗 shares this art)
    2100083: 10_000_076,      # 世界雷影
    2100084: 10_000_054,      # 世界水影
    2100090: 10_000_018,      # 橙面具带土
    2100091: 10_000_204,      # 白面具带土
}


def mirrored_frames(face, animation: str, pictures: dict):
    """The model's frames of one animation, each picture flipped left-to-right with its origin."""
    source = []
    for class_name, origin in mist.char_frames(face, animation):
        pictures[class_name] = pictures[class_name].transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        source.append((class_name, dict(x=pictures[class_name].width - origin['x'], y=origin['y'])))
    return source


def standing_height(face, pictures: dict) -> int:
    class_name = mist.char_frames(face, 'stand')[0][0]
    return pictures[class_name].getchannel('A').getbbox()[3] - pictures[class_name].getchannel('A').getbbox()[1]


def redraw(root, template_id: int, model_face: int) -> dict:
    record = unpack(fields(root['Mob'])[str(template_id)])
    face = unpack(fields(root['M_Char'])[str(model_face)])
    pictures = character_art((LIVE / f'swf/Char/Char_{model_face}.swf').read_bytes())
    mist.fill_missing_frames(face, pictures, battlefield.CHAR_ANIMATIONS.values())
    scale = BOSS_HEIGHT / standing_height(face, pictures)
    bundle, made = f'Mob_{template_id}', {}
    for animation, char_animation in battlefield.CHAR_ANIMATIONS.items():
        source = mirrored_frames(face, char_animation, pictures)
        rebuilt, new = bundles.rebuild_animation(fields(fields(record)[animation]), animation, source, pictures, scale, bundle, len(made))
        put(record, animation, rebuilt)
        made.update(new)
    put(root['Mob'], str(template_id), story.pack(record))
    return {f'swf/Mob/{bundle}.swf': bundles.compile_swf(bundle, made)}


def redraw_painted_obito(root) -> dict:
    """The painted 六道带土 is as tall as the rest of the bosses too."""
    version = next(v for v in zone.OBITO_VERSIONS if v.stem)
    record = unpack(fields(root['Mob'])[str(version.template_id)])
    zone.SHEET_BODY_HEIGHT = BOSS_HEIGHT + 15
    swfs = zone.sheet_art(record, version)
    put(root['Mob'], str(version.template_id), story.pack(record))
    return swfs


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already fixed')
    node = story.amf.Parser(raw).value()
    root = fields(node)
    swfs = {}
    for template_id, model_face in CHAR_BOSSES.items():
        swfs.update(redraw(root, template_id, model_face))
    swfs.update(redraw_painted_obito(root))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swfs


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    raw = (LIVE / 'dat/GameData.dat').read_bytes()
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swfs = patch(raw, json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], len(swfs), 'swfs')
    if not apply:
        print('validated; use --apply to write')
        return
    for relative, body in swfs.items():
        (LIVE / relative).write_bytes(body)
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
