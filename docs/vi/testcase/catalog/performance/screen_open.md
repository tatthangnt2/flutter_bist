# Thời gian mở màn (Screen open)

[English](../../../../testcase/catalog/performance/screen_open.md) · *Tiếng Việt*

Khía cạnh: Hiệu năng (P) · Mã: PSC · Liên quan: ULD (dấu hiệu đang tải), PLD (tải dữ liệu), RRP-0101 (mở / đóng nhiều lần)
Đo thời gian chuyển sang một màn tới khi màn dùng được: màn thường, màn nặng, mở lại có cache, chuyển tab.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Đo trên bản phát hành / profile, máy thật tầm trung.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Mở màn |

## 01. Mở màn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PSC-0101 | Màn thường mở nhanh | Màn danh sách / chi tiết | 1. Mở, đo tới khi thấy nội dung | Dưới ngưỡng dự án (tham khảo: khung màn hiện ngay, nội dung dưới 1–2 giây trên mạng tốt) | P1 | Mọi | Tay-máy thật, Công cụ | |
| PSC-0102 | Màn nặng có dấu hiệu tải | Màn bản đồ, 3D, video, trình soạn | 1. Mở | Chuyển màn ngay, có dấu hiệu tải; dùng được dưới ngưỡng dự án | P2 | Mọi | Tay-máy thật | |
| PSC-0103 | Mở lại nhanh hơn lần đầu | Đã mở màn trước đó | 1. Mở lại | Nhanh hơn (dùng cache) | P3 | Mọi | Tay-máy thật | Liên quan DCH-0101 |
| PSC-0104 | Chuyển tab không chờ | Thanh tab | 1. Chuyển qua lại các tab | Phản hồi ngay, không khựng | P2 | Mọi | Tay-máy thật | |
| PSC-0105 | Lần đầu mở màn có hiệu ứng không giật | Lần đầu sau khi cài | 1. Mở màn có hiệu ứng | Không khựng rõ ở lần đầu (giật do biên dịch shader) | P3 | Android, iOS | Tay-máy thật | Flutter – UI performance |
| PSC-0106 | Web: mở màn nằm trong gói tải trễ | Web, màn nằm trong gói tải trễ | 1. Mở màn lần đầu | Có dấu hiệu tải; dưới ngưỡng dự án | P3 | Web | Công cụ | |
