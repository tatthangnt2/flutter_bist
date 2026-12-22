# Bộ nhớ (Memory)

[English](../../../../testcase/catalog/performance/memory.md) · *Tiếng Việt*

Khía cạnh: Hiệu năng (P) · Mã: PME · Liên quan: RRP-0101 (mở / đóng nhiều lần), RRL-02 (bộ nhớ thấp), UIC-0301 (ảnh rất lớn), DLG (dữ liệu lớn)
Đo bộ nhớ app dùng: mức nền, đỉnh khi xem ảnh / video, rò bộ nhớ khi lặp thao tác, giải phóng khi rời màn.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Đo bằng Flutter DevTools (Memory), Android Studio Profiler, Xcode Instruments, công cụ trình duyệt.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Mức dùng, đỉnh |
| 02 | Rò bộ nhớ |

## 01. Mức dùng, đỉnh

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PME-0101 | Mức nền sau khi khởi động | App vừa mở, ở màn chính | 1. Đo bộ nhớ | Dưới ngưỡng dự án | P2 | Android, iOS | Công cụ | |
| PME-0102 | Đỉnh khi xem nhiều ảnh lớn | Thư viện / dải ảnh độ phân giải cao | 1. Lướt 50 ảnh, đo | Không vượt ngưỡng; ảnh được giải mã theo cỡ hiển thị | P1 | Mọi | Công cụ | |
| PME-0103 | Đỉnh khi phát video, gọi video | Màn video / gọi | 1. Phát video 5 phút, đo 2. Gọi video 5 phút, đo | Ổn định, không tăng dần | P2 | Android, iOS | Công cụ | |
| PME-0104 | Giải phóng khi rời màn nặng | Đã mở màn nặng | 1. Rời màn 2. Đo lại | Bộ nhớ giảm về gần mức trước | P2 | Mọi | Công cụ | |

## 02. Rò bộ nhớ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PME-0201 | Mở / đóng màn 20 lần không tăng mãi | Màn bất kỳ | 1. Đo trước 2. Mở / đóng 20 lần 3. Đo sau (sau khi dọn rác) | Không tăng tích luỹ đáng kể | P1 | Mọi | Công cụ | Liên quan RRP-0101 |
| PME-0202 | Hiệu ứng, đồng hồ, kết nối dừng khi rời | Màn có hiệu ứng lặp, bộ đếm giờ, kết nối thời gian thực | 1. Rời màn 2. Xem còn chạy không | Đã dừng, không giữ đối tượng | P2 | Mọi | Công cụ | Liên quan UAN-0202 |
| PME-0203 | Web: tab mở lâu | Web mở 1 giờ, thao tác thường | 1. Đo bộ nhớ tab | Không tăng mãi | P3 | Web | Công cụ | |
