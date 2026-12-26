# Độ phân giải, mật độ điểm ảnh, phóng to (Density)

[English](../../../../testcase/catalog/compatibility/density.md) · *Tiếng Việt*

Khía cạnh: Tương thích (C) · Mã: CDP · Liên quan: UIC-0102 (ảnh nét), IPT-0102 (con lăn khi phóng to), UAC-0302 (phóng 200 % trên web)
Kiểm điều riêng của mật độ điểm ảnh và mức phóng màn: màn mật độ thấp / cao, thu phóng hiển thị của hệ điều hành, tỉ lệ phóng của Windows, phóng trình duyệt.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Mật độ điểm ảnh |
| 02 | Phóng màn của hệ điều hành, trình duyệt |

## 01. Mật độ điểm ảnh

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CDP-0101 | Màn mật độ thấp | Máy Android mật độ thấp (mdpi / hdpi), màn máy tính 1x | 1. Duyệt các màn có ảnh, biểu tượng, đường kẻ mảnh | Đường kẻ 1 px không mất / nhoè; ảnh không bị thu nhỏ quá mức | P3 | Android, Web | Tay | |
| CDP-0102 | Màn mật độ rất cao | Máy 3x / 4x | 1. Duyệt các màn | Ảnh dùng bản độ phân giải phù hợp, không mờ; ảnh không tải bản quá lớn ngoài cần thiết | P2 | Android, iOS | Tay-máy thật | Liên quan PNW |
| CDP-0103 | Màn ngoài khác mật độ | Máy tính nối hai màn khác mật độ / iPad nối màn ngoài | 1. Kéo cửa sổ web / app sang màn kia | Hiện nét, đúng cỡ trên màn mới | P3 | Web, iOS | Tay | |

## 02. Phóng màn của hệ điều hành, trình duyệt

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CDP-0201 | Windows phóng 125 %, 150 % | Máy Windows đặt tỉ lệ hiển thị 125 % / 150 % | 1. Mở web 2. Chạm / nhấp, cuộn bằng con lăn, kéo | Vị trí nhấp, vùng cuộn khớp với chỗ con trỏ; chữ, ảnh không nhoè | P1 | Web | Tay | |
| CDP-0202 | Thu phóng hiển thị của điện thoại | iOS Display Zoom / Android cỡ hiển thị lớn | 1. Đặt mức phóng lớn nhất 2. Duyệt các màn chính | Bố cục như máy màn hẹp hơn; không cắt nội dung, nút bấm được | P2 | Android, iOS | Tay | |
| CDP-0203 | Phóng trình duyệt nhiều mức | Trình duyệt phóng 50 %, 90 %, 110 %, 175 % | 1. Duyệt; nhấp, kéo thanh trượt | Bố cục, vị trí nhấp, kéo đúng ở mọi mức | P2 | Web | Tay | |
| CDP-0204 | Đổi mức phóng khi trang đang mở | Web đang mở | 1. Ctrl + / Ctrl − | Trang dàn lại ngay, không lệch vị trí nhấp | P3 | Web | Tay | |

## Chạy lại trên ma trận máy

Chạy lại các ca sau trên màn mật độ thấp, mật độ cao và máy Windows phóng 125 %:
- UIC-0102 (ảnh nét), UIC-0504 (tương phản biểu tượng)
- IPT-0101, IPT-0102, IPT-0103 (cuộn bằng con lăn, bàn di)
- UAC-0302 (phóng 200 % trên web)
