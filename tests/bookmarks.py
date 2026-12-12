"""Check PDF bookmarks of tests/bookmarks.typ. Run from the repo root:

    python3 tests/bookmarks.py

Needs `typst` and `qpdf` on PATH. Exits non-zero on any mismatch.
"""

import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

SRC = Path("tests/bookmarks.typ")


def norm(s):
    # U+202F etc. count as whitespace; drop invisible joiners and blank glyphs.
    s = re.sub("[⁠⠀]", "", s)
    return " ".join(s.split())


def titles(outlines):
    for o in outlines:
        yield o["title"]
        yield from titles(o["kids"])


def main():
    with tempfile.TemporaryDirectory() as tmp:
        pdf = Path(tmp) / "bookmarks.pdf"
        subprocess.run(["typst", "compile", "--root", ".", SRC, pdf], check=True)
        expected = json.loads(subprocess.run(
            ["typst", "query", "--root", ".", SRC, "<bookmark-expect>", "--field", "value"],
            check=True, capture_output=True, text=True).stdout)
        outlines = json.loads(subprocess.run(
            ["qpdf", "--json", "--json-key=outlines", pdf],
            check=True, capture_output=True, text=True).stdout)["outlines"]
    got = list(titles(outlines))

    failures = 0
    if len(got) != len(expected):
        print(f"FAIL: {len(got)} bookmarks, expected {len(expected)}")
        failures += 1
    for exp, title in zip(expected, got):
        ok = norm(title) == norm(exp)
        failures += not ok
        print(f"{'ok  ' if ok else 'FAIL'} {norm(title)!r}" + ("" if ok else f"  (expected {norm(exp)!r})"))
    print(f"{len(expected) - failures}/{len(expected)} bookmarks OK" if not failures else f"{failures} failure(s)")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
