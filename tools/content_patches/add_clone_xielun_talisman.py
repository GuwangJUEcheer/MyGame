"""The 大蛇丸分身 (2200001 and 2200055) also drop 99 写轮眼灵符, every time and not bound.

The drop table lives in the editor project (www/editor_workspace/project.json):
overrides/balance_rules/monster_drops/dropOverrides/<clone>. The new row is tagged SOURCE, so a second run adds nothing.

Run with --apply to write; the project file is backed up as project.json.bak-clone-talisman first.
"""
from __future__ import annotations

import argparse
import json
import shutil
from pathlib import Path

PROJECT = Path(__file__).resolve().parents[2] / 'www/editor_workspace/project.json'
CLONES = ('2200001', '2200055')
TALISMAN_ID, TALISMAN_COUNT = 16_000_037, 99  # 写轮眼灵符
SOURCE = 'designed-orochimaru-clone-talisman-v1'


def talisman_row() -> dict:
    return {'itemId': TALISMAN_ID, 'count': TALISMAN_COUNT, 'prob10000': 10_000, 'bind': False, 'source': SOURCE}


def add_talisman(project: dict) -> int:
    """Add the talisman row to every clone that lacks it; returns how many clones changed."""
    overrides = project['overrides']['balance_rules']['monster_drops']['dropOverrides']
    changed = 0
    for clone in CLONES:
        if not any(row.get('source') == SOURCE for row in overrides[clone]):
            overrides[clone].append(talisman_row())
            changed += 1
    return changed


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    apply = parser.parse_args().apply
    project = json.loads(PROJECT.read_text(encoding='utf-8'))
    print('clones changed', add_talisman(project))
    if apply:
        shutil.copy(PROJECT, PROJECT.with_name('project.json.bak-clone-talisman'))
        PROJECT.write_text(json.dumps(project, ensure_ascii=False, indent=2), encoding='utf-8')
        print('applied')


if __name__ == '__main__':
    main()
