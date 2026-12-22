# Nền tảng (Platform)

[English](../../../../testcase/catalog/compatibility/platform.md) · *Tiếng Việt*

Khía cạnh: Tương thích (C) · Mã: CPL · Liên quan: COV (phiên bản hệ điều hành), CBR (trình duyệt), mọi nhóm có cột Nền tảng
Kiểm cùng tính năng chạy đúng trên Android, iOS, web (và app máy tính nếu có); khác biệt có chủ ý; tính năng riêng nền tảng.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Ma trận nền tảng cần chạy ghi ở bộ kiểm thử; kho không nhân bản ca theo nền tảng.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Cùng tính năng trên mọi nền tảng |
| 02 | Tính năng riêng nền tảng |

## 01. Cùng tính năng trên mọi nền tảng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CPL-0101 | Luồng chính chạy trên mọi nền tảng | Bản Android, iOS, web | 1. Chạy ca P0 của luồng chính trên từng nền tảng | Đạt trên mọi nền tảng | P0 | Mọi | Tay | |
| CPL-0102 | Dữ liệu tạo trên nền tảng này xem đúng trên nền tảng kia | Tạo bài, tin, tệp trên iOS | 1. Xem trên Android, web | Hiện đủ, đúng (chữ, ảnh, tệp, âm thanh) | P1 | Mọi | Tay | Liên quan DMD-0302 |
| CPL-0103 | Khác biệt có chủ ý ghi trong thiết kế | Tính năng khác nhau giữa nền tảng | 1. So với tài liệu | Mọi khác biệt có trong tài liệu, không khác biệt ngoài ý muốn | P2 | Mọi | Tay | |
| CPL-0104 | Giao diện theo chuẩn nền tảng (nếu thiết kế) | Thành phần có kiểu theo nền tảng (công tắc, bộ chọn ngày, dialog) | 1. So trên Android, iOS | Đúng thiết kế (theo nền tảng hoặc thống nhất); dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm" | P3 | Android, iOS | Tay | |

## 02. Tính năng riêng nền tảng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CPL-0201 | Tính năng không có trên một nền tảng | Tính năng chỉ có trên app (gọi điện, cảm biến) | 1. Mở trên web | Ẩn / báo rõ, không có nút bấm không làm gì | P1 | Web | Tay | |
| CPL-0203 | Chặn / phát hiện chụp màn hình | Màn nhạy cảm | 1. Chụp màn hình trên Android, iOS | Android chặn; iOS phát hiện / che (đúng thiết kế) | P2 | Android, iOS | Tay-máy thật | Liên quan SSD |
| CPL-0204 | App trên máy tính (nếu có) | Bản macOS / Windows | 1. Chạy luồng chính 2. Đổi cỡ cửa sổ, chuột, bàn phím | Chạy đúng như web / app | P2 | Mọi | Tay | Liên quan IPT, IHW |
| CPL-0205 | Web chạy như app cài (PWA, nếu có) | Thêm vào màn chính | 1. Mở từ biểu tượng | Mở đúng, không lộ thanh địa chỉ (đúng thiết kế) | P3 | Web | Tay | |

## Chạy lại trên ma trận máy

Chạy lại các ca P0 của luồng chính trên Android, iOS, web; thêm các ca có hành vi riêng theo nền tảng:
- IIP-0703 (tự điền OTP)
- SSD-0202 (chặn / phát hiện chụp màn hình)
- INV-0501, INV-0502 (điều hướng trên web)
