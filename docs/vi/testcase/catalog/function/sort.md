# Sắp xếp (Sort)

[English](../../../../testcase/catalog/function/sort.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FSO · Liên quan: FLS-0103 (thứ tự mặc định), DUC-0104 (bảng chữ cái tiếng Việt), FPG (phân trang), FFL (lọc)
Kiểm sắp xếp: tăng / giảm theo từng tiêu chí, mục bằng nhau, chữ tiếng Việt, giữ thứ tự khi tải thêm và lọc.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Thứ tự đúng |

## 01. Thứ tự đúng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FSO-0101 | Tăng / giảm theo từng tiêu chí | Danh sách có nhiều tiêu chí sắp xếp | 1. Chọn từng tiêu chí, tăng rồi giảm | Thứ tự đúng | P1 | Mọi | Tay, BIST | |
| FSO-0102 | Mục bằng nhau ổn định | Nhiều mục cùng giá trị | 1. Sắp xếp 2. Làm mới | Thứ tự giữa các mục bằng nhau không nhảy lung tung | P3 | Mọi | Tay | |
| FSO-0104 | Số, ngày sắp theo giá trị | Cột số, ngày | 1. Sắp xếp | Theo giá trị số / thời gian, không theo chữ (10 sau 9) | P1 | Mọi | Tay | |
| FSO-0105 | Giá trị trống | Mục thiếu giá trị sắp xếp | 1. Sắp xếp | Mục trống ở đầu / cuối nhất quán (đúng thiết kế) | P3 | Mọi | Tay | |
| FSO-0106 | Giữ thứ tự khi tải thêm | Danh sách nhiều trang | 1. Sắp xếp 2. Tải thêm | Trang sau nối đúng thứ tự (sắp xếp phía máy chủ, không chỉ trang đầu) | P1 | Mọi | Tay | Liên quan FPG |
| FSO-0107 | Giữ thứ tự khi lọc, tìm | Đang sắp xếp | 1. Lọc / tìm | Kết quả vẫn theo thứ tự đã chọn | P2 | Mọi | Tay | |
| FSO-0108 | Nhớ lựa chọn sắp xếp | Đã chọn sắp xếp | 1. Rời màn, quay lại | Giữ / đặt lại, đúng thiết kế | P3 | Mọi | Tay | |
