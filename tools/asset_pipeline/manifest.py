"""Build and store the resource manifest (one row per SWF), refreshing only the SWFs that changed."""
from __future__ import annotations

import csv
import json
from collections import defaultdict

from .config import PipelinePaths
from .swf_scanner import ScanResult, StatCache, describe_file, scan_swf_tree


def load_manifest(paths: PipelinePaths) -> list[dict]:
    if not paths.manifest_json.exists():
        return []
    return json.loads(paths.manifest_json.read_text(encoding="utf-8"))


def refresh_manifest(paths: PipelinePaths) -> tuple[list[dict], ScanResult]:
    previous = load_manifest(paths)
    scan = scan_swf_tree(paths, previous)
    kept = set(scan.unchanged)
    rows = [row for row in previous if row["path"] in kept]
    rows += [describe_file(paths.swf_root, paths.swf_root / relative) for relative in scan.added + scan.changed]
    rows.sort(key=lambda row: row["path"])
    return rows, scan


def duplicate_groups(rows: list[dict]) -> list[dict]:
    by_hash: dict[str, list[dict]] = defaultdict(list)
    for row in rows:
        by_hash[row["sha1"]].append(row)
    groups = [
        {"sha1": sha1, "size_bytes": group[0]["size_bytes"], "paths": [row["path"] for row in group]}
        for sha1, group in by_hash.items() if len(group) > 1
    ]
    return sorted(groups, key=lambda g: (-g["size_bytes"] * (len(g["paths"]) - 1), g["paths"][0]))


def write_manifest(paths: PipelinePaths, rows: list[dict], scan: ScanResult) -> None:
    paths.manifest_dir.mkdir(parents=True, exist_ok=True)
    paths.manifest_json.write_text(json.dumps(rows, ensure_ascii=False, indent=1), encoding="utf-8")
    columns = list(dict.fromkeys(key for row in rows for key in row))
    with (paths.manifest_dir / "resource_manifest.csv").open("w", newline="", encoding="utf-8-sig") as handle:
        writer = csv.DictWriter(handle, fieldnames=columns)
        writer.writeheader()
        writer.writerows({k: ";".join(v) if isinstance(v, list) else v for k, v in row.items()} for row in rows)
    (paths.manifest_dir / "swf_duplicates.json").write_text(
        json.dumps(duplicate_groups(rows), ensure_ascii=False, indent=1), encoding="utf-8")
    StatCache(paths).save(scan.stats)
