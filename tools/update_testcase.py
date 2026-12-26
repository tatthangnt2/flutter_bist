# Write the functions of Bist.testcase for every case of docs/testcase/catalog that has none written by hand.
# lib/src/testcase.dart: above MARK the cases BIST does and checks by itself, written by hand; below it the others, from the
# catalog. To automate a case, write its function above MARK and run this again: the one below goes away.
# lib/src/component.dart: below MARK, the checklist of each component of docs/testcase/components.
# tools/editor/cases.ts: the texts of all the cases and the checklists, for `testcase.…` and `components.…` in a .bist file.
# Run in the root folder of the library: python3 -X utf8 tools/update_testcase.py && dart format lib/src
# and then `npm run build` in tools/editor
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CATALOG = ROOT / "docs/testcase/catalog"
DART = ROOT / "lib/src/testcase.dart"
COMPONENTS = ROOT / "docs/testcase/components"
COMPONENT = ROOT / "lib/src/component.dart"
CASES = ROOT / "tools/editor/cases.ts"
MARK = "  // ==== From the catalog, written by tools/update_testcase.py: do not edit below ====\n"
ROW = re.compile(r"^\| ([A-Z]{3})-(\d{4}) \|")


def plain(s):
    """Markdown of a table cell -> plain text"""
    s = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", s).replace("\\|", "|")
    return re.sub(r"\s+", " ", re.sub(r"<br\s*/?>", " ", s).replace("`", "").replace("**", "")).strip()


def text(s):
    """A Dart string"""
    return "'" + s.replace("\\", "\\\\").replace("'", "\\'").replace("$", "\\$") + "'"


dart = DART.read_text(encoding="utf-8")
if MARK not in dart:
    dart = dart.rstrip()[:-1].rstrip() + "\n\n" + MARK + "}\n"
hand = dart[: dart.index(MARK) + len(MARK)]
done = set(re.findall(r"^  List<BistAction> ([A-Z]{3}_\d{4})\(", hand, re.M))

# The order of catalog/README.md
files = list(dict.fromkeys(re.findall(r"\]\(([a-z]+/[a-z_]+\.md)\)", (CATALOG / "README.md").read_text(encoding="utf-8"))))
missing = {p.relative_to(CATALOG).as_posix() for p in CATALOG.glob("*/*.md")} - set(files)
if missing:
    sys.exit(f"Not in catalog/README.md: {sorted(missing)}")

out, codes, texts = [], set(), {}
for f in files:
    lines = (CATALOG / f).read_text(encoding="utf-8").splitlines()
    first = True
    for line in lines:
        m = ROW.match(line)
        if not m:
            continue
        cells = [plain(c) for c in re.split(r"(?<!\\)\|", line.strip())[1:-1]]
        code, name, given, steps, expected, priority, platform, method, _ = cells
        fn = code.replace("-", "_")
        codes.add(fn)
        texts[fn] = [files.index(f), name, given, steps, expected]
        if fn in done:
            continue
        if first:
            out.append(f"\n  // {lines[0].lstrip('# ')} ({f})\n")
            first = False
        out.append(
            f"\n  /// {code}: {name}. {priority} · {platform} · {method}\n".replace("[", r"\[").replace("<", "‹").replace(">", "›")
            + f"  List<BistAction> {fn}({{List<BistAction>? steps, int seconds = _testerTime}}) =>\n"
            + f"      steps ?? _byTester({text(f'{code} · {name}')}, {text(given)}, {text(steps)}, {text(expected)}, seconds);\n"
        )
unknown = done - codes
if unknown:
    sys.exit(f"Not in the catalog: {sorted(unknown)}")
DART.write_text(hand + "".join(out) + "}\n", encoding="utf-8")
print(f"{len(codes)} cases: {len(done)} written by hand, {len(codes) - len(done)} from the catalog")

mark = MARK.strip() + "\n"
dart = COMPONENT.read_text(encoding="utf-8")
if mark not in dart:
    dart = dart.rstrip() + "\n\n" + mark
out, checklists = [], {}
for f in sorted(p for p in COMPONENTS.glob("*.md") if p.stem != "README"):
    # Up to "Cases of its own": after it come the cases that do not fit, and those of some variants
    listed = re.findall(r"^\s*- \[([A-Z]{3}-\d{4})\. ", f.read_text(encoding="utf-8").split("\n## Cases of its own")[0], re.M)
    bad = [c for c in listed if c.replace("-", "_") not in codes]
    if bad or not listed:
        sys.exit(f"{f.name}: not in the catalog: {bad}")
    # `switch` is a Dart keyword
    name = {"switch": "Toggle"}.get(f.stem) or "".join(w.capitalize() for w in f.stem.split("_"))
    checklists[name[0].lower() + name[1:]] = [f.name, *dict.fromkeys(listed)]
    rows = "".join(f"  '{c}': " + ("null" if c.replace("-", "_") in done else f"c.{c.replace('-', '_')}") + ",\n" for c in dict.fromkeys(listed))
    out.append(f"\n/// components/{f.name}\n_Checklist _checklist{name}(_TestCase c) => {{\n{rows}}};\n")
COMPONENT.write_text(dart[: dart.index(mark) + len(mark)] + "".join(out), encoding="utf-8")
print(f"{len(out)} components")

row = lambda v: json.dumps(v, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")  # editor.html holds this in a script tag
CASES.write_text(
    "// Written by tools/update_testcase.py from docs/testcase: do not edit\n"
    "/** The files of docs/testcase/catalog */\n"
    f"export const CASE_FILES: string[] = {row(files)};\n"
    "/** Every case: [index in CASE_FILES, name, given, steps, expected result] */\n"
    "export const CASES: Record<string, [number, string, string, string, string]> = {\n"
    + "".join(f"  {k}: {row(v)},\n" for k, v in texts.items())
    + "};\n/** The checklist of each component: [file of docs/testcase/components, ...codes] */\n"
    "export const CHECKLISTS: Record<string, string[]> = {\n"
    + "".join(f"  {k}: {row(v)},\n" for k, v in checklists.items())
    + "};\n",
    encoding="utf-8",
)
