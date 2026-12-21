# Đếm lại số ca ở catalog/README.md: cột "Số ca" của từng nhóm nhỏ, bảng tổng theo khía cạnh, dòng Tổng.
# Danh sách nhóm nhỏ lấy từ chính catalog/README.md; nhóm mới thì thêm dòng `| <mã> | [`<tệp>`](<khía cạnh>/<tệp>) | <tên> | 0 | Có |` trước.
# Chạy: python3 -X utf8 scripts/update-catalog.py [<thư mục testcase>] (bỏ trống: thư mục chứa scripts/)
import re
import sys
from pathlib import Path

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent
CAT = ROOT / "catalog"
README = CAT / "README.md"
GROUP = re.compile(r"^(\| ([A-Z]{3}) \| \[`[a-z_]+\.md`\]\(([a-z_]+)/([a-z_]+\.md)\) \| [^|]+ \| )\d+( \|.*)$")
ASPECT = re.compile(r"^(\| [^|]+ \| [A-Z] \| `([a-z_]+)/` \| )\d+ \| \d+ \|$")

lines = README.read_text(encoding="utf-8").splitlines()
groups = {}   # khía cạnh -> [số nhóm nhỏ, số ca]
listed = set()
for i, ln in enumerate(lines):
    m = GROUP.match(ln)
    if not m:
        continue
    head, code, aspect, name, tail = m.groups()
    path = CAT / aspect / name
    n = len(re.findall(rf"^\| {code}-\d{{4}} \|", path.read_text(encoding="utf-8"), re.M)) if path.exists() else 0
    lines[i] = f"{head}{n}{tail}"
    g = groups.setdefault(aspect, [0, 0])
    g[0] += 1
    g[1] += n
    listed.add(f"{aspect}/{name}")
for i, ln in enumerate(lines):
    m = ASPECT.match(ln)
    if m:
        g = groups.get(m.group(2), [0, 0])
        lines[i] = f"{m.group(1)}{g[0]} | {g[1]} |"
    elif ln.startswith("| **Tổng**"):
        lines[i] = f"| **Tổng** | | | **{sum(g[0] for g in groups.values())}** | **{sum(g[1] for g in groups.values())}** |"
README.write_text("\n".join(lines) + "\n", encoding="utf-8")

missing = sorted(f.relative_to(CAT).as_posix() for f in CAT.glob("*/*.md") if f.relative_to(CAT).as_posix() not in listed)
for f in missing:
    print(f"Missing row in catalog/README.md: {f}")
print(f"{sum(g[0] for g in groups.values())} subgroups, {sum(g[1] for g in groups.values())} cases")
sys.exit(1 if missing else 0)
