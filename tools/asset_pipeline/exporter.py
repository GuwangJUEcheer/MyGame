"""Export bitmaps / shapes / sprites from SWFs with JPEXS FFDec, only for SWFs not yet exported."""
from __future__ import annotations

import os
import shutil
import subprocess
from dataclasses import dataclass, field
from pathlib import Path

from .config import PipelinePaths
from .export_store import ExportStore


@dataclass(frozen=True)
class ExportKind:
    name: str
    ffdec_format: str
    ffdec_item: str
    manifest_column: str  # the SWF is only exported when this tag count is above zero


EXPORT_KINDS = {kind.name: kind for kind in (
    ExportKind("images", "image:png", "image", "bitmaps"),
    ExportKind("shapes", "shape:svg", "shape", "shapes"),
    ExportKind("sprites", "sprite:png", "sprite", "sprites"),
    ExportKind("movieclips", "sprite:gif", "sprite", "sprites"),
)}


@dataclass
class ExportReport:
    exported_swfs: int = 0
    skipped_swfs: int = 0
    files: int = 0
    failures: list[str] = field(default_factory=list)


def state_key(kind: ExportKind, row: dict) -> str:
    return f"{kind.name}|{row['path']}"


def stage_swfs(rows: list[dict], swf_root: Path, staging: Path) -> None:
    for row in rows:
        target = staging / Path(row["path"]).name
        try:
            os.link(swf_root / row["path"], target)
        except OSError:
            shutil.copy2(swf_root / row["path"], target)


def run_ffdec(paths: PipelinePaths, kind: ExportKind, staging: Path, output: Path, log: Path) -> int:
    command = [paths.find_java(), "-Xmx2g", "-Djava.awt.headless=true", "-jar", str(paths.ffdec_jar),
               "-format", kind.ffdec_format, "-export", kind.ffdec_item, str(output), str(staging)]
    log.parent.mkdir(parents=True, exist_ok=True)
    with log.open("wb") as handle:
        return subprocess.run(command, stdout=handle, stderr=subprocess.STDOUT).returncode


def export_category(paths: PipelinePaths, store: ExportStore, kind: ExportKind, category: str,
                    rows: list[dict], report: ExportReport) -> None:
    work = paths.cache_dir / "ffdec" / kind.name / category
    shutil.rmtree(work, ignore_errors=True)
    staging, output = work / "in", work / "out"
    staging.mkdir(parents=True)
    output.mkdir()
    stage_swfs(rows, paths.swf_root, staging)
    code = run_ffdec(paths, kind, staging, output, paths.cache_dir / "logs" / f"{kind.name}_{category}.log")
    if code != 0:
        report.failures.append(f"{kind.name}/{category}: FFDec exit code {code}")
        return
    for row in rows:
        folder = output / Path(row["path"]).name
        if folder.is_dir():
            report.files += store.ingest_tree(f"{kind.name}/{category}/{folder.name}/", folder, move=True)
        store.swf_state[state_key(kind, row)] = row["sha1"]
        report.exported_swfs += 1
    shutil.rmtree(work, ignore_errors=True)


def export_resources(paths: PipelinePaths, rows: list[dict], kind_names: list[str], force: bool = False) -> ExportReport:
    store, report = ExportStore(paths), ExportReport()
    for kind in (EXPORT_KINDS[name] for name in kind_names):
        wanted = [r for r in rows if r.get(kind.manifest_column, 0) > 0 and "parse_error" not in r]
        pending = [r for r in wanted if force or store.swf_state.get(state_key(kind, r)) != r["sha1"]]
        report.skipped_swfs += len(wanted) - len(pending)
        for category in sorted({r["category"] for r in pending}):
            export_category(paths, store, kind, category, [r for r in pending if r["category"] == category], report)
            store.save()
    store.save()
    return report
