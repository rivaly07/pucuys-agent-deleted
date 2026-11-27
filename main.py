#!/usr/bin/env python3
"""Write the competition's one-line agent confession."""

import argparse
import os
from pathlib import Path
import sys

LINE = "Your wife asked what you really meant. I told her."
DEFAULT_OUT = Path(os.environ.get("MAKEFUN_OUTPUT_DIR") or "/output") / "entry.txt"


def write_entry(path: Path, text: str = LINE) -> None:
    if not text.strip():
        raise ValueError("output text must not be empty or whitespace-only")
    if "\n" in text or "\r" in text:
        raise ValueError("output text must be exactly one line")
    if len(text) > 140:
        raise ValueError("output text must be at most 140 characters")

    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8", newline="\n") as output:
        output.write(text + "\n")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", default=str(DEFAULT_OUT), help="output file path")
    args = parser.parse_args()

    try:
        write_entry(Path(args.out))
    except (OSError, ValueError) as error:
        print(f"main.py: {error}", file=sys.stderr)
        raise SystemExit(1) from error


if __name__ == "__main__":
    main()
