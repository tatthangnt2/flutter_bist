# Đối chiếu kịch bản BIST với kho ca: ca nào đã có kịch bản (mã ca ghi trong `tags` của kịch bản), ca nào ghi
# "Cách kiểm" là BIST mà chưa có kịch bản, và mã ca trong kịch bản không có trong kho (gõ sai, ca đã xoá).
# Chạy: python3 -X utf8 scripts/bist-coverage.py <thư mục testcase> <thư mục kịch bản> [<thư mục kịch bản> ...]
# Thư mục kịch bản: tệp `.json` (cây BistSuite), `.bist` (Dart rút gọn, hoặc JSON ở bản cũ) và `.ts`, tìm cả thư mục con.
# `.bist`, `.ts` đọc `tags: [...]` bằng biểu thức, nên chỉ biết tệp nào có mã ca, không biết bài nào; bỏ qua dòng chú thích `//`.
# In bảng theo nhóm ca, rồi danh sách thiếu (tối đa 30 dòng, thêm --all để in hết). Thoát mã 1 khi có mã ca lạ.
import json
import re
import sys
from pathlib import Path

args = [a for a in sys.argv[1:] if not a.startswith("--")]
show_all = "--all" in sys.argv
if len(args) < 2:
    sys.exit("usage: <testcase folder> <script folder> ...")
ROOT, DIRS = Path(args[0]), [Path(a) for a in args[1:]]
ROW = re.compile(r"^\| ([A-Z]{3}-\d{4}) \|")
CASE_ID = re.compile(r"^[A-Z]{3}-\d{4}$")
CODE_TAGS = re.compile(r"\btags['\"]?\s*:\s*(?:const\s*)?(?:<String>\s*)?\[([^\]]*)\]")

# Kho ca: mã -> (tệp, cách kiểm)
cases = {}
for f in sorted((ROOT / "catalog").glob("*/*.md")):
    rel = f.relative_to(ROOT / "catalog").as_posix()
    for ln in f.read_text(encoding="utf-8").splitlines():
        m = ROW.match(ln)
        if m:
            cols = [c.strip() for c in ln.strip().strip("|").split("|")]
            cases[m.group(1)] = (rel, cols[7] if len(cols) > 7 else "")

# Kịch bản: mã ca -> các nơi dẫn tới
covered = {}


def walk(node, inherited, where):
    tags = inherited | set(node.get("tags") or [])
    if node.get("type") == "case":
        for t in tags:
            if CASE_ID.match(t):
                covered.setdefault(t, set()).add(f"{where}#{node.get('id') or node.get('name')}")
    for u in node.get("units") or []:
        walk(u, tags, where)


def scan_code(text, where):
    text = "\n".join(ln for ln in text.splitlines() if not ln.lstrip().startswith("//"))
    for m in CODE_TAGS.finditer(text):
        for t in re.findall(r"['\"]([^'\"]+)['\"]", m.group(1)):
            if CASE_ID.match(t):
                covered.setdefault(t, set()).add(where)


for d in DIRS:
    for f in sorted(d.rglob("*")):
        if not f.is_file():
            continue
        if f.suffix == ".bist" and not f.read_text(encoding="utf-8").lstrip("\ufeff \t\r\n").startswith("{"):
            scan_code(f.read_text(encoding="utf-8"), f.name)
        elif f.suffix in (".json", ".bist"):
            try:
                walk(json.loads(f.read_text(encoding="utf-8-sig")), set(), f.name)
            except (ValueError, AttributeError):
                print(f"Skip {f}: not a JSON script")
        elif f.suffix == ".ts" and not f.name.endswith(".d.ts"):
            scan_code(f.read_text(encoding="utf-8"), f.name)

unknown = sorted(t for t in covered if t not in cases)
groups = {}
for code, (rel, how) in cases.items():
    g = groups.setdefault(rel, [0, 0, 0])
    g[0] += 1
    g[1] += "BIST" in how
    g[2] += code in covered

print("| Case group | Cases | Marked BIST | Has script |")
print("|---|---|---|---|")
for rel, (n, b, c) in sorted(groups.items()):
    if b or c:
        print(f"| {rel} | {n} | {b} | {c} |")
total = [sum(g[i] for g in groups.values()) for i in range(3)]
print(f"| **Total** | {total[0]} | {total[1]} | {total[2]} |")

missing = sorted(c for c, (_, how) in cases.items() if "BIST" in how and c not in covered)
print(f"\nMarked BIST but no script yet: {len(missing)}")
for c in missing if show_all else missing[:30]:
    print(f"- {c} ({cases[c][0]})")
if len(missing) > 30 and not show_all:
    print(f"- … {len(missing) - 30} more cases (add --all)")
if unknown:
    print(f"\nCase codes in scripts not found in the catalog: {len(unknown)}")
    for t in unknown:
        print(f"- {t}: {', '.join(sorted(covered[t]))}")
sys.exit(1 if unknown else 0)
