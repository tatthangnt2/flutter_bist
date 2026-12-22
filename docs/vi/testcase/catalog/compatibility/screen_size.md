# Cỡ màn, chia màn, máy gập (Screen size)

[English](../../../../testcase/catalog/compatibility/screen_size.md) · *Tiếng Việt*

Khía cạnh: Tương thích (C) · Mã: CSZ · Liên quan: URE (bố cục theo lớp cỡ), ISC-07 (cuộn theo cỡ màn), CDV (máy), COR (xoay)
Kiểm app trên các cỡ màn thật: điện thoại nhỏ nhất, lớn nhất, máy tính bảng, chia đôi màn, máy gập. Ca bố cục chung theo lớp cỡ ở `ui/responsive.md`.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Cỡ màn điện thoại, máy tính bảng |
| 02 | Chia màn, máy gập |

## 01. Cỡ màn điện thoại, máy tính bảng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CSZ-0101 | Điện thoại nhỏ nhất hỗ trợ | iPhone SE / Android 360 dp | 1. Duyệt mọi màn chính | Không cắt nội dung, mọi nút bấm được (như URE-0102) | P1 | Android, iOS | Tay | |
| CSZ-0102 | Điện thoại lớn nhất | iPhone Pro Max / Android màn lớn | 1. Duyệt | Bố cục không thưa lạ, nút với tới được | P2 | Android, iOS | Tay | |
| CSZ-0103 | Máy tính bảng dọc, ngang | iPad mini, iPad Pro 13, máy tính bảng Android | 1. Duyệt ở dọc, ngang | Bố cục theo cỡ (như URE-0103, URE-0104), không thiếu nội dung | P1 | Android, iOS | Tay | |
| CSZ-0104 | Web giả lập cỡ máy | Trình duyệt, chế độ giả lập thiết bị | 1. Chọn từng cỡ phổ biến | Ở từng cỡ máy: không cắt nội dung, mọi nút bấm được, bố cục đúng theo cỡ | P2 | Web | Tay | |

## 02. Chia màn, máy gập

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CSZ-0201 | Chia đôi màn | iPad Split View / Android chia màn | 1. Mở app chia đôi, đổi tỉ lệ | Bố cục theo cỡ cửa sổ thật, không mất dữ liệu (như URE-0204) | P2 | Android, iOS | Tay-máy thật | |
| CSZ-0202 | Slide Over, cửa sổ nổi | iPad / Android cửa sổ nổi | 1. Mở app ở cửa sổ nhỏ | Dùng được như màn hẹp | P3 | Android, iOS | Tay-máy thật | |
| CSZ-0203 | Stage Manager, đổi cỡ tự do | iPad / Android máy tính bảng | 1. Kéo đổi cỡ cửa sổ | Bố cục đổi theo cỡ cửa sổ thật khi kéo, không vỡ ở điểm chuyển; dữ liệu đang nhập còn | P3 | Android, iOS | Tay-máy thật | |
| CSZ-0204 | Gập / mở máy gập khi đang dùng | Máy gập | 1. Đang nhập, gập / mở máy | Bố cục đổi theo màn, dữ liệu còn | P3 | Android | Tay-máy thật | Liên quan RRS-0204 |

## Chạy lại trên ma trận máy

Chạy lại trên điện thoại nhỏ nhất, lớn nhất, máy tính bảng dọc / ngang, chia đôi màn:
- URE-0101, URE-0102, URE-0103, URE-0104 (bố cục theo lớp cỡ)
- ISC-0701 (cuộn tới mọi nút trên màn nhỏ)
- UDG-0601, UDG-0602 (dialog trên màn rộng / nhỏ)
