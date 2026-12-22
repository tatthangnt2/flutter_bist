# Chạy lâu (Soak)

[English](../../../../testcase/catalog/performance/soak.md) · *Tiếng Việt*

Khía cạnh: Hiệu năng (P) · Mã: PSK · Liên quan: PME-02 (rò bộ nhớ), RRP (lặp nhiều lần), RAU-0103 (phát lâu), RNW-0202 (kết nối thời gian thực)
Kiểm app và máy chủ khi chạy liên tục nhiều giờ: không chậm dần, không rò tài nguyên, kết nối vẫn sống.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | App chạy lâu |
| 02 | Máy chủ chạy lâu |

## 01. App chạy lâu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PSK-0101 | Dùng liên tục 1 giờ | Máy thật | 1. Dùng các luồng chính liên tục 1 giờ | Không chậm dần, không crash; bộ nhớ ổn định | P2 | Android, iOS | Tay-máy thật | |
| PSK-0102 | Để mở cả ngày | Máy tính bảng / web để mở (màn trưng bày, máy quầy) | 1. Để mở 8 giờ, thỉnh thoảng thao tác | Kết nối thời gian thực còn sống / tự nối lại; phiên làm mới đúng; giao diện không đơ | P2 | Mọi | Tay | |
| PSK-0103 | Phát nền nhiều giờ | Phát danh sách dài | 1. Phát 3 giờ | Không dừng bất thường, không rò bộ nhớ | P3 | Android, iOS | Tay-máy thật | |

## 02. Máy chủ chạy lâu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PSK-0201 | Tải thường kéo dài nhiều giờ | Máy chủ DEV / staging, tải mức thường | 1. Chạy 4–8 giờ | Thời gian phản hồi không tăng dần; bộ nhớ, kết nối cơ sở dữ liệu ổn định | P3 | Mọi | Cần chuyên gia | |
| PSK-0202 | Tác vụ định kỳ chạy nhiều ngày | Tác vụ theo lịch (phát tiền, nhắc việc, dọn dữ liệu) | 1. Theo dõi nhiều chu kỳ | Mỗi chu kỳ chạy đúng một lần, không bỏ, không trùng | P2 | Mọi | Cần chuyên gia | Liên quan DTZ-04 |
