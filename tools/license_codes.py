"""Hand out and inspect activation codes.

python license_codes.py generate 10 [--note buyer-name]
python license_codes.py list
python license_codes.py reset-devices CODE
python license_codes.py revoke CODE | restore CODE
"""
from __future__ import annotations

import argparse

from license_service import LICENSE_SERVICE


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)
    generate = commands.add_parser("generate")
    generate.add_argument("count", type=int)
    generate.add_argument("--note", default="")
    commands.add_parser("list")
    for name in ("reset-devices", "revoke", "restore"):
        commands.add_parser(name).add_argument("code")
    arguments = parser.parse_args()
    if arguments.command == "generate":
        print("\n".join(LICENSE_SERVICE.generate(arguments.count, arguments.note)))
        return
    if arguments.command == "reset-devices":
        LICENSE_SERVICE.reset_devices(arguments.code)
        return
    if arguments.command in ("revoke", "restore"):
        LICENSE_SERVICE.set_revoked(arguments.code, arguments.command == "revoke")
        return
    for row in LICENSE_SERVICE.rows():
        state = "revoked" if row["revoked"] else (f"{row['username']}, {len(row['devices'])} device(s)" if row["username"] else "unused")
        print(f"{row['code']}  {state}  {row['note']}")


if __name__ == "__main__":
    main()
