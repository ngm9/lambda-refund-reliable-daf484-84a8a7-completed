#!/usr/bin/env python3
"""Build a batch event (a {"Records": [...]} payload, one record per refund)
from one or more refund fixture files and print it as JSON."""
import argparse
import json
import sys
import uuid


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("fixtures", nargs="+", help="refund fixture JSON files, one record each")
    parser.add_argument(
        "--message-id",
        default=None,
        help="use a fixed message id (suffixed with the record position) instead of a random one",
    )
    args = parser.parse_args()

    records = []
    for position, path in enumerate(args.fixtures, 1):
        with open(path, "r", encoding="utf-8") as fh:
            payload = json.load(fh)
        message_id = f"{args.message_id}-{position}" if args.message_id else str(uuid.uuid4())
        records.append({"messageId": message_id, "body": json.dumps(payload, separators=(",", ":"))})

    json.dump({"Records": records}, sys.stdout)


if __name__ == "__main__":
    main()
