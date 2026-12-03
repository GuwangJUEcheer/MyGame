"""The 一阶 Susanoo skeleton (face 10000091) repainted whole: the first painting was cut off by the frame (flames, shoulders, hands, ribs), so the figure is
painted again zoomed out inside its frame (generate_susanoo_art.py zoom-out) and shown a little smaller than before, with nothing faded at the edges.

Only the skeleton changes; the other forms keep what redraw_susanoo_full_body.py wrote. Run with --apply to write the live files (stop the server first).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'movie_expansion/tools'))
import build_fire_temple_gameplay as story
import redraw_susanoo_full_body as redraw
import swf_writer
from patch_tsuchikage_model import fields, put, unpack

LIVE = story.LIVE
MARKER = 'susanoo-bones-whole-v1'
FORM = 'bones'
FACE = redraw.FORMS[FORM]
FIGURE_HEIGHT = 360        # the whole painted figure, flames included, in pixels (the cut-off one was 320 with the torso filling it, so the torso is a little smaller now)
ANCHOR_DEPTH = 0.72        # the avatar's origin, as far down the figure as before relative to its torso (the figure now has flames above and below it)


def patch(raw: bytes, manifest: dict):
    if MARKER in manifest.get('projectOverlays', ()):
        raise ValueError('Already redrawn')
    redraw.bundles.compile_swf = lambda bundle, pictures: swf_writer.build_swf(pictures)      # no Flex compiler needed: one bitmap and one class per picture
    redraw.EDGE_FADE[FORM] = (0.0, 0.0)
    redraw.FIGURE_HEIGHT[FORM] = FIGURE_HEIGHT
    redraw.ANCHOR_DEPTH[FORM] = ANCHOR_DEPTH
    node = story.amf.Parser(raw).value()
    faces = fields(node)['M_Char']
    record = unpack(fields(faces)[str(FACE)])
    swf = redraw.paint_face(record, FORM, f'Char_{FACE}')
    put(faces, str(FACE), story.pack(record))
    data = story.amf.write(node)
    result = json.loads(json.dumps(manifest))
    result['runtimeGameDataSha256'] = hashlib.sha256(data).hexdigest()
    result['projectOverlays'].append(MARKER)
    return data, result, swf


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    manifest_path = LIVE / 'nya211-gamedata-authority.json'
    data, manifest, swf = patch((LIVE / 'dat/GameData.dat').read_bytes(), json.loads(manifest_path.read_text(encoding='utf-8')))
    print('sha256', manifest['runtimeGameDataSha256'], 'swf bytes', len(swf))
    if not apply:
        print('validated; use --apply to write')
        return
    (LIVE / f'swf/Char/Char_{FACE}.swf').write_bytes(swf)
    (LIVE / 'dat/GameData.dat').write_bytes(data)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('applied')


if __name__ == '__main__':
    main()
