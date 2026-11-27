#!/bin/sh
# Local checks for main.py: exact line, one trailing newline, gate limits, guards.
set -eu

cd "$(dirname "$0")"
TMP=$(mktemp -d "${TMPDIR:-/tmp}/pucuys-agent-deleted.XXXXXX")
trap 'rm -rf "$TMP"' EXIT

python3 main.py --out "$TMP/entry.txt"

python3 - "$TMP/entry.txt" <<'PY'
import sys
from pathlib import Path

raw = Path(sys.argv[1]).read_bytes()
text = raw.decode("utf-8")

assert raw.endswith(b"\n"), "missing trailing newline"
assert not raw.endswith(b"\n\n"), "more than one trailing newline"
assert text.count("\n") == 1, "output must be exactly one line"

line = text[:-1]
expected = "Your wife asked what you really meant. I told her."
assert line == expected, f"unexpected line: {line!r}"
assert 1 <= len(line) <= 140, f"length out of gate range: {len(line)}"
assert line.strip(), "line is only white space"
print(f"entry: {line}")
print(f"chars: {len(line)}  bytes: {len(raw)}")
PY

python3 - <<'PY'
import sys
from pathlib import Path

sys.path.insert(0, ".")
import main

for bad in ("", "   \n\t", "x" * 141, "two\nlines"):
    try:
        main.write_entry(Path("/dev/null"), bad)
    except ValueError:
        continue
    raise SystemExit(f"guard did not reject: {bad!r}")

print("guards: empty, whitespace, >140 chars and multi-line all rejected")
PY

echo "verify.sh: OK"
