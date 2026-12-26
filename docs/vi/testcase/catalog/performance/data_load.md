# Tốc độ tải dữ liệu (Data load)

[English](../../../../testcase/catalog/performance/data_load.md) · *Tiếng Việt*

Khía cạnh: Hiệu năng (P) · Mã: PLD · Liên quan: ULD (dấu hiệu tải), CNW (loại mạng), FPG (phân trang), PNW (dùng mạng)
Đo thời gian tải dữ liệu từ máy chủ: trang đầu danh sách, API chính, ảnh, tải thêm, trên mạng tốt và mạng chậm. Thời gian mở màn chi tiết ở PSC.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Tải danh sách, gọi API |
| 02 | Tải ảnh, tải thêm |

## 01. Tải danh sách, gọi API

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PLD-0101 | Trang đầu danh sách trên mạng tốt | Wi-Fi tốt | 1. Mở danh sách, đo thời gian tới khi có dữ liệu | Dưới ngưỡng dự án | P1 | Mọi | Tay-máy thật, Công cụ | |
| PLD-0102 | Trang đầu danh sách trên mạng chậm | Giới hạn mạng kiểu 3G | 1. Mở danh sách | Dưới ngưỡng mạng chậm; có dấu hiệu tải | P2 | Mọi | Công cụ | |
| PLD-0103 | Thời gian phản hồi của API chính | Công cụ đo (DEV) | 1. Đo thời gian trả về của các API của luồng chính | Dưới ngưỡng dự án (vd. p95) | P2 | Mọi | Cần chuyên gia | |
| PLD-0104 | Không gọi API thừa | Công cụ xem yêu cầu | 1. Mở một màn | Không gọi trùng một API nhiều lần, không gọi API không dùng | P2 | Mọi | Cần chuyên gia | Liên quan PNW |

## 02. Tải ảnh, tải thêm

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PLD-0201 | Ảnh dùng cỡ phù hợp | Danh sách có ảnh | 1. Xem kích thước ảnh tải về | Ảnh thu nhỏ cho danh sách, ảnh lớn chỉ khi xem chi tiết | P2 | Mọi | Cần chuyên gia | |
| PLD-0202 | Tải thêm không khựng | Danh sách nhiều trang | 1. Cuộn tới cuối liên tục | Trang sau tải trước khi người dùng chạm cuối (đúng thiết kế), không khựng cuộn | P2 | Mọi | Tay-máy thật | |
| PLD-0203 | Tải song song không chặn nhau | Màn có nhiều khối tải riêng | 1. Mở màn | Khối nào xong hiện trước, không chờ khối chậm nhất | P3 | Mọi | Tay | |

## Chạy lại trên ma trận máy

Ngưỡng ở cụm 01 đo lại trên Wi-Fi, 4G, mạng chậm kiểu 3G (xem `compatibility/network_type.md`).
