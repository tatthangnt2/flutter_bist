# Khởi tạo, mở chức năng (Init)

[English](../../../../testcase/catalog/function/init.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FIN · Liên quan: INV-03 (mở màn), RIN (khởi động app), SAZ (quyền), FST (cài đặt)
Kiểm mở một chức năng: từ mọi lối vào, đúng dữ liệu, đúng quyền, giá trị mặc định, hướng dẫn lần đầu.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Lối vào, quyền |
| 02 | Giá trị mặc định, lần đầu |

## 01. Lối vào, quyền

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FIN-0102 | Tên màn, nhãn đúng | Mở chức năng | 1. Xem tiêu đề, nhãn | Đúng tài liệu / thiết kế | P2 | Mọi | Tay, BIST | |
| FIN-0103 | Chưa đăng nhập / khách | Chưa đăng nhập | 1. Mở chức năng cần tài khoản | Chặn / mời đăng nhập, đúng thiết kế; đăng nhập xong quay về chức năng | P1 | Mọi | Tay | Liên quan SAZ |
| FIN-0104 | Không đủ quyền | Tài khoản thiếu quyền / vai trò | 1. Mở | Lối vào ẩn; mở trực tiếp (link) thì báo không có quyền | P1 | Mọi | Tay | Liên quan SAZ |
| FIN-0105 | Chức năng tắt theo cấu hình | Chức năng bị tắt (cấu hình từ xa, theo vùng, theo phiên bản) | 1. Tìm lối vào | Ẩn / báo đúng thiết kế, không lỗi | P2 | Mọi | Tay | |

## 02. Giá trị mặc định, lần đầu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FIN-0201 | Giá trị mặc định đúng | Màn tạo / lọc / cài đặt | 1. Mở | Giá trị mặc định đúng tài liệu | P1 | Mọi | Tay | |
| FIN-0202 | Mặc định an toàn với quyền riêng tư | Tuỳ chọn công khai / chia sẻ | 1. Mở | Mặc định là lựa chọn an toàn (như SPV) | P1 | Mọi | Tay | |
| FIN-0203 | Hướng dẫn lần đầu | Chức năng có hướng dẫn | 1. Mở lần đầu 2. Mở lần hai | Hiện lần đầu, bỏ qua được, không hiện lại | P3 | Mọi | Tay | |
| FIN-0204 | Mở khi chưa có dữ liệu cần thiết | Thiếu dữ liệu phải có trước (chưa có hồ sơ, chưa chọn tổ chức) | 1. Mở chức năng | Hướng dẫn bổ sung dữ liệu, không lỗi | P2 | Mọi | Tay | |
