# Giả mạo, sửa dữ liệu, sửa app (Tampering)

[English](../../../../testcase/catalog/security/tampering.md) · *Tiếng Việt*

Khía cạnh: Bảo mật (S) · Mã: STM · Liên quan: SAZ-0202 (đổi mã người dùng trong yêu cầu), FRU-0104 (quy tắc ở máy chủ), SCF (cấu hình)
Kiểm app và máy chủ chống sửa dữ liệu gửi lên, sửa dữ liệu lưu trên máy, sửa / đóng gói lại app, chạy trên máy đã root / jailbreak, trình giả lập.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Sửa dữ liệu gửi lên, lưu trên máy |
| 02 | Môi trường không tin cậy |

## 01. Sửa dữ liệu gửi lên, lưu trên máy

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| STM-0101 | Sửa giá, số lượng, điểm gửi lên | Yêu cầu có giá / số lượng / điểm (DEV) | 1. Sửa giá trị trong yêu cầu | Máy chủ tính lại / từ chối, không tin giá trị app gửi | P0 | Mọi | Cần chuyên gia | Liên quan FRU-0104 |
| STM-0102 | Gửi lại yêu cầu cũ (replay) | Yêu cầu đã thực hiện (thanh toán, nhận thưởng) | 1. Gửi lại y hệt | Không thực hiện lần hai | P1 | Mọi | Cần chuyên gia | Liên quan DDU |
| STM-0103 | Sửa dữ liệu lưu trên máy | Dữ liệu cài đặt / trạng thái lưu trên máy (máy root, DEV) | 1. Sửa tệp / tuỳ chọn lưu của app 2. Mở app | Không vượt được quy tắc (vd. mở khoá tính năng trả phí); app không crash | P2 | Android | Cần chuyên gia | |
| STM-0104 | Sửa giờ máy để vượt giới hạn thời gian | Quy tắc theo thời gian (hết hạn, mỗi ngày một lần) | 1. Đổi giờ máy | Không vượt được (máy chủ dùng giờ của mình) | P2 | Mọi | Tay | Liên quan DTZ-0304 |

## 02. Môi trường không tin cậy

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| STM-0201 | Máy đã root / jailbreak | Máy root / jailbreak | 1. Mở app, dùng | Đúng thiết kế (cảnh báo / chặn tính năng nhạy cảm / cho chạy) | P3 | Android, iOS | Cần chuyên gia | |
| STM-0202 | Trình giả lập | Máy ảo Android / Simulator | 1. Mở app | Đúng thiết kế | P3 | Android, iOS | Tay | |
| STM-0203 | App bị sửa, ký lại | Gói app đã ký lại bằng khoá khác | 1. Cài, mở | Đúng thiết kế (phát hiện / dịch vụ máy chủ từ chối) | P3 | Android | Cần chuyên gia | |
| STM-0204 | Bản phát hành không mở gỡ lỗi | Bản store | 1. Kiểm cờ debuggable / gắn trình gỡ lỗi | Không gỡ lỗi được | P2 | Android, iOS | Cần chuyên gia | Liên quan SCF |
