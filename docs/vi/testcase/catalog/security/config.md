# Cấu hình bảo mật (Config)

[English](../../../../testcase/catalog/security/config.md) · *Tiếng Việt*

Khía cạnh: Bảo mật (S) · Mã: SCF · Liên quan: STM-0204 (không mở gỡ lỗi), SAP-0302 (tài liệu API), STK-02 (khoá, bí mật)
Kiểm cấu hình của bản phát hành: không còn công cụ thử, máy chủ đúng, không tài khoản mặc định, quyền xin đúng mức cần.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Bản phát hành |

## 01. Bản phát hành

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SCF-0101 | Không còn menu thử, chuyển máy chủ | Bản store | 1. Tìm menu thử, nút chuyển máy chủ, cử chỉ bí mật | Không có (trừ khi chủ ý giữ cho tester và có bảo vệ) | P0 | Mọi | Tay | |
| SCF-0102 | Trỏ đúng máy chủ Production | Bản store | 1. Xem host trong log / yêu cầu | Đúng máy chủ Production; bản thử trỏ DEV | P0 | Mọi | Tay | |
| SCF-0103 | Log chi tiết tắt | Bản store | 1. Xem log máy | Không in log chi tiết, không in dữ liệu nhạy cảm | P1 | Android, iOS | Cần chuyên gia | Liên quan SSD-0301 |
| SCF-0104 | Không có tài khoản / mật khẩu mặc định | Hệ thống mới cài / bản phát hành | 1. Thử tài khoản mặc định (admin / admin) | Không đăng nhập được | P0 | Mọi | Cần chuyên gia | |
| SCF-0105 | Quyền khai báo đúng mức cần | Tệp khai báo quyền (AndroidManifest, Info.plist) | 1. So quyền khai báo với tính năng dùng | Không khai quyền thừa; có chuỗi giải thích cho mỗi quyền iOS | P2 | Android, iOS | Cần chuyên gia | Liên quan SOP |
| SCF-0106 | Cấu hình mạng không cho HTTP thường | Cấu hình bảo mật mạng của app | 1. Xem cấu hình | Không bật cho phép HTTP thường (trừ ngoại lệ có lý do) | P1 | Android, iOS | Cần chuyên gia | Liên quan SEN-0101 |
| SCF-0107 | Mặc định máy chủ an toàn | Cấu hình máy chủ | 1. Rà: chính sách xác thực mặc định, CORS, tiêu đề bảo mật | Mặc định chặn; chỉ mở chỗ cần (đúng thiết kế) | P1 | Mọi | Cần chuyên gia | |
