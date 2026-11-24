"""Create the 木叶大战 system robots: simulated players with the behaviour `muye_battle` (see muye_battle_bot.py).

Each robot is a new account and character copied from one existing character (a level-100 水遁 ninja by default), named
系统机器人01, 02 ..., put on line 3 (the only line the battle opens on) and standing in 木叶村 until the battle's window opens.
Run it with the server STOPPED: it writes the accounts, the character saves and save/multiplayer/simulated_players.json, and a
running server would overwrite them.

usage: python create_muye_bots.py [--count 8] [--source 1008]
"""
import argparse
import socket
import sys

import gm_admin

SERVER_PORT = 19280
KONOHA = 100_000_000
BATTLE_LINE = 3
NAME_PREFIX = '系统机器人'


def server_is_running() -> bool:
    with socket.socket() as probe:
        probe.settimeout(0.5)
        return probe.connect_ex(('127.0.0.1', SERVER_PORT)) == 0


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--count', type=int, default=8)
    parser.add_argument('--source', type=int, default=1008)
    arguments = parser.parse_args()
    if server_is_running():
        sys.exit(f'The server is running on port {SERVER_PORT}: stop it first.')
    created, configured, maximum = gm_admin.create_simulated_players({
        'characterId': arguments.source, 'behavior': 'muye_battle', 'quantity': arguments.count,
        'line': BATTLE_LINE, 'mapId': KONOHA, 'namePrefix': NAME_PREFIX,
    })
    print(f'created {len(created)} robots (characters {[entry["characterId"] for entry in created]}); {configured} of {maximum} simulated players configured')


if __name__ == '__main__':
    main()
