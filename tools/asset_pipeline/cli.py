"""Command line entry: python tools/asset_pipeline <scan|manifest|export|search|inspect|validate|migrate>."""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from .config import PipelinePaths, load_paths
from .export_store import ExportStore
from .exporter import EXPORT_KINDS, export_resources
from .gamedata import GameData, structure_report
from .links import build_links, load_links, write_links
from .manifest import load_manifest, refresh_manifest, write_manifest
from .migrate import migrate_exports
from .query import ResourceIndex, parse_object
from .swf_scanner import scan_swf_tree
from .validate import validate


def load_index(paths: PipelinePaths) -> ResourceIndex:
    rows = load_manifest(paths)
    if not rows:
        sys.exit("No manifest yet: run `manifest` first.")
    return ResourceIndex(rows, load_links(paths))


def describe_row(row: dict) -> str:
    counts = " ".join(f"{k}={row[k]}" for k in ("bitmaps", "sprites", "shapes") if row.get(k))
    return f"{row['path']}  {row['size_bytes']:,} B  {counts}".rstrip()


def cmd_scan(args, paths: PipelinePaths) -> int:
    result = scan_swf_tree(paths, load_manifest(paths))
    print(result.summary())
    for label, items in (("added", result.added), ("changed", result.changed), ("removed", result.removed)):
        for item in items[:args.limit]:
            print(f"  {label}: {item}")
    return 0


