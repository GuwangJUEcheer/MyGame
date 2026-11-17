"""Fill the arena with generated players (writes save/arena_bots.json).

usage: runtime/python/python.exe tools/generate_arena_bots.py [count]    (default 900)

Real characters keep their ranks; the bots take the free ranks right below them, strongest
first. Stop the server first: it caches the file only by modification time, but a running
server that already ranked someone would be overwritten.
"""
import json
import socket
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import fake_flash_server as game  # noqa: E402
from arena_bots import generate_roster  # noqa: E402

CHARACTER_SAVES = game.PROJECT_ROOT / "save" / "multiplayer" / "characters"
HIGHEST_RANK = 1000


def real_character_ranks() -> set[int]:
    ranks = set()
    for path in CHARACTER_SAVES.glob("*.json"):
        if path.name.count(".") == 1:  # skip *.json.skill-cooldowns.json and friends
            ranks.add(game.SinglePlayerStore(path).state.progression.arena_rank)
    return ranks


def templates_from_real_players(session) -> list[dict]:
    return [
        {
            "job": snapshot.job, "gender": snapshot.gender, "face": snapshot.face,
            "hair": snapshot.hair, "skin_color": snapshot.skin_color,
            "ling_face": snapshot.ling_face, "ling_color": snapshot.ling_color,
            "equipped_look": [list(pair) for pair in snapshot.equipped_look],
            "shenqi_ids": list(snapshot.shenqi_ids),
            "skills": [list(pair) for pair in snapshot.skills],
        }
        for snapshot in session._arena_snapshots()
        if snapshot.equipped_look and snapshot.skills
    ]


def main() -> None:
    count = int(sys.argv[1]) if len(sys.argv) > 1 else 900
    scratch = tempfile.TemporaryDirectory()
    connection = socket.socket()
    connection.bind(("127.0.0.1", 0))
    session = game.FakeFlashSession(
        connection, ("127.0.0.1", 0), "127.0.0.1",
        store=game.SinglePlayerStore(Path(scratch.name) / "scratch.json"),
    )
    templates = templates_from_real_players(session)
    taken = real_character_ranks()
    free_ranks = [rank for rank in range(1, HIGHEST_RANK) if rank not in taken]
    roster = generate_roster(count=count, ranks=free_ranks, templates=templates)
    target = game.ARENA_BOT_ROSTER.path
    target.write_text(json.dumps({"version": 1, "bots": roster}, ensure_ascii=False), encoding="utf-8")
    print(f"wrote {len(roster)} bots to {target}")
    print(f"templates: {len(templates)}; ranks {roster[0]['rank']}..{roster[-1]['rank']}; "
          f"levels {min(b['level'] for b in roster)}..{max(b['level'] for b in roster)}")
    connection.close()
    scratch.cleanup()


if __name__ == "__main__":
    main()
