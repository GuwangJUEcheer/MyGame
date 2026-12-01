"""Locate the project, its inputs and the pipeline's output folders from one config file.

Defaults live in assets/asset_pipeline.json (tracked). A machine-specific assets/asset_pipeline.local.json
(git-ignored) may override any key. Relative paths are resolved against the project root, so nothing
depends on where the project was unpacked.
"""
from __future__ import annotations

import glob
import json
import shutil
from dataclasses import dataclass
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[2]
CONFIG_FILES = ("assets/asset_pipeline.json", "assets/asset_pipeline.local.json")


@dataclass(frozen=True)
class PipelinePaths:
    root: Path
    swf_root: Path
    gamedata: Path
    manifest_dir: Path
    exported_dir: Path
    cache_dir: Path
    ffdec_jar: Path
    java_candidates: tuple[str, ...]

    @property
    def manifest_json(self) -> Path:
        return self.manifest_dir / "resource_manifest.json"

    @property
    def links_json(self) -> Path:
        return self.manifest_dir / "resource_links.json"

    def find_java(self) -> str:
        on_path = shutil.which("java")
        if on_path:
            return on_path
        for pattern in self.java_candidates:
            matches = sorted(glob.glob(pattern))
            if matches:
                return matches[-1]
        raise FileNotFoundError("No Java found: put java on PATH or set java_candidates in assets/asset_pipeline.local.json")


def load_paths(root: Path = PROJECT_ROOT) -> PipelinePaths:
    settings: dict = {}
    for name in CONFIG_FILES:
        config_file = root / name
        if config_file.exists():
            settings.update(json.loads(config_file.read_text(encoding="utf-8")))

    def resolve(key: str) -> Path:
        return (root / settings[key]).resolve()

    return PipelinePaths(
        root=root,
        swf_root=resolve("swf_root"),
        gamedata=resolve("gamedata"),
        manifest_dir=resolve("manifest_dir"),
        exported_dir=resolve("exported_dir"),
        cache_dir=resolve("cache_dir"),
        ffdec_jar=resolve("ffdec_jar"),
        java_candidates=tuple(settings.get("java_candidates", ())),
    )
