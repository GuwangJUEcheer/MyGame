"""Content-addressed store for exported PNG/SVG/GIF files.

Each distinct content is kept once. Every exported file is still listed in index.json under its original
<kind>/<category>/<swf name>.swf/<file> key, and points at the stored copy when its content is a duplicate,
so resource ids and the SWF-to-file correspondence are never lost.
"""
from __future__ import annotations

import hashlib
import json
import shutil
from pathlib import Path

from .config import PipelinePaths

INDEX_NAME = "index.json"


class ExportStore:
    def __init__(self, paths: PipelinePaths):
        self.root = paths.exported_dir
        self.index_file = self.root / INDEX_NAME
        stored = json.loads(self.index_file.read_text(encoding="utf-8")) if self.index_file.exists() else {}
        self.files: dict[str, dict] = stored.get("files", {})
        self.swf_state: dict[str, str] = stored.get("swf_state", {})
        self._stored_by_hash = {entry["sha1"]: key for key, entry in self.files.items() if "alias_of" not in entry}

    def save(self) -> None:
        self.root.mkdir(parents=True, exist_ok=True)
        payload = {"files": self.files, "swf_state": self.swf_state}
        self.index_file.write_text(json.dumps(payload, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")

    def path_of(self, key: str) -> Path:
        entry = self.files[key]
        return self.root / entry.get("alias_of", key)

    def ingest(self, key: str, source: Path, move: bool) -> None:
        sha1 = hashlib.sha1(source.read_bytes()).hexdigest()
        stored_key = self._stored_by_hash.get(sha1)
        if stored_key is not None:
            self.files[key] = {"sha1": sha1, "alias_of": stored_key}
            if move:
                source.unlink()
            return
        destination = self.root / key
        destination.parent.mkdir(parents=True, exist_ok=True)
        (shutil.move if move else shutil.copy2)(str(source), str(destination))
        self.files[key] = {"sha1": sha1}
        self._stored_by_hash[sha1] = key

    def ingest_tree(self, key_prefix: str, source_dir: Path, move: bool) -> int:
        self.release(key_prefix)
        count = 0
        for source in sorted(p for p in source_dir.rglob("*") if p.is_file()):
            self.ingest(key_prefix + source.relative_to(source_dir).as_posix(), source, move)
            count += 1
        return count

    def release(self, key_prefix: str) -> None:
        """Forget a SWF's previous export, first handing any file others alias over to one of those aliases."""
        leaving = [key for key in self.files if key.startswith(key_prefix)]
        for key in leaving:
            entry = self.files[key]
            if "alias_of" in entry:
                continue
            heirs = [k for k, e in self.files.items() if e.get("alias_of") == key and not k.startswith(key_prefix)]
            if heirs:
                self._promote(key, heirs)
            else:
                self._stored_by_hash.pop(entry["sha1"], None)
                (self.root / key).unlink(missing_ok=True)
        for key in leaving:
            self.files.pop(key, None)

    def _promote(self, key: str, heirs: list[str]) -> None:
        new_home, *others = heirs
        destination = self.root / new_home
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.move(str(self.root / key), str(destination))
        self.files[new_home] = {"sha1": self.files[key]["sha1"]}
        self._stored_by_hash[self.files[new_home]["sha1"]] = new_home
        for other in others:
            self.files[other]["alias_of"] = new_home
