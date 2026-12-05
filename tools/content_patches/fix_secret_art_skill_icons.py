"""The skill icons of 昼虎 and 夜凯 were written with the class name Skill_000_skill_<id> instead of Skill_000_skill_<id>_icon (the name GameData points at),
so the client found no picture. Rewrites the two swfs with the right class; GameData is untouched."""
from __future__ import annotations

import sys

import add_secret_art_books as books

relative = "swf/Skill/Skill_000_skill_{key}.swf"


def main() -> None:
    for secret in books.arts.ARTS:
        key = f"{secret.skill_id:07d}"
        (books.LIVE / relative.format(key=key)).write_bytes(books.art.single_swf(books.icon_of(secret), f"Skill_000_skill_{key}_icon"))
        print("wrote", key)


if __name__ == "__main__":
    sys.exit(main())
