"""The 大蛇丸分身 (2200001 and 2200055): 100 life, and the album cards they drop come five of each (the same cards, the same chances).

Both live in the editor project (www/editor_workspace/project.json):
  - overrides/monster_templates/<clone>/info/maxHP. A boss is cut to BOSS_STAT_PERCENT of its authored life, so the authored value
    is raised until 100 is what the player meets.
  - overrides/balance_rules/monster_drops/dropOverrides/<clone>: the card rows' count. Rows are tagged SOURCE_AFTER once
    multiplied, so a second run changes nothing.

Run with --apply to write; the project file is backed up as project.json.bak-clone first.
"""
from __future__ import annotations

import argparse
import json
import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import fake_flash_server as server  # noqa: E402

PROJECT = Path(__file__).resolve().parents[2] / 'www/editor_workspace/project.json'
CLONES = ('2200001', '2200055')
LIFE = 100
FIRST_CARD, LAST_CARD = 12_100_000, 12_100_224
FACTOR = 5
SOURCE_BEFORE = 'designed-orochimaru-clone-v4'
SOURCE_AFTER = 'designed-orochimaru-clone-v4-cards-x5'


def authored_life() -> int:
    """The life to author so that the boss cut leaves exactly LIFE."""
    authored = -(-LIFE * 100 // server.BOSS_STAT_PERCENT)
    if authored * server.BOSS_STAT_PERCENT // 100 != LIFE:
        raise ValueError(f'no authored life is cut to exactly {LIFE}')
    return authored


def set_life(project: dict) -> None:
    for clone in CLONES:
        project['overrides']['monster_templates'][clone]['info']['maxHP'] = authored_life()


def multiply_cards(project: dict) -> int:
    """Multiply the count of every card row of the clones; returns how many rows changed."""
    overrides = project['overrides']['balance_rules']['monster_drops']['dropOverrides']
    changed = 0
    for clone in CLONES:
        for row in overrides[clone]:
            if FIRST_CARD <= row['itemId'] <= LAST_CARD and row.get('source') == SOURCE_BEFORE:
                row['count'] *= FACTOR
                row['source'] = SOURCE_AFTER
                changed += 1
    return changed


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    project = json.loads(PROJECT.read_text(encoding='utf-8'))
    set_life(project)
    changed = multiply_cards(project)
    print('authored life', authored_life(), '| card rows changed', changed)
    if apply:
        shutil.copy(PROJECT, PROJECT.with_name('project.json.bak-clone'))
        PROJECT.write_text(json.dumps(project, ensure_ascii=False, indent=2), encoding='utf-8')
        print('applied')


if __name__ == '__main__':
    main()
