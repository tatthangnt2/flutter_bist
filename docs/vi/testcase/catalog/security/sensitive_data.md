# Dữ liệu nhạy cảm (Sensitive data)

[English](../../../../testcase/catalog/security/sensitive_data.md) · *Tiếng Việt*

Khía cạnh: Bảo mật (S) · Mã: SSD · Liên quan: SSG (lưu an toàn), SPV (quyền riêng tư), ICP-04 (chặn sao chép), CPL-0203 (chụp màn hình theo nền tảng), FPU-0203 (thông báo trên màn khoá), RER-0302 (log lỗi)
Kiểm dữ liệu nhạy cảm (mật khẩu, mã, CCCD, số tài khoản, tin nhắn riêng) không lộ: khi hiển thị, trong ảnh đa nhiệm, chụp / ghi màn hình, log, URL, thông báo, bộ nhớ tạm.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Khi hiển thị |
| 02 | Ảnh đa nhiệm, chụp / ghi màn hình |
| 03 | Log, URL, bộ nhớ tạm |

## 01. Khi hiển thị

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SSD-0101 | Che một phần dữ liệu nhạy cảm | Màn có số thẻ, số điện thoại, CCCD | 1. Xem | Che đúng thiết kế (vd. chỉ hiện 4 số cuối); có nút xem đủ nếu thiết kế cho | P1 | Mọi | Tay | |
| SSD-0102 | Mật khẩu, mã không hiện rõ mặc định | Ô mật khẩu, mã khôi phục, khoá | 1. Mở màn | Ẩn mặc định; hiện chỉ khi người dùng chọn | P1 | Mọi | Tay | |
| SSD-0103 | Dữ liệu người khác chỉ hiện khi được phép | Hồ sơ người khác có email, số điện thoại | 1. Xem hồ sơ | Theo cài đặt riêng tư của người đó | P1 | Mọi | Tay | Liên quan SPV |

## 02. Ảnh đa nhiệm, chụp / ghi màn hình

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SSD-0201 | Ảnh xem trước khi chuyển app | Đang ở màn nhạy cảm | 1. Mở màn chuyển app | Ảnh xem trước bị che (đúng thiết kế) | P2 | Android, iOS | Tay-máy thật | OWASP MASVS PLATFORM |
| SSD-0202 | Chụp màn hình màn nhạy cảm | Màn hiện khoá khôi phục, mật khẩu hoặc mã QR đăng nhập | 1. Chụp màn hình | Android: bị chặn; iOS: phát hiện / che, đúng thiết kế | P1 | Android, iOS | Tay-máy thật | |
| SSD-0203 | Ghi màn hình, chia sẻ màn hình | Đang ghi / chia sẻ màn hình | 1. Mở màn nhạy cảm | Nội dung bị che (đúng thiết kế) | P2 | Android, iOS | Tay-máy thật | |

## 03. Log, URL, bộ nhớ tạm

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SSD-0301 | Không ghi dữ liệu nhạy cảm vào log | Bản phát hành, xem log máy (adb logcat, Console) | 1. Đăng nhập, thao tác nhạy cảm 2. Xem log | Không có mật khẩu, token, OTP, dữ liệu cá nhân | P1 | Android, iOS | Cần chuyên gia | OWASP MASVS STORAGE |
| SSD-0302 | Không đưa dữ liệu nhạy cảm vào URL | Web / deep link | 1. Thao tác nhạy cảm 2. Xem URL, lịch sử trình duyệt | Không có token, mật khẩu, mã trong URL | P1 | Mọi | Tay | |
| SSD-0303 | Bộ nhớ tạm được xoá sau khi chép dữ liệu nhạy cảm | Chép mã khôi phục / số tài khoản (nếu cho chép) | 1. Chép 2. Chờ thời gian thiết kế | Bộ nhớ tạm được xoá (đúng thiết kế) | P3 | Mọi | Tay | |
| SSD-0304 | Hệ thống theo dõi lỗi không nhận dữ liệu nhạy cảm | Bản có gửi lỗi / thống kê | 1. Gây lỗi ở màn nhạy cảm 2. Xem báo cáo | Không chứa dữ liệu nhạy cảm | P1 | Mọi | Cần chuyên gia | |
