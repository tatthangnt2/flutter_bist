# Điều kiện, quy tắc nghiệp vụ (Business rule)

[English](../../../../testcase/catalog/function/business_rule.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FRU · Liên quan: DVL-04 (ràng buộc giữa trường), DBV-0304 (giới hạn theo thời gian), DTZ-04 (hết hạn), SAZ (quyền), DCF-0202 (trạng thái đã đổi)
Ca khung để kiểm mọi quy tắc nghiệp vụ: mỗi quy tắc có ca thoả / không thoả, tổ hợp điều kiện (bảng quyết định), chuyển trạng thái, giới hạn theo vai trò và thời gian. Nội dung quy tắc cụ thể là ca riêng của bộ kiểm thử luồng.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Thoả / không thoả, tổ hợp điều kiện |
| 02 | Chuyển trạng thái |
| 03 | Vai trò, thời gian, cấu hình |

## 01. Thoả / không thoả, tổ hợp điều kiện

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FRU-0101 | Mỗi quy tắc có ca thoả và không thoả | Danh sách quy tắc từ tài liệu | 1. Với mỗi quy tắc, làm một lần thoả, một lần không thoả | Thoả: cho làm; không thoả: chặn kèm lý do | P0 | Mọi | Tay | |
| FRU-0102 | Tổ hợp nhiều điều kiện (bảng quyết định) | Quy tắc phụ thuộc nhiều điều kiện | 1. Lập bảng quyết định 2. Chạy mỗi cột | Kết quả mỗi cột đúng tài liệu | P1 | Mọi | Tay | |
| FRU-0103 | Hành động không áp dụng bị ẩn / vô hiệu | Quy tắc khiến hành động không áp dụng | 1. Xem màn | Hành động ẩn / vô hiệu, có giải thích (đúng thiết kế) | P2 | Mọi | Tay | Liên quan UST-02 |
| FRU-0104 | Quy tắc áp ở cả app và máy chủ | Quy tắc quan trọng | 1. Vượt quy tắc bằng cách gọi thẳng API (DEV) | Máy chủ chặn | P1 | Mọi | Cần chuyên gia | Liên quan DVL-0501 |
| FRU-0105 | Giới hạn ngầm có trong tài liệu | Phép tính có trần / sàn / làm tròn | 1. So code / kết quả với tài liệu | Mọi giới hạn ghi trong tài liệu nghiệp vụ | P2 | Mọi | Tay | |

## 02. Chuyển trạng thái

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FRU-0201 | Mọi chuyển trạng thái hợp lệ | Bản ghi có vòng đời (nháp → chờ duyệt → đã đăng → đóng) | 1. Đi qua từng chuyển trạng thái | Chuyển đúng, đúng người được phép | P1 | Mọi | Tay | |
| FRU-0202 | Chuyển trạng thái không hợp lệ bị chặn | Bản ghi có vòng đời (nháp → chờ duyệt → đã đăng → đóng) | 1. Thử chuyển bỏ qua bước / quay ngược không cho phép | Bị chặn | P1 | Mọi | Tay | |
| FRU-0203 | Hành động theo trạng thái | Mỗi trạng thái | 1. Xem hành động có thể làm | Đúng tài liệu (vd. đã đóng thì không sửa) | P2 | Mọi | Tay | |

## 03. Vai trò, thời gian, cấu hình

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FRU-0301 | Quy tắc theo vai trò | Nhiều vai trò | 1. Làm cùng thao tác với từng vai trò | Mỗi vai trò đúng quyền tài liệu | P1 | Mọi | Tay | Liên quan SAZ |
| FRU-0302 | Quy tắc theo thời gian | Quy tắc có mốc (hạn chót, giờ mở) | 1. Làm trước, đúng, sau mốc | Đúng tài liệu | P1 | Mọi | Tay | Liên quan DTZ |
| FRU-0304 | Đổi cấu hình quy tắc | Quy tắc cấu hình được (quản trị) | 1. Đổi cấu hình 2. Làm thao tác | Áp quy tắc mới, đúng thời điểm thiết kế | P2 | Mọi | Tay | Liên quan DCF-0204 |
