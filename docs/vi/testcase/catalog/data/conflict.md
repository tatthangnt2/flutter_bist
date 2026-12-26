# Xung đột khi nhiều nơi sửa (Conflict)

[English](../../../../testcase/catalog/data/conflict.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DCF · Liên quan: DSY (đồng bộ), DDU-0103 (tạo trùng cùng lúc), DIT (nhất quán), SAZ (quyền đổi)
Kiểm khi hai thiết bị / hai người cùng sửa một dữ liệu, sửa dữ liệu đã bị xoá, hoặc sửa lúc mất mạng khi bản trên máy chủ đã đổi.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Hai nơi cùng sửa |
| 02 | Sửa dữ liệu đã đổi trạng thái |

## 01. Hai nơi cùng sửa

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DCF-0101 | Hai thiết bị sửa cùng bản ghi | Mở màn sửa cùng bản ghi trên máy A và B, cùng sửa một trường | 1. A lưu 2. B lưu sau | B được báo dữ liệu đã đổi và chọn giữ bản nào; không mất dữ liệu của A mà không báo | P1 | Mọi | Tay | |
| DCF-0102 | Thông báo xung đột dễ hiểu | Máy A và B đang sửa cùng một bản ghi, A đã lưu trước | 1. B lưu | Nói rõ ai / khi nào đã đổi, có cách tải lại không mất phần B đã nhập | P2 | Mọi | Tay | Liên quan UER-0301 |
| DCF-0103 | Hai người sửa trường khác nhau | Hai người sửa hai trường khác nhau của cùng bản ghi | 1. Cùng lưu | Đúng thiết kế (gộp, hoặc báo xung đột); không mất âm thầm trường của người kia; dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm" | P2 | Mọi | Tay | |
| DCF-0104 | Sửa offline khi máy chủ đã đổi | Sửa lúc mất mạng; trong lúc đó bản trên máy chủ bị sửa | 1. Có mạng lại | Đúng thiết kế (báo xung đột / quy tắc ghi đè); người dùng biết kết quả; dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm" | P2 | Mọi | Tay | Liên quan DSY |

## 02. Sửa dữ liệu đã đổi trạng thái

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DCF-0201 | Sửa bản ghi đã bị xoá | Đang mở màn sửa; người khác xoá bản ghi | 1. Lưu | Báo bản ghi không còn; không tạo lại ngoài ý muốn | P1 | Mọi | Tay | |
| DCF-0202 | Thao tác trên bản ghi đã đổi trạng thái | Bản ghi chuyển sang đã duyệt / đã đóng ở nơi khác | 1. Thao tác theo trạng thái cũ | Bị từ chối với lý do rõ; màn cập nhật trạng thái mới | P1 | Mọi | Tay | Liên quan FRU |
| DCF-0203 | Quyền bị thu hồi khi đang sửa | Đang sửa; quyền bị gỡ | 1. Lưu | Bị từ chối, báo không còn quyền | P2 | Mọi | Tay | Liên quan SAZ |
| DCF-0204 | Phiên bản cấu hình cũ | Thao tác dựa trên cấu hình cũ (giá, quy tắc vừa đổi) | 1. Gửi | Đúng thiết kế (áp quy tắc theo thời điểm thao tác / báo cần tải lại) | P3 | Mọi | Tay | |
