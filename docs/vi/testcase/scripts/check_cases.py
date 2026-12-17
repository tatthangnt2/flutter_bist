# Kiểm kho ca kiểm thử: mã ca, số cột, mã được dẫn, số ca ở catalog/README.md, Kết quả / Điều kiện trước "Như <mã>",
# mã đã xoá ở retired.md nếu có tệp này (không cấp lại, không được dẫn tới).
# Chạy: python3 -X utf8 scripts/check_cases.py [<thư mục testcase>] (bỏ trống: thư mục chứa scripts/)
# Thoát mã 0 khi không có lỗi; in từng lỗi một dòng "<tệp>:<dòng>: <lỗi>".
import re
import sys
from pathlib import Path

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent
CASE = ROOT / "catalog"
ROW = re.compile(r"^\| ([A-Z]{3})-(\d{2})(\d{2}) \|")
HEAD = re.compile(r"^## (\d{2})\. ")
CODE_LINE = re.compile(r"Mã: ([A-Z]{3})\b")
REF = re.compile(r"(?<![A-Za-z0-9-])([A-Z]{3})-(\d{4}|\d{2})(?![0-9])")
SAME_AS = re.compile(r"^\s*(Như|như)\s+[A-Z]{3}-\d{2,4}\b")

errors = []
codes = {}          # mã ca -> (tệp, dòng)
clusters = set()    # (mã nhóm nhỏ, số cụm)
counts = {}         # tệp tương đối -> số ca
refs = []           # (tệp, dòng, mã được dẫn)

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
        errors.append(f"{rel}:1: thiếu dòng 'Mã: XXX' ở đầu tệp")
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
            errors.append(f"{rel}:{i}: {code} sai mã nhóm nhỏ (tệp là {group})")
        if cluster and c != cluster:
            errors.append(f"{rel}:{i}: {code} nằm dưới cụm {cluster}")
        if code in codes:
            errors.append(f"{rel}:{i}: {code} trùng với {codes[code][0]}:{codes[code][1]}")
        else:
            codes[code] = (rel, i)
        cells = [x.strip() for x in ln.strip().strip("|").split("|")]
        if len(cells) != 9:
            errors.append(f"{rel}:{i}: {code} có {len(cells)} cột, cần 9")
        elif SAME_AS.match(cells[4]):
            errors.append(f"{rel}:{i}: {code} có Kết quả chỉ là '{cells[4][:30]}'")
        elif re.match(r"^[Nn]hư (trên|[A-Z]{3}-\d{4})$", cells[2]):
            errors.append(f"{rel}:{i}: {code} có Điều kiện trước chỉ là '{cells[2]}' (dòng ca phải đọc riêng được)")
    counts[rel] = n

# Mã đã xoá (retired.md): không cấp lại, không được dẫn tới.
retired = {}
renamed = {}         # mã nhóm nhỏ cũ -> mã mới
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
        errors.append(f"{rel}:{i}: {code} đã xoá (retired.md), không cấp lại")
for code, target in retired.items():
    if target not in codes:
        errors.append(f"retired.md: {code} trùng với {target}, mã này không có trong kho")

# Mã được dẫn phải có thật (trong catalog/ và components/).
for f in sorted((ROOT / "components").glob("*.md")):
    rel = f.relative_to(ROOT).as_posix()
    for i, ln in enumerate(f.read_text(encoding="utf-8").splitlines(), 1):
        for r in REF.finditer(ln):
            refs.append((rel, i, r.group(1), r.group(2)))
groups = {g for g, _ in clusters}
for rel, i, g, num in refs:
    if g in renamed:
        errors.append(f"{rel}:{i}: mã nhóm {g} đã đổi thành {renamed[g]}")
        continue
    if g not in groups:
        continue  # không phải mã của kho (vd. REQ, chữ viết tắt)
    if len(num) == 4 and f"{g}-{num}" in retired:
        errors.append(f"{rel}:{i}: dẫn tới {g}-{num} đã xoá, đổi sang {retired[f'{g}-{num}']}")
    elif len(num) == 4 and f"{g}-{num}" not in codes:
        errors.append(f"{rel}:{i}: dẫn tới {g}-{num} không có")
    if len(num) == 2 and (g, num) not in clusters:
        errors.append(f"{rel}:{i}: dẫn tới cụm {g}-{num} không có")

# catalog/README.md khớp số ca thật.
cat = (CASE / "README.md").read_text(encoding="utf-8")
for line in cat.splitlines():
    m = re.match(r"^\| ([A-Z]{3}) \| \[?`([a-z_]+\.md)`\]?(?:\(([^)]+)\))? \| [^|]+ \| (\d+) \|", line)
    if not m:
        continue
    g, fname, link, n = m.groups()
    hit = [k for k in counts if k.endswith("/" + fname) and codes and any(c.startswith(g + "-") and codes[c][0] == k for c in codes)]
    real = counts[hit[0]] if hit else 0
    if int(n) != real:
        errors.append(f"catalog/README.md: {g} ghi {n} ca, thực tế {real}")

for e in errors:
    print(e)
print(f"Tổng: {len(codes)} ca, {len(counts)} tệp, {len(retired)} mã đã xoá, {len(errors)} lỗi")
sys.exit(1 if errors else 0)
