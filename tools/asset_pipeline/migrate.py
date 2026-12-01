"""Bring an earlier flat export (<kind>/<category>/<swf>.swf/<file>) into the de-duplicated export store."""
from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path

from .config import PipelinePaths
from .export_store import ExportStore
from .exporter import EXPORT_KINDS, state_key


@dataclass
class MigrationReport:
    source_files: dict[str, int] = field(default_factory=dict)
    stored_files: int = 0
    duplicate_files: int = 0
    unknown_swfs: list[str] = field(default_factory=list)


def count_files(directory: Path) -> int:
    return sum(1 for p in directory.rglob("*") if p.is_file())


def migrate_exports(paths: PipelinePaths, source: Path, rows: list[dict], progress=print) -> MigrationReport:
    store, report = ExportStore(paths), MigrationReport()
    rows_by_path = {row["path"]: row for row in rows}
    for kind in EXPORT_KINDS.values():
        kind_dir = source / kind.name
        if not kind_dir.is_dir():
            continue
        report.source_files[kind.name] = count_files(kind_dir)
        for category_dir in sorted(p for p in kind_dir.iterdir() if p.is_dir()):
            for swf_dir in sorted(p for p in category_dir.iterdir() if p.is_dir()):
                store.ingest_tree(f"{kind.name}/{category_dir.name}/{swf_dir.name}/", swf_dir, move=False)
                row = rows_by_path.get(f"{category_dir.name}/{swf_dir.name}")
                if row:
                    store.swf_state[state_key(kind, row)] = row["sha1"]
                else:
                    report.unknown_swfs.append(f"{category_dir.name}/{swf_dir.name}")
            progress(f"  migrated {kind.name}/{category_dir.name}")
        store.save()
    report.duplicate_files = sum("alias_of" in e for e in store.files.values())
    report.stored_files = len(store.files) - report.duplicate_files
    return report
