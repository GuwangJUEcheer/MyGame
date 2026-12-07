"""Take the manual-only 宇智波鼬现身 event (monster event 17, add_itachi_showcase_event.py) out of the live GameData.

Run with --apply to write; stop the game server first and start it again afterwards.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent)]
import build_fire_temple_gameplay as story  # noqa: E402
import patch_skill_effects_gamedata as skill_effects  # noqa: E402
from patch_tsuchikage_model import fields, put, unpack  # noqa: E402

LIVE = story.LIVE
ADDED_MARKER = 'itachi-showcase-event-v1'
REMOVED_MARKER = 'itachi-showcase-event-removed-v1'
EVENT_ID = '17'


def remove_event(huodong) -> None:
    events = unpack(fields(huodong)['monster'])
    if EVENT_ID not in fields(events):
        raise ValueError('The event is not there')
    events.dynamic = [(key, value) for key, value in events.dynamic if key != EVENT_ID]
    put(huodong, 'monster', story.pack(events))


def rehash(game_data: Path, manifest_path: Path) -> str:
    manifest = json.loads(manifest_path.read_text(encoding='utf-8'))
    manifest['runtimeGameDataSha256'] = hashlib.sha256(game_data.read_bytes()).hexdigest()
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    return manifest['runtimeGameDataSha256']


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    game_data, manifest_path = LIVE / 'dat/GameData.dat', LIVE / 'nya211-gamedata-authority.json'
    node = story.amf.Parser(game_data.read_bytes()).value()
    remove_event(fields(node)['Huodong'])
    data = story.amf.write(node)
    if not apply:
        print('validated; use --apply to write')
        return
    game_data.write_bytes(data)
    skill_effects.patch_game_data(game_data)
    skill_effects.patch_game_data(game_data)
    manifest = json.loads(manifest_path.read_text(encoding='utf-8'))
    manifest['projectOverlays'] = [m for m in manifest['projectOverlays'] if m != ADDED_MARKER] + [REMOVED_MARKER]
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('sha256', rehash(game_data, manifest_path))


if __name__ == '__main__':
    main()
