# Chụm, nhiều ngón (Pinch)

[English](../../../../testcase/catalog/interaction/pinch.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: IPN · Liên quan: IDB-0104 (chạm hai lần phóng to), ISC-0304 (cử chỉ trong trang cuộn), ISW (vuốt), UAC (khả năng tiếp cận)
Kiểm cử chỉ nhiều ngón: mở hai ngón để phóng to, chụm lại để thu nhỏ; xoay hai ngón; kéo khi đang phóng to; giới hạn mức phóng; cách thay thế.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Phóng to, thu nhỏ |
| 02 | Kéo, xoay khi đang phóng |
| 03 | Xung đột cử chỉ, cách thay thế |

## 01. Phóng to, thu nhỏ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IPN-0101 | Mở hai ngón để phóng to | Ảnh / bản đồ / tài liệu phóng được | 1. Đặt hai ngón, mở ra | Phóng to quanh điểm giữa hai ngón, mượt | P1 | Android, iOS | Tay-máy thật | |
| IPN-0102 | Chụm để thu nhỏ | Đang phóng to | 1. Chụm hai ngón | Thu nhỏ; không nhỏ hơn mức tối thiểu (thường là vừa khung) | P1 | Android, iOS | Tay-máy thật | |
| IPN-0103 | Giới hạn mức phóng | Ảnh phóng được | 1. Phóng to hết cỡ | Dừng ở mức tối đa thiết kế, nảy nhẹ khi vượt; ảnh vẫn nét đủ | P2 | Android, iOS | Tay-máy thật | |
| IPN-0104 | Thả tay giữ mức phóng | Đang phóng | 1. Nhấc hai ngón | Giữ mức phóng hiện tại | P2 | Android, iOS | Tay | |
| IPN-0105 | Đặt lại mức phóng khi rời | Đã phóng to | 1. Chuyển ảnh khác / đóng rồi mở lại | Đúng thiết kế (thường đặt lại vừa khung) | P3 | Mọi | Tay | |

## 02. Kéo, xoay khi đang phóng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IPN-0201 | Kéo một ngón khi đang phóng | Ảnh đang phóng to | 1. Kéo | Di chuyển vùng xem; không ra ngoài mép ảnh | P1 | Mọi | Tay | |
| IPN-0202 | Kéo hai ngón trên bản đồ / cảnh 3D | Bản đồ / cảnh 3D | 1. Kéo hai ngón các hướng | Di chuyển / nghiêng đúng hướng thiết kế, không ngược | P2 | Android, iOS | Tay-máy thật | |
| IPN-0203 | Xoay hai ngón (nếu hỗ trợ) | Bản đồ / ảnh xoay được | 1. Xoay hai ngón | Xoay theo tay; có cách về hướng mặc định | P3 | Android, iOS | Tay-máy thật | |

## 03. Xung đột cử chỉ, cách thay thế

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IPN-0301 | Đang phóng thì vuốt không chuyển ảnh | Dải ảnh vuốt được, ảnh đang phóng to | 1. Vuốt ngang trong ảnh | Di chuyển trong ảnh; chỉ chuyển ảnh khi đã tới mép (đúng thiết kế) | P2 | Mọi | Tay | Liên quan ISW-0201 |
| IPN-0302 | Phóng trong trang cuộn | Ảnh phóng được nằm trong trang cuộn | 1. Chụm trên ảnh 2. Cuộn trang ngoài ảnh | Chụm điều khiển ảnh; trang vẫn cuộn được | P2 | Mọi | Tay | Liên quan ISC-0304 |
| IPN-0303 | Có nút phóng to, thu nhỏ thay thế | Thành phần phóng được | 1. Tìm nút + / − hoặc chạm hai lần | Có cách phóng không cần hai ngón | P2 | Mọi | Tay | WCAG 2.5.1; liên quan IDB-0104 |
| IPN-0304 | Web: phóng bằng Ctrl + con lăn / chụm bàn di | Web, thành phần phóng được | 1. Ctrl + con lăn 2. Chụm trên bàn di | Phóng thành phần (nếu thiết kế), không phóng cả trang ngoài ý muốn | P3 | Web | Tay | Liên quan IPT |
