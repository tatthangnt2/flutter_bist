# Chỉnh sửa (Update)

[English](../../../../testcase/catalog/function/update.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FUP · Liên quan: DIT (nhất quán), DCF (xung đột), DNL-0105 (xoá giá trị), DVL (hợp lệ), SAZ (quyền sửa)
Kiểm sửa bản ghi: nạp dữ liệu hiện tại, sửa từng trường, lưu và cập nhật mọi nơi, không đổi gì, huỷ sửa, quyền sửa.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Sửa và lưu |
| 02 | Không đổi, huỷ, quyền |

## 01. Sửa và lưu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FUP-0101 | Màn sửa nạp sẵn dữ liệu hiện tại | Bản ghi có dữ liệu | 1. Mở sửa | Mọi trường có đúng giá trị hiện tại, kể cả tệp đính kèm | P1 | Mọi | Tay, BIST | |
| FUP-0102 | Sửa từng trường, lưu | Màn sửa | 1. Sửa một trường 2. Lưu 3. Đọc lại | Trường sửa đổi; trường khác giữ nguyên | P0 | Mọi | Tay, BIST | |
| FUP-0104 | Thêm / bỏ tệp đính kèm khi sửa | Bản ghi có tệp | 1. Bỏ một tệp, thêm một tệp 2. Lưu | Đúng tệp sau khi lưu | P1 | Mọi | Tay | |
| FUP-0105 | Dấu "đã sửa" (nếu thiết kế) | Nội dung công khai | 1. Sửa | Hiện "đã chỉnh sửa", thời gian sửa đúng | P3 | Mọi | Tay | |

## 02. Không đổi, huỷ, quyền

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FUP-0201 | Không đổi gì mà lưu | Màn sửa, không thay đổi | 1. Lưu | Đúng thiết kế (nút lưu vô hiệu / báo không có thay đổi / lưu không lỗi) | P3 | Mọi | Tay | |
| FUP-0202 | Huỷ sửa | Đã sửa vài trường | 1. Huỷ / Back 2. Chọn bỏ | Dữ liệu cũ giữ nguyên | P1 | Mọi | Tay | Liên quan FCA |
| FUP-0203 | Sửa sai dữ liệu | Màn sửa | 1. Nhập sai 2. Lưu | Báo lỗi (như DVL), dữ liệu cũ không bị ghi đè | P1 | Mọi | Tay | |
| FUP-0204 | Không có quyền sửa | Bản ghi người khác | 1. Tìm nút sửa 2. Mở link sửa trực tiếp | Không có nút; link trực tiếp bị từ chối | P0 | Mọi | Tay | Liên quan SAZ |
| FUP-0205 | Sửa khi không còn được phép sửa | Quy tắc chỉ cho sửa trong thời gian / trạng thái nhất định | 1. Sửa khi đã quá thời gian, hoặc khi bản ghi đã sang trạng thái không cho sửa | Bị chặn với lý do | P2 | Mọi | Tay | Liên quan FRU |
