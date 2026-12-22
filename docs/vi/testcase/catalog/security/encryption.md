# Mã hoá, kết nối an toàn (Encryption)

[English](../../../../testcase/catalog/security/encryption.md) · *Tiếng Việt*

Khía cạnh: Bảo mật (S) · Mã: SEN · Liên quan: SSG (lưu an toàn), STK (token), SAU-0105 (mật khẩu khi gửi), CNW-0202 (VPN, proxy)
Kiểm kết nối luôn an toàn (HTTPS, chứng chỉ) và tính năng mã hoá đầu cuối (nếu có): khoá thiết bị, đăng nhập máy mới, khôi phục khoá, mã an toàn.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Kết nối an toàn |
| 02 | Mã hoá đầu cuối |

## 01. Kết nối an toàn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SEN-0101 | Mọi kết nối dùng HTTPS | Công cụ xem lưu lượng (proxy trên DEV) | 1. Dùng luồng chính | Không có yêu cầu HTTP thường (kể cả ảnh, phông, thống kê) | P0 | Mọi | Cần chuyên gia | OWASP MASVS NETWORK |
| SEN-0102 | Chứng chỉ sai bị từ chối | Proxy với chứng chỉ tự ký không tin cậy | 1. Mở app qua proxy | App không kết nối, báo lỗi; không bỏ qua kiểm chứng chỉ | P1 | Mọi | Cần chuyên gia | |
| SEN-0103 | Ghim chứng chỉ (nếu thiết kế) | App có ghim chứng chỉ | 1. Dùng proxy có chứng chỉ được máy tin cậy | Bị từ chối | P3 | Android, iOS | Cần chuyên gia | |
| SEN-0104 | Kết nối thời gian thực an toàn | Chat / trực tiếp dùng WebSocket | 1. Xem kết nối | Dùng wss / TLS | P1 | Mọi | Cần chuyên gia | |

## 02. Mã hoá đầu cuối

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SEN-0201 | Đăng nhập máy mới với tin nhắn mã hoá | Tài khoản có tin mã hoá, máy mới | 1. Đăng nhập máy mới | Có bước khôi phục khoá rõ ràng; không treo ở "đang chuẩn bị mã hoá" | P1 | Mọi | Tay | |
| SEN-0202 | Khôi phục bằng mã / PIN khôi phục | Có mã khôi phục | 1. Nhập đúng 2. Nhập sai | Đúng: đọc được tin cũ; sai: báo lỗi, giới hạn số lần | P1 | Mọi | Tay | |
| SEN-0203 | Máy chủ không đọc được nội dung | Tin mã hoá | 1. Xem dữ liệu lưu phía máy chủ (DEV) | Chỉ có bản mã | P1 | Mọi | Cần chuyên gia | |
| SEN-0204 | Xác minh mã an toàn | Hai người trò chuyện mã hoá | 1. So mã an toàn 2. Một bên đổi máy | Mã khớp; đổi máy thì có thông báo khoá thay đổi | P2 | Mọi | Tay | |
| SEN-0205 | Gửi khi thiết bị người nhận chưa có khoá | Người nhận chưa thiết lập mã hoá | 1. Gửi tin | Đúng thiết kế (chờ / báo); không gửi bản rõ ngoài ý muốn | P1 | Mọi | Tay | |
