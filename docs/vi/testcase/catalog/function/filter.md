# Lọc (Filter)

[English](../../../../testcase/catalog/function/filter.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FFL · Liên quan: FSE (tìm kiếm), FSO (sắp xếp), UEM-0202 (lọc không có kết quả), IRP-0302 (đổi bộ lọc nhanh), URE (thanh lọc trên màn nhỏ)
Kiểm bộ lọc: đúng tập kết quả, kết hợp nhiều bộ lọc, bỏ lọc, nhớ bộ lọc, kết hợp với tìm kiếm và sắp xếp.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Kết quả lọc |
| 02 | Bỏ lọc, nhớ bộ lọc, giao diện bộ lọc |

## 01. Kết quả lọc

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FFL-0101 | Mỗi bộ lọc cho đúng kết quả | Dữ liệu đủ các loại | 1. Chọn từng giá trị lọc | Chỉ mục thoả; không sót mục thoả | P0 | Mọi | Tay, BIST | |
| FFL-0102 | Kết hợp nhiều bộ lọc | Nhiều bộ lọc | 1. Chọn nhiều bộ lọc | Kết quả thoả tất cả các bộ lọc khác nhau; nhiều giá trị trong cùng một bộ lọc thì thoả một trong số đó | P1 | Mọi | Tay, BIST | |
| FFL-0103 | Lọc "Tất cả" đầy đủ | Bộ lọc có "Tất cả" | 1. Chọn "Tất cả" | Hiện đủ mọi mục | P1 | Mọi | Tay | |
| FFL-0104 | Lọc + tìm kiếm + sắp xếp | Có cả ba | 1. Kết hợp | Kết quả thoả cả ba; sắp xếp đúng | P2 | Mọi | Tay | Liên quan FSE, FSO |
| FFL-0105 | Lọc khoảng (ngày, giá) | Bộ lọc từ – đến | 1. Lọc ở biên khoảng | Mục ở biên được tính đúng (gồm / không gồm, đúng thiết kế) | P2 | Mọi | Tay | Liên quan DBV, DTZ |

## 02. Bỏ lọc, nhớ bộ lọc, giao diện bộ lọc

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FFL-0201 | Bỏ lọc về đầy đủ | Đang lọc | 1. Bỏ từng bộ lọc / xoá hết | Về danh sách đầy đủ | P1 | Mọi | Tay | |
| FFL-0202 | Nhớ bộ lọc khi quay lại | Đang lọc | 1. Mở chi tiết 2. Quay lại | Bộ lọc còn (đúng thiết kế) | P2 | Mọi | Tay | |
| FFL-0203 | Thấy rõ đang lọc gì | Đang lọc | 1. Xem | Bộ lọc đang chọn hiện rõ; có số bộ lọc đang bật (đúng thiết kế) | P2 | Mọi | Tay | |
| FFL-0204 | Thanh lọc dùng được trên màn nhỏ | Màn nhỏ / web thu hẹp | 1. Chọn bộ lọc cuối thanh | Cuộn / xuống dòng được, chọn được mọi bộ lọc | P1 | Mọi | Tay | |
| FFL-0206 | Tạo hoặc sửa mục không khớp bộ lọc đang bật | Đang bật một bộ lọc | 1. Tạo hoặc sửa một mục để nó không khớp bộ lọc | Có báo đã lưu; mục không nằm lẫn trong danh sách đang lọc, bỏ lọc thì thấy | P2 | Mọi | Tay | Ngoại lệ; liên quan FCR-0103 |
