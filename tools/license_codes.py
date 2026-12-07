"""Hand out and inspect activation codes.

python license_codes.py generate 10 [--note buyer-name]
python license_codes.py list
"""
from __future__ import annotations

import argparse

from license_service import LICENSE_SERVICE, format_code


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)
    generate = commands.add_parser("generate")
    generate.add_argument("count", type=int)
    generate.add_argument("--note", default="")
    commands.add_parser("list")
    arguments = parser.parse_args()
    if arguments.command == "generate":
        print("\n".join(LICENSE_SERVICE.generate(arguments.count, arguments.note)))
        return
    for code, record in LICENSE_SERVICE.codes.items():
        owner = f"account {record['accountId']}, {len(record['ips'])} IP" if record["accountId"] else "unused"
        print(f"{format_code(code)}  {owner}  {record['note']}")


if __name__ == "__main__":
    main()
