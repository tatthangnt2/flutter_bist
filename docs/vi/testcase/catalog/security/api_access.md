# Truy cập API (API access)

[English](../../../../testcase/catalog/security/api_access.md) · *Tiếng Việt*

Khía cạnh: Bảo mật (S) · Mã: SAP · Liên quan: SAZ (phân quyền), SSS (phiên), SIV (đầu vào), UER-0302 (không lộ lỗi kỹ thuật), SAB (giới hạn tần suất)
Kiểm phía API: yêu cầu xác thực, không trả dữ liệu thừa, thông báo lỗi không lộ chi tiết nội bộ, CORS, tài liệu / công cụ gỡ lỗi không lộ ra ngoài.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Chỉ làm trên máy chủ DEV; không quét, không gửi dữ liệu thử lên Production. Riêng SAP-0302 mở vài đường dẫn đã biết trên Production, chỉ xem, không quét.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Xác thực yêu cầu |
| 02 | Dữ liệu trả về, thông báo lỗi |
| 03 | Cấu hình phía API |

## 01. Xác thực yêu cầu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SAP-0101 | Không token / token sai | API cần đăng nhập | 1. Gọi không token 2. Gọi token sai định dạng / chữ ký sai | 401, không trả dữ liệu | P0 | Mọi | Cần chuyên gia | OWASP API Security Top 10 |
| SAP-0102 | Token tự ký bằng khoá đoán được | API dùng JWT | 1. Ký token bằng khoá mặc định / khoá trong mã nguồn mở 2. Gọi API bằng token đó | Bị từ chối (khoá ký là bí mật, không nằm trong repo) | P0 | Mọi | Cần chuyên gia | |
| SAP-0103 | Token của môi trường khác | Token của DEV dùng cho máy chủ khác | 1. Gọi | Bị từ chối | P2 | Mọi | Cần chuyên gia | |

## 02. Dữ liệu trả về, thông báo lỗi

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SAP-0201 | Không trả trường thừa | API danh sách / hồ sơ người dùng | 1. Xem phản hồi | Không có mật khẩu băm, token, email / số điện thoại của người khác ngoài thiết kế | P0 | Mọi | Cần chuyên gia | OWASP API3 |
| SAP-0202 | Lỗi không lộ chi tiết nội bộ | Gây lỗi máy chủ (DEV) | 1. Xem phản hồi lỗi | Không có stack, câu lệnh SQL, đường dẫn tệp, `ex.Message` thô | P1 | Mọi | Cần chuyên gia | |
| SAP-0203 | Phân trang có giới hạn | API danh sách | 1. Gọi với cỡ trang rất lớn | Máy chủ giới hạn cỡ trang | P2 | Mọi | Cần chuyên gia | Liên quan PLT |

## 03. Cấu hình phía API

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SAP-0301 | CORS chỉ cho nguồn được phép | Web | 1. Gọi API từ trang ở nguồn lạ | Trình duyệt chặn (máy chủ không cho mọi nguồn) | P1 | Web | Cần chuyên gia | |
| SAP-0302 | Tài liệu API, trang gỡ lỗi không mở công khai | Bản Production | 1. Thử đường dẫn tài liệu API / trang quản trị kỹ thuật | Không truy cập được từ ngoài (đúng thiết kế) | P1 | Mọi | Cần chuyên gia | Liên quan SCF |
| SAP-0303 | Phương thức không dùng bị tắt | API | 1. Gửi phương thức HTTP không hỗ trợ | 405, không lỗi 500 | P3 | Mọi | Cần chuyên gia | |
