# Dùng mạng, dữ liệu di động (Network usage)

[English](../../../../testcase/catalog/performance/network_usage.md) · *Tiếng Việt*

Khía cạnh: Hiệu năng (P) · Mã: PNW · Liên quan: PLD-0104 (không gọi API thừa), PLD-0201 (ảnh đúng cỡ), DSY-0205 (gửi lại giãn dần), RRL-0302 (tiết kiệm dữ liệu), CNW (loại mạng)
Đo lượng dữ liệu mạng app dùng: tải lại dữ liệu đã có, ảnh / video đúng cỡ, tự phát video trên mạng di động, gọi API lặp khi ở nền hoặc khi lỗi.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Lượng dữ liệu |

## 01. Lượng dữ liệu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PNW-0101 | Dữ liệu của một phiên dùng thường | Đặt lại thống kê dữ liệu của app | 1. Dùng luồng chính 15 phút 2. Xem dữ liệu đã dùng | Trong mức dự án đặt | P3 | Android, iOS | Tay-máy thật | |
| PNW-0102 | Không tải lại thứ đã có | Đã xem màn, ảnh | 1. Quay lại màn 2. Xem yêu cầu mạng | Dùng cache, không tải lại toàn bộ | P2 | Mọi | Công cụ | Liên quan DCH |
| PNW-0103 | Video không tự phát bằng mạng di động (nếu thiết kế) | Mạng di động, cài đặt tự phát | 1. Cuộn qua video | Đúng cài đặt (không tự phát / phát chất lượng thấp) | P2 | Android, iOS | Tay-máy thật | |
| PNW-0104 | Không gọi lặp ở nền | App ở nền | 1. Xem yêu cầu mạng 10 phút | Không có thăm dò liên tục ngoài thiết kế | P2 | Mọi | Công cụ | |
| PNW-0105 | Gửi lại khi lỗi giãn dần | Máy chủ lỗi kéo dài | 1. Xem nhịp gửi lại | Giãn dần, có trần; không dội máy chủ | P2 | Mọi | Công cụ | |
| PNW-0106 | Nén dữ liệu tải về, tải lên | Công cụ xem yêu cầu | 1. Xem tiêu đề nén, cỡ ảnh tải lên | Dữ liệu văn bản được nén; ảnh tải lên đã nén đúng thiết kế | P3 | Mọi | Cần chuyên gia | |