def cmd_manifest(args, paths: PipelinePaths) -> int:
    rows, scan = refresh_manifest(paths)
    write_manifest(paths, rows, scan)
    print(f"manifest: {len(rows)} SWFs ({scan.summary()})")
    game_data = GameData(paths.gamedata)
    links = build_links(game_data, {row["base_name"] for row in rows})
    write_links(paths, links)
    report = structure_report(game_data)
    (paths.manifest_dir / "gamedata_structure.json").write_text(json.dumps(report, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"links: {len(links)} object-to-SWF links; GameData: {report['section_count']} sections, "
          f"{len(game_data.decode_errors)} undecodable records")
    return 0


def cmd_export(args, paths: PipelinePaths) -> int:
    index = load_index(paths)
    rows = index.select_rows(args.category, args.name, args.id, args.object)
    print(f"{len(rows)} SWFs selected")
    report = export_resources(paths, rows, args.kind or list(EXPORT_KINDS), force=args.force)
    print(f"exported {report.exported_swfs} SWFs ({report.files} files), {report.skipped_swfs} already up to date")
    for failure in report.failures:
        print(f"  FAILED {failure}")
    return 1 if report.failures else 0


def cmd_search(args, paths: PipelinePaths) -> int:
    index = load_index(paths)
    for spec in args.object:
        object_type, object_id = parse_object(spec)
        print(f"{object_type} {object_id}:")
        for item in index.resources_of_object(object_type, object_id):
            state = "" if item["resolved"] else "  [file missing locally]"
            print(f"  {item['swf']}  roles={','.join(item['roles'])}  evidence={item['evidence']}{state}")
    rows = index.select_rows(args.category, args.name, args.id, text=args.text or "")
    if args.category or args.name or args.id or args.text:
        for row in rows[:args.limit]:
            print(describe_row(row))
        print(f"{len(rows)} matches" + (f" (showing {args.limit})" if len(rows) > args.limit else ""))
    return 0


def print_owners(index: ResourceIndex, query: str) -> None:
    owners = index.owners_of(query)
    print(f"  owners ({len(owners)}):" if owners else "  owners: none found in GameData")
    for link in owners[:30]:
        print(f"    {link['object_type']} {link['object_id']}  via {link['swf']}  roles={','.join(link['roles'])}  evidence={link['evidence']}")


def print_exports(paths: PipelinePaths, row: dict) -> None:
    store = ExportStore(paths)
    prefixes = [f"{kind}/{row['category']}/{Path(row['path']).name}/" for kind in EXPORT_KINDS]
    keys = [k for k in store.files if any(k.startswith(p) for p in prefixes)]
    print(f"  exported files: {len(keys)}")
    for key in keys[:10]:
        print(f"    {store.path_of(key).relative_to(paths.root).as_posix()}" + ("  (same content as another file)" if "alias_of" in store.files[key] else ""))


def cmd_inspect(args, paths: PipelinePaths) -> int:
    index = load_index(paths)
    if ":" in args.target:
        return cmd_search(argparse.Namespace(object=[args.target], category=[], name=[], id=[], text="", limit=0), paths)
    rows = index.find_rows(args.target) if not args.target.isdigit() else index.select_rows(ids=[args.target])
    if not rows:
        print(f"nothing named or numbered {args.target!r}")
        return 1
    for row in rows[:args.limit]:
        print(describe_row(row))
        print(f"  sha1={row['sha1']}  {row.get('width_px', '?')}x{row.get('height_px', '?')} px  variant={row['is_variant']}")
        print_exports(paths, row)
    print_owners(index, args.target)
    return 0


def cmd_validate(args, paths: PipelinePaths) -> int:
    findings = validate(paths, include_exports=not args.skip_exports)
    for finding in findings:
        print(f"[{finding.level}] {finding.message}")
    return 1 if any(f.level == "error" for f in findings) else 0


def cmd_migrate(args, paths: PipelinePaths) -> int:
    rows = load_manifest(paths)
    if not rows:
        sys.exit("No manifest yet: run `manifest` first.")
    report = migrate_exports(paths, Path(args.source), rows)
    print(f"source files per kind: {report.source_files}")
    print(f"stored: {report.stored_files}, duplicates stored once: {report.duplicate_files}")
    if report.unknown_swfs:
        print(f"{len(report.unknown_swfs)} exported SWF folders have no manifest row, e.g. {report.unknown_swfs[:3]}")
    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(prog="asset_pipeline", description="Local game resource index, export and lookup.")
    commands = parser.add_subparsers(dest="command", required=True)

    commands.add_parser("scan", help="report new/changed/removed SWFs against the manifest").add_argument("--limit", type=int, default=20)
    commands.add_parser("manifest", help="refresh the manifest (only changed SWFs are re-read) and the GameData links")

    def add_filters(sub: argparse.ArgumentParser) -> None:
        sub.add_argument("--category", action="append", default=[], help="SWF category, e.g. Skill (repeatable)")
        sub.add_argument("--name", action="append", default=[], help="SWF name or wildcard, e.g. 'Mob_1000*' (repeatable)")
        sub.add_argument("--id", action="append", default=[], help="numeric id inside the SWF name (repeatable)")

    export = commands.add_parser("export", help="export PNG/SVG/GIF for the selected SWFs that are not exported yet")
    add_filters(export)
    export.add_argument("--object", action="append", default=[], help="game object such as skill:2001003 (repeatable)")
    export.add_argument("--kind", action="append", choices=list(EXPORT_KINDS), help="default: all kinds")
    export.add_argument("--force", action="store_true", help="re-export even if up to date")

    search = commands.add_parser("search", help="find resources by filter or by game object")
    add_filters(search)
    search.add_argument("text", nargs="?", help="substring of the SWF path")
    search.add_argument("--object", action="append", default=[], help="skill:ID, mob:ID, equip:ID, map:ID, pet:ID, npc:ID")
    search.add_argument("--limit", type=int, default=50)

    inspect = commands.add_parser("inspect", help="details of one SWF name / numeric id, or a game object (skill:2001003)")
    inspect.add_argument("target")
    inspect.add_argument("--limit", type=int, default=5)

    check = commands.add_parser("validate", help="check manifest, links and exported files")
    check.add_argument("--skip-exports", action="store_true", help="skip reading every exported file")

    commands.add_parser("migrate", help="import an earlier flat export directory").add_argument("source")
    return parser


COMMANDS = {"scan": cmd_scan, "manifest": cmd_manifest, "export": cmd_export, "search": cmd_search,
            "inspect": cmd_inspect, "validate": cmd_validate, "migrate": cmd_migrate}


def main(argv: list[str] | None = None) -> int:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    args = build_parser().parse_args(argv)
    return COMMANDS[args.command](args, load_paths())
