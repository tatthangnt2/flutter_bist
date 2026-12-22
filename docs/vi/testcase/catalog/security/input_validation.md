# Kiểm đầu vào (Input validation)

[English](../../../../testcase/catalog/security/input_validation.md) · *Tiếng Việt*

Khía cạnh: Bảo mật (S) · Mã: SIV · Liên quan: DVL (hợp lệ dữ liệu), DMD-0203 (đuôi tệp sai), DUC-03 (ký tự lạ), FSE-0203 (ký tự đặc biệt khi tìm), INV-04 (deep link)
Kiểm đầu vào độc không gây hại: chuỗi script / HTML, chuỗi SQL, đường dẫn tệp, tệp giả loại, deep link có tham số lạ, nội dung trong WebView.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Chỉ thử trên máy chủ DEV. Dữ liệu thử: Big List of Naughty Strings (phần chèn mã).

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Chèn mã |
| 02 | Đường dẫn, tệp |
| 03 | Link, WebView |

## 01. Chèn mã

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SIV-0101 | Chuỗi script / HTML hiện dạng chữ | Ô nhập nội dung hiện cho người khác (tên, bài, bình luận) | 1. Nhập `<script>alert(1)</script>`, `<img src=x onerror=…>` 2. Xem trên app, web, email | Hiện nguyên dạng chữ, không chạy | P0 | Mọi | Tay | OWASP WSTG – XSS |
| SIV-0102 | Chuỗi SQL không làm lỗi máy chủ | Ô tìm, ô nhập | 1. Nhập `' OR 1=1 --`, `"; DROP …` | Tìm / lưu như chữ thường; không lỗi 500, không lộ dữ liệu | P0 | Mọi | Tay | OWASP WSTG – SQL injection |
| SIV-0103 | Định dạng / Markdown không chèn được link độc | Trình soạn hỗ trợ link, Markdown | 1. Chèn link `javascript:` | Link bị loại / không chạy | P1 | Mọi | Tay | |
| SIV-0104 | Chuỗi chèn vào tệp xuất | Dữ liệu bắt đầu bằng `=`, `+`, `-`, `@` | 1. Xuất Excel / CSV 2. Mở | Ô hiện chữ, không chạy công thức | P2 | Mọi | Tay | OWASP – CSV injection; liên quan DIE |

## 02. Đường dẫn, tệp

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SIV-0201 | Đường dẫn tệp có `../` bị từ chối | API tải / đọc tệp nhận đường dẫn | 1. Gửi đường dẫn `../` (DEV) | Bị từ chối, không đọc được tệp ngoài thư mục cho phép | P0 | Mọi | Cần chuyên gia | |
| SIV-0202 | Tệp tải lên kiểm nội dung thật | Tệp đã đổi đuôi (script thành .jpg) | 1. Tải lên 2. Mở link tệp | Bị từ chối; hoặc trả về với kiểu nội dung an toàn, không chạy | P1 | Mọi | Cần chuyên gia | Liên quan DMD-0203 |
| SIV-0203 | Tên tệp có ký tự đặc biệt | Tên tệp chứa `../`, ký tự điều khiển | 1. Tải lên | Tên được làm sạch, không ghi ra ngoài thư mục | P1 | Mọi | Cần chuyên gia | |
| SIV-0204 | Ảnh chứa siêu dữ liệu vị trí | Ảnh có GPS | 1. Tải lên ảnh công khai 2. Tải về | Siêu dữ liệu vị trí bị xoá (đúng thiết kế) | P2 | Mọi | Tay | Liên quan SPV |

## 03. Link, WebView

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SIV-0301 | Deep link tham số lạ | App nhận deep link | 1. Mở deep link có tham số sai, quá dài, có script | Không crash, không mở màn không được phép | P1 | Android, iOS | Tay-máy thật | |
| SIV-0302 | WebView chỉ mở nguồn tin cậy | Màn WebView | 1. Bấm link trỏ ra trang lạ trong WebView | Mở trình duyệt ngoài / chặn (đúng thiết kế); không cho trang lạ gọi cầu nối của app | P1 | Android, iOS | Cần chuyên gia | OWASP MASVS PLATFORM |
| SIV-0303 | Mã QR độc | Tính năng quét QR | 1. Quét QR chứa link lạ / script | Hiện nội dung, hỏi trước khi mở; không tự chạy | P2 | Android, iOS | Tay-máy thật | |
