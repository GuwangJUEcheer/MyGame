"""Integrity checks over the SWF tree, the manifest, the GameData links and the exported files."""
from __future__ import annotations

from collections import Counter
from dataclasses import dataclass

from .config import PipelinePaths
from .export_store import ExportStore
from .manifest import duplicate_groups, load_manifest
from .links import load_links
from .swf_scanner import scan_swf_tree

PNG_END = b"IEND\xaeB`\x82"
EXPECTED_FROM_MANIFEST = {"images": ("bitmaps", ".png"), "shapes": ("shapes", ".svg"), "movieclips": ("sprites", ".gif")}


@dataclass(frozen=True)
class Finding:
    level: str  # "error" | "warn" | "info"
    message: str


def check_manifest(paths: PipelinePaths, rows: list[dict]) -> list[Finding]:
    scan = scan_swf_tree(paths, rows)
    findings = [Finding("info", f"SWF tree vs manifest: {scan.summary()}")]
    if scan.dirty:
        findings.append(Finding("warn", "manifest is out of date; run `manifest` to refresh it"))
    broken = [r["path"] for r in rows if "parse_error" in r]
    findings.append(Finding("error" if broken else "info", f"{len(broken)} SWFs could not be parsed" + (f": {broken[:5]}" if broken else "")))
    return findings


def check_links(rows: list[dict], links: list[dict]) -> list[Finding]:
    known = {row["base_name"] for row in rows}
    dangling = sorted({(l["object_type"], l["object_id"], l["swf"]) for l in links if l["swf"] not in known})
    objects = Counter(l["object_type"] for l in links)
    return [
        Finding("info", f"{len(links)} links over {len(objects)} object types"),
        Finding("warn" if dangling else "info",
                f"{len(dangling)} references to SWFs missing locally (the game data names them, the files are absent)"
                + (f"; first: {dangling[:3]}" if dangling else "")),
    ]


def png_ok(data: bytes) -> bool:
    return data.startswith(b"\x89PNG") and data.endswith(PNG_END)


def gif_ok(data: bytes) -> bool:
    return data.startswith(b"GIF8")


def svg_ok(data: bytes) -> bool:
    return b"<svg" in data[:2000] and data.rstrip().endswith(b"</svg>")


FILE_CHECKS = {".png": png_ok, ".gif": gif_ok, ".svg": svg_ok}


def check_exports(paths: PipelinePaths, rows: list[dict]) -> list[Finding]:
    store = ExportStore(paths)
    if not store.files:
        return [Finding("warn", "no exported files indexed yet")]
    findings, corrupt, missing = [], [], []
    for key, entry in store.files.items():
        if "alias_of" in entry:
            if entry["alias_of"] not in store.files:
                missing.append(key)
            continue
        path = paths.exported_dir / key
        if not path.exists():
            missing.append(key)
        elif path.stat().st_size == 0 or not FILE_CHECKS.get(path.suffix.lower(), lambda _: True)(path.read_bytes()):
            corrupt.append(key)
    aliases = sum("alias_of" in e for e in store.files.values())
    findings.append(Finding("info", f"{len(store.files)} exported files indexed; {len(store.files) - aliases} stored, {aliases} duplicates stored once"))
    findings.append(Finding("error" if missing else "info", f"{len(missing)} indexed files missing on disk" + (f": {missing[:3]}" if missing else "")))
    findings.append(Finding("error" if corrupt else "info", f"{len(corrupt)} corrupt files" + (f": {corrupt[:3]}" if corrupt else "")))
    for kind, (column, suffix) in EXPECTED_FROM_MANIFEST.items():
        expected = sum(r.get(column, 0) for r in rows if "parse_error" not in r)
        actual = sum(1 for k in store.files if k.startswith(f"{kind}/") and k.lower().endswith(suffix))
        level = "info" if expected == actual else "warn"
        findings.append(Finding(level, f"{kind}: {actual} exported vs {expected} expected from manifest"))
    return findings


def check_swf_duplicates(rows: list[dict]) -> list[Finding]:
    groups = duplicate_groups(rows)
    wasted = sum(g["size_bytes"] * (len(g["paths"]) - 1) for g in groups)
    return [Finding("info", f"{len(groups)} groups of identical SWFs, {wasted / 1048576:.0f} MB redundant (see assets/manifest/swf_duplicates.json)")]


def validate(paths: PipelinePaths, include_exports: bool = True) -> list[Finding]:
    rows, links = load_manifest(paths), load_links(paths)
    if not rows:
        return [Finding("error", "no manifest found; run `manifest` first")]
    findings = check_manifest(paths, rows) + check_links(rows, links) + check_swf_duplicates(rows)
    return findings + (check_exports(paths, rows) if include_exports else [])
