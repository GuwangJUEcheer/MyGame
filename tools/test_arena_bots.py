"""The generated arena players: stat ranges, ranks and how the server turns them into opponents."""
import json
import socket
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import arena_bots
import fake_flash_server as game

TEMPLATE = {
    "job": 100, "gender": 0, "face": 1, "hair": 1, "skin_color": 0, "ling_face": 0, "ling_color": 0,
    "equipped_look": [[-1, 1100001]], "shenqi_ids": [], "skills": [[3000001, 5]],
}


class ArenaBotTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        ranks = [rank for rank in range(1, 1000) if rank > 12]
        self.bots = arena_bots.generate_roster(count=900, ranks=ranks, templates=[TEMPLATE])

    def test_900_bots_stay_inside_the_requested_stat_ranges_and_get_stronger_with_better_rank(self):
        for bot in self.bots:
            self.assertTrue(50 <= bot["level"] <= 120)
            self.assertTrue(2_000 <= bot["attack"] <= 50_000)
            self.assertTrue(500 <= bot["defence"] <= 30_000)
            self.assertTrue(20_000 <= bot["max_hp"] <= 500_000)
        self.assertEqual(len({bot["rank"] for bot in self.bots}), 900)
        self.assertEqual(len({bot["name"] for bot in self.bots}), 900)
        strongest, weakest = self.bots[0], self.bots[-1]
        self.assertTrue(strongest["level"] > weakest["level"] and strongest["attack"] > weakest["attack"])

    def test_the_server_offers_bots_as_opponents_and_a_win_hands_the_bot_the_old_rank(self):
        path = Path(self.temp.name) / "bots.json"
        path.write_text(json.dumps({"version": 1, "bots": self.bots}), encoding="utf-8")
        roster = arena_bots.ArenaBotRoster(path)
        connection = socket.socket()
        connection.bind(("127.0.0.1", 0))
        self.addCleanup(connection.close)
        store = game.SinglePlayerStore(Path(self.temp.name) / "me.json")
        session = game.FakeFlashSession(connection, ("127.0.0.1", 0), "127.0.0.1", store=store)
        with patch.object(game, "ARENA_BOT_ROSTER", roster):
            snapshot = session._arena_snapshot_for_character(self.bots[0]["id"])
            self.assertEqual((snapshot.name, snapshot.rank), (self.bots[0]["name"], 13))
            self.assertFalse(snapshot.save_path.exists())
            self.assertEqual(sum(1 for value in session._arena_snapshots() if value.character_id >= arena_bots.BOT_ID_BASE), 900)
            roster.set_rank(self.bots[0]["id"], 400)
            self.assertEqual(arena_bots.ArenaBotRoster(path).get(self.bots[0]["id"])["rank"], 400)

    def quick_result_session(self, attack):
        path = Path(self.temp.name) / "bots.json"
        path.write_text(json.dumps({"version": 1, "bots": self.bots}), encoding="utf-8")
        roster = arena_bots.ArenaBotRoster(path)
        connection = socket.socket()
        connection.bind(("127.0.0.1", 0))
        self.addCleanup(connection.close)
        session = game.FakeFlashSession(
            connection, ("127.0.0.1", 0), "127.0.0.1",
            store=game.SinglePlayerStore(Path(self.temp.name) / "me.json"),
        )
        session.send_text = lambda *args: None
        session.character.level = 100
        session.store.state.progression.arena_rank = 500
        session._current_attack = lambda: attack
        session._current_defence = lambda: 10_000
        session._current_max_hp = lambda: 300_000
        session._current_attack_speed = lambda: 160
        return session, roster

    def test_view_result_compares_the_numbers_and_a_win_takes_the_bots_rank(self):
        session, roster = self.quick_result_session(attack=10_000_000)
        rival = next(bot for bot in self.bots if bot["rank"] == 499)
        with patch.object(game, "ARENA_BOT_ROSTER", roster):
            session.handle_pk_action(f"{game.op(game.ClientOpcode.PK_ACTION)}:1:{rival['id']}:1")
        progression = session.store.state.progression
        self.assertEqual((progression.arena_rank, progression.arena_used_count), (499, 1))
        self.assertEqual(roster.get(rival["id"])["rank"], 500)
        self.assertEqual(progression.arena_reports[-1]["winnerId"], session.character.character_id)

    def test_view_result_is_a_loss_when_the_opponent_is_stronger(self):
        session, roster = self.quick_result_session(attack=1)
        rival = next(bot for bot in self.bots if bot["rank"] == 499)
        with patch.object(game, "ARENA_BOT_ROSTER", roster):
            session.handle_pk_action(f"{game.op(game.ClientOpcode.PK_ACTION)}:1:{rival['id']}:1")
        progression = session.store.state.progression
        self.assertEqual((progression.arena_rank, progression.arena_used_count), (500, 1))
        self.assertEqual(roster.get(rival["id"])["rank"], 499)


if __name__ == "__main__":
    unittest.main()
