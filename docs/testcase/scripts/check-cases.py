# Check the test case library: case codes, number of columns, linked codes, number of cases in catalog/README.md,
# Expected result / Precondition that only says "Same as <code>", and deleted codes in retired.md when that file exists
# (never given again, never linked to).
# Run: python3 -X utf8 scripts/check-cases.py [<testcase folder>] (empty: the folder that contains scripts/)
# Exits with code 0 when there are no errors; prints one line per error: "<file>:<line>: <error>".
import re
import sys
from pathlib import Path

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent
CASE = ROOT / "catalog"
ROW = re.compile(r"^\| ([A-Z]{3})-(\d{2})(\d{2}) \|")
HEAD = re.compile(r"^## (\d{2})\. ")
CODE_LINE = re.compile(r"Code: ([A-Z]{3})\b")
REF = re.compile(r"(?<![A-Za-z0-9-])([A-Z]{3})-(\d{4}|\d{2})(?![0-9])")
SAME_AS = re.compile(r"^\s*(Same as|same as|As in|as in)\s+[A-Z]{3}-\d{2,4}\b")

errors = []
codes = {}          # case code -> (file, line)
clusters = set()    # (subgroup code, cluster number)
counts = {}         # relative file -> number of cases
refs = []           # (file, line, linked code)

for f in sorted(CASE.glob("*/*.md")):
    rel = f.relative_to(ROOT).as_posix()
    lines = f.read_text(encoding="utf-8").splitlines()
    group = None
    for ln in lines[:5]:
        m = CODE_LINE.search(ln)
        if m:
            group = m.group(1)
            break
    if not group:
        errors.append(f"{rel}:1: missing 'Code: XXX' line at top of file")
    cluster = None
    n = 0
    for i, ln in enumerate(lines, 1):
        h = HEAD.match(ln)
        if h:
            cluster = h.group(1)
            if group:
                clusters.add((group, cluster))
        for r in REF.finditer(ln):
            refs.append((rel, i, r.group(1), r.group(2)))
        m = ROW.match(ln)
        if not m:
            continue
        n += 1
        g, c, k = m.groups()
        code = f"{g}-{c}{k}"
        if group and g != group:
            errors.append(f"{rel}:{i}: {code} has wrong subgroup code (file is {group})")
        if cluster and c != cluster:
            errors.append(f"{rel}:{i}: {code} is under cluster {cluster}")
        if code in codes:
            errors.append(f"{rel}:{i}: {code} duplicates {codes[code][0]}:{codes[code][1]}")
        else:
            codes[code] = (rel, i)
        cells = [x.strip() for x in ln.strip().strip("|").split("|")]
        if len(cells) != 9:
            errors.append(f"{rel}:{i}: {code} has {len(cells)} columns, need 9")
        elif SAME_AS.match(cells[4]):
            errors.append(f"{rel}:{i}: {code} has Result only '{cells[4][:30]}'")
        elif re.match(r"^[Ss]ame as (above|[A-Z]{3}-\d{4})$", cells[2]):
            errors.append(f"{rel}:{i}: {code} has Precondition only '{cells[2]}' (each case row must stand alone)")
    counts[rel] = n

# Deleted codes (retired.md): never given again, never linked to.
retired = {}
renamed = {}         # old subgroup code -> new code
rf = ROOT / "retired.md"
if rf.exists():
    for ln in rf.read_text(encoding="utf-8").splitlines():
        m = re.match(r"^\| ([A-Z]{3}-\d{4}) \| ([A-Z]{3}-\d{4}) \|", ln)
        if m:
            retired[m.group(1)] = m.group(2)
        m = re.match(r"^\| ([A-Z]{3}) \| ([A-Z]{3}) \|", ln)
        if m:
            renamed[m.group(1)] = m.group(2)
for code, (rel, i) in codes.items():
    if code in retired:
        errors.append(f"{rel}:{i}: {code} is retired (retired.md), do not reuse")
for code, target in retired.items():
    if target not in codes:
        errors.append(f"retired.md: {code} duplicates {target}, code not in catalog")

# Linked codes must exist (in catalog/, components/, known-issues/).
for f in sorted([*(ROOT / "components").glob("*.md"), *(ROOT / "known-issues").glob("*.md")]):
    rel = f.relative_to(ROOT).as_posix()
    for i, ln in enumerate(f.read_text(encoding="utf-8").splitlines(), 1):
        for r in REF.finditer(ln):
            refs.append((rel, i, r.group(1), r.group(2)))
groups = {g for g, _ in clusters}
for rel, i, g, num in refs:
    if g in renamed:
        errors.append(f"{rel}:{i}: group code {g} renamed to {renamed[g]}")
        continue
    if g not in groups:
        continue  # not a code of the library (e.g. REQ, an abbreviation)
    if len(num) == 4 and f"{g}-{num}" in retired:
        errors.append(f"{rel}:{i}: links to {g}-{num} is retired, use {retired[f'{g}-{num}']}")
    elif len(num) == 4 and f"{g}-{num}" not in codes:
        errors.append(f"{rel}:{i}: links to missing {g}-{num}")
    if len(num) == 2 and (g, num) not in clusters:
        errors.append(f"{rel}:{i}: links to missing cluster {g}-{num}")

# catalog/README.md must show the real number of cases.
cat = (CASE / "README.md").read_text(encoding="utf-8")
for line in cat.splitlines():
    m = re.match(r"^\| ([A-Z]{3}) \| \[?`([a-z_]+\.md)`\]?(?:\(([^)]+)\))? \| [^|]+ \| (\d+) \|", line)
    if not m:
        continue
    g, fname, link, n = m.groups()
    hit = [k for k in counts if k.endswith("/" + fname) and codes and any(c.startswith(g + "-") and codes[c][0] == k for c in codes)]
    real = counts[hit[0]] if hit else 0
    if int(n) != real:
        errors.append(f"catalog/README.md: {g} lists {n} cases, actual {real}")

for e in errors:
    print(e)
print(f"Total: {len(codes)} cases, {len(counts)} files, {len(retired)} retired codes, {len(errors)} errors")
sys.exit(1 if errors else 0)
