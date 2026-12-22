# Token, thông tin xác thực (Token)

[English](../../../../testcase/catalog/security/token.md) · *Tiếng Việt*

Khía cạnh: Bảo mật (S) · Mã: STK · Liên quan: SSS (phiên), SSG (lưu an toàn), SAP-0102 (khoá ký), SSD-0301 (log)
Kiểm token và thông tin xác thực trên máy: nơi lưu, xoá khi đăng xuất / gỡ app, không lộ ra ngoài, khoá bí mật không nằm trong app / repo.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Lưu và xoá token |
| 02 | Khoá, bí mật của app |

## 01. Lưu và xoá token

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| STK-0101 | Token lưu trong kho an toàn | App đã đăng nhập (máy root / bản thử) | 1. Xem nơi lưu token | Keychain / Keystore / bộ lưu mã hoá; không trong tệp thường, không trong tuỳ chọn thường | P1 | Android, iOS | Cần chuyên gia | |
| STK-0102 | Đăng xuất xoá token trên máy | Đã đăng nhập | 1. Đăng xuất 2. Xem kho lưu | Token không còn | P0 | Mọi | Cần chuyên gia | |
| STK-0103 | Gỡ app rồi cài lại | Đã đăng nhập; gỡ app | 1. Cài lại, mở | Không tự đăng nhập bằng token cũ (iOS Keychain có thể còn: đúng thiết kế, có xử lý) | P2 | Android, iOS | Tay-máy thật | |
| STK-0104 | Web: token không đọc được bằng script khác | Web | 1. Kiểm nơi lưu token (cookie HttpOnly / bộ nhớ) | Đúng thiết kế; không để token trong nơi script bên thứ ba đọc được | P2 | Web | Cần chuyên gia | OWASP ASVS 4.0 V3 |
| STK-0105 | Token không đi tới máy chủ khác | Yêu cầu tới dịch vụ bên thứ ba (ảnh, CDN) | 1. Xem tiêu đề yêu cầu | Chỉ gắn token cho máy chủ của app (cùng nguồn) | P1 | Mọi | Cần chuyên gia | |

## 02. Khoá, bí mật của app

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| STK-0201 | Không nhúng khoá máy chủ trong app | Gói app (APK / IPA / bản web) | 1. Tìm chuỗi khoá trong gói | Không có khoá bí mật của máy chủ; chỉ có khoá công khai được phép | P1 | Mọi | Cần chuyên gia | |
| STK-0202 | Không có bí mật trong repo / tệp cấu hình đã commit | Repo backend, app | 1. Rà tệp cấu hình (chỉ in tên khoá) | Khoá ký, mật khẩu dịch vụ nằm ở kho bí mật / biến môi trường | P0 | Mọi | Cần chuyên gia | |
| STK-0203 | Khoá lộ thì xoay được | Kịch bản khoá bị lộ | 1. Xoay khoá theo quy trình | Token cũ hết hiệu lực, app đăng nhập lại được | P2 | Mọi | Cần chuyên gia | |
