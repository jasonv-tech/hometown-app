#!/usr/bin/env bash
# Comment policy for Dart (standard 06, 6.2): blocks of at most three lines, no first person, no people's
# names or dates. One "file|comments|reason" line per breach; exits 1 when there is any.
set -euo pipefail
python3 -I - "$@" <<'PY'
import pathlib, re, sys
FIRST = re.compile(r"\b(I|[Ww]e|[Oo]ur|[Uu]s|[Mm]e|[Mm]y)\b")
NAMES = re.compile(r"\b(Jason|Abraham)\b")
DATE = re.compile(r"\b\d{1,2}[- ](?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\b|\b20\d\d-\d\d-\d\d\b")
found = 0
for root in sys.argv[1:]:
    for path in pathlib.Path(root).rglob("*.dart"):
        if path.name.endswith((".g.dart", ".freezed.dart")) or "/generated/" in str(path):
            continue
        block = []
        for line in path.read_text().splitlines() + [""]:
            text = line.strip()
            if text.startswith("//"):
                block.append(text.lstrip("/").strip())
                continue
            if block:
                prose = [b for b in block if b and not b.startswith("ignore")]
                reasons = []
                if len(prose) > 3: reasons.append("longer than 3 lines")
                if any(FIRST.search(b) for b in prose): reasons.append("first person")
                if any(NAMES.search(b) for b in prose): reasons.append("names a person")
                if any(DATE.search(b) for b in prose): reasons.append("carries a date")
                for r in reasons:
                    print(f"{path}|comments|{r}"); found += 1
                block = []
sys.exit(1 if found else 0)
PY
