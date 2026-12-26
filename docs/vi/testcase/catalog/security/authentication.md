# Xác thực (Authentication)

[English](../../../../testcase/catalog/security/authentication.md) · *Tiếng Việt*

Khía cạnh: Bảo mật (S) · Mã: SAU · Liên quan: SSS (phiên), STK (token), SAB (chống dò, giới hạn), DFM-03 (mật khẩu), IIP-0701 (tự điền), CDV-0202 (máy không sinh trắc)
Kiểm đăng nhập, đăng ký, quên mật khẩu, OTP, sinh trắc học, đăng nhập bằng tài khoản bên ngoài / mã QR.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Chỉ thử trên máy chủ DEV với tài khoản thử; không thử dò mật khẩu trên Production.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Đăng nhập |
| 02 | Quên mật khẩu, đổi mật khẩu |
| 03 | OTP |
| 04 | Sinh trắc học, đăng nhập bên ngoài, mã QR |

## 01. Đăng nhập

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SAU-0101 | Đăng nhập đúng | Tài khoản thử | 1. Nhập đúng 2. Đăng nhập | Vào app, đúng tài khoản | P0 | Mọi | Tay, BIST | |
| SAU-0102 | Sai mật khẩu, tài khoản không tồn tại | Tài khoản thử | 1. Sai mật khẩu 2. Tài khoản không có | Báo chung chung (không lộ tài khoản có tồn tại hay không, đúng thiết kế) | P1 | Mọi | Tay | OWASP ASVS 4.0 V2 |
| SAU-0103 | Sai nhiều lần | Tài khoản thử | 1. Nhập sai liên tục | Khoá tạm / captcha / chậm lại sau ngưỡng | P1 | Mọi | Tay | Liên quan SAB |
| SAU-0104 | Tài khoản bị khoá / chưa kích hoạt | Tài khoản khoá / chưa xác minh | 1. Đăng nhập | Báo rõ trạng thái và cách xử lý | P2 | Mọi | Tay | |
| SAU-0105 | Mật khẩu không lộ khi gửi | Công cụ xem yêu cầu (DEV) | 1. Đăng nhập | Mật khẩu chỉ gửi qua HTTPS trong thân yêu cầu, không ở URL, không ở log | P1 | Mọi | Cần chuyên gia | Liên quan SEN, SSD |

## 02. Quên mật khẩu, đổi mật khẩu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SAU-0201 | Quên mật khẩu phải xác minh trước khi đổi | Chức năng quên mật khẩu | 1. Yêu cầu quên mật khẩu bằng email / số điện thoại của người khác | Mật khẩu hiện tại không đổi cho tới khi chủ tài khoản xác minh (OTP / link) | P0 | Mọi | Tay | |
| SAU-0202 | Link / mã đặt lại hết hạn, dùng một lần | Đã nhận link / mã | 1. Dùng lần hai 2. Dùng sau hạn | Bị từ chối | P1 | Mọi | Tay | |
| SAU-0203 | Đổi mật khẩu cần mật khẩu cũ | Đang đăng nhập | 1. Đổi mật khẩu sai mật khẩu cũ | Bị từ chối | P1 | Mọi | Tay | |
| SAU-0204 | Đổi mật khẩu huỷ phiên khác | Đăng nhập trên hai máy | 1. Đổi mật khẩu trên máy A | Máy B bị đăng xuất (đúng thiết kế) | P2 | Mọi | Tay | Liên quan SSS |
| SAU-0205 | Mật khẩu mới theo quy tắc | Màn đặt mật khẩu | 1. Đặt mật khẩu yếu / trùng mật khẩu cũ | Bị từ chối theo quy tắc (đúng thiết kế) | P2 | Mọi | Tay | Liên quan DFM-0302 |
| SAU-0206 | Đặt mật khẩu lần đầu cho tài khoản bên ngoài | Tài khoản tạo bằng Google, Apple, chưa có mật khẩu | 1. Mở đổi mật khẩu | Không đòi mật khẩu cũ; xác minh chủ tài khoản bằng cách khác rồi mới cho đặt | P2 | Mọi | Tay | Ngoại lệ; liên quan SAU-0203 |
| SAU-0207 | Máy đang đổi mật khẩu vẫn dùng tiếp | Đăng nhập trên hai máy | 1. Đổi mật khẩu trên máy A | Máy A dùng tiếp, không bị đá ra giữa chừng | P2 | Mọi | Tay | Ngoại lệ; liên quan SAU-0204 |

## 03. OTP

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SAU-0301 | OTP gắn với người nhận | Hai tài khoản cùng xin OTP | 1. Dùng OTP của A cho B | Bị từ chối | P0 | Mọi | Tay | |
| SAU-0302 | OTP dùng một lần | Đã dùng OTP | 1. Dùng lại | Bị từ chối | P0 | Mọi | Tay | |
| SAU-0303 | OTP hết hạn | Chờ quá thời hạn | 1. Nhập OTP | Bị từ chối, có nút gửi lại | P1 | Mọi | Tay | |
| SAU-0304 | Giới hạn số lần nhập sai OTP | Đang ở màn nhập OTP | 1. Nhập sai liên tục tới ngưỡng | Khoá OTP đó, phải xin mã mới | P1 | Mọi | Tay | Liên quan SAB |
| SAU-0305 | Gửi lại OTP có giới hạn | Màn OTP | 1. Bấm gửi lại liên tục | Có thời gian chờ giữa hai lần, giới hạn số lần | P1 | Mọi | Tay | Liên quan SAB |

## 04. Sinh trắc học, đăng nhập bên ngoài, mã QR

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SAU-0401 | Bật / tắt đăng nhập sinh trắc học | Máy có vân tay / khuôn mặt | 1. Bật 2. Đăng nhập bằng sinh trắc 3. Tắt | Đúng; tắt thì không dùng được nữa | P2 | Android, iOS | Tay-máy thật | |
| SAU-0402 | Thêm vân tay / khuôn mặt mới trên máy | Đã bật sinh trắc trong app | 1. Thêm vân tay mới ở cài đặt máy 2. Mở app | Yêu cầu nhập lại mật khẩu (đúng thiết kế) | P2 | Android, iOS | Tay-máy thật | OWASP MASVS AUTH |
| SAU-0403 | Đăng nhập bằng tài khoản bên ngoài | Google / Apple / Zalo | 1. Đăng nhập 2. Huỷ giữa chừng | Đúng tài khoản; huỷ về màn đăng nhập không lỗi | P1 | Mọi | Tay-máy thật | |
| SAU-0404 | Đăng nhập bằng mã QR từ máy khác | Máy đã đăng nhập quét mã trên máy mới | 1. Quét 2. Xác nhận / từ chối | Xác nhận mới đăng nhập; mã hết hạn nhanh; từ chối thì máy mới không vào được | P1 | Mọi | Tay-máy thật | |
| SAU-0405 | Đăng xuất khỏi tài khoản bên ngoài | Đăng nhập bằng Google | 1. Đăng xuất app 2. Đăng nhập lại | Cho chọn lại tài khoản (đúng thiết kế) | P3 | Mọi | Tay | |
