# Lưu trữ an toàn trên máy (Secure storage)

[English](../../../../testcase/catalog/security/secure_storage.md) · *Tiếng Việt*

Khía cạnh: Bảo mật (S) · Mã: SSG · Liên quan: STK-01 (lưu token), DST-0303 (đăng xuất xoá dữ liệu), DCH-0103 (cache không lẫn tài khoản), SSD (dữ liệu nhạy cảm)
Kiểm dữ liệu nhạy cảm lưu trên máy: được mã hoá / ở kho an toàn, không nằm trong bản sao lưu ngoài ý muốn, không đọc được từ ngoài app, bị xoá khi đăng xuất / xoá tài khoản. Token có tệp riêng `security/token.md`.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Nơi lưu, sao lưu |
| 02 | Khoá app |

## 01. Nơi lưu, sao lưu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SSG-0101 | Dữ liệu nhạy cảm được mã hoá trên máy | Tin nhắn, khoá mã hoá, dữ liệu cá nhân lưu offline | 1. Xem các tệp, cơ sở dữ liệu của app (máy root / bản thử) | Không đọc được bản rõ dữ liệu nhạy cảm | P1 | Android, iOS | Cần chuyên gia | OWASP MASVS STORAGE |
| SSG-0102 | Không lưu ở bộ nhớ chung | Tệp tải về, ảnh tạm | 1. Xem bộ nhớ chung / thư viện ảnh | Tệp nhạy cảm không nằm ở nơi app khác đọc được (trừ khi người dùng chủ động lưu) | P1 | Android | Cần chuyên gia | |
| SSG-0103 | Bản sao lưu máy | Sao lưu iCloud / Google | 1. Kiểm cấu hình sao lưu của app | Dữ liệu nhạy cảm loại khỏi sao lưu (đúng thiết kế) | P2 | Android, iOS | Cần chuyên gia | |
| SSG-0104 | Xoá dữ liệu khi xoá tài khoản | Tài khoản thử | 1. Xoá tài khoản 2. Xem dữ liệu trên máy | Không còn dữ liệu của tài khoản | P1 | Mọi | Cần chuyên gia | Liên quan SPV-0201 |

## 02. Khoá app

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SSG-0201 | Khoá app bằng PIN / sinh trắc (nếu có) | Bật khoá app | 1. Xuống nền quá thời gian 2. Quay lại | Yêu cầu mở khoá trước khi thấy nội dung | P2 | Android, iOS | Tay | |
| SSG-0202 | Nhập sai mã khoá nhiều lần | Bật khoá app | 1. Nhập sai tới ngưỡng | Chậm lại / khoá / đăng xuất, đúng thiết kế | P2 | Android, iOS | Tay | Liên quan SAB |
| SSG-0203 | Nội dung không lộ trước khi mở khoá | Bật khoá app | 1. Mở từ thông báo, từ màn chuyển app | Không thấy nội dung trước khi mở khoá | P2 | Android, iOS | Tay | Liên quan SSD-0201 |
| SSG-0204 | Khoá app không làm mất việc đang làm | Bật khoá app, đang soạn dở và mở trình chọn ảnh hoặc camera | 1. Chọn ảnh, quay về app 2. Mở khoá nếu được hỏi | Về đúng màn đang soạn, chữ còn, nhận được ảnh | P1 | Android, iOS | Tay-máy thật | Giáp ngoại lệ; liên quan INU-0502 |
