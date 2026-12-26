# Xoay màn (Orientation)

[English](../../../../testcase/catalog/compatibility/orientation.md) · *Tiếng Việt*

Khía cạnh: Tương thích (C) · Mã: COR · Liên quan: ISC-0702 (cuộn khi xoay ngang), RRS-0201 (giữ dữ liệu khi xoay), IKB-0705 (bàn phím khi xoay), UDG-0603 (dialog khi xoay), URE (bố cục theo cỡ)
Kiểm điều riêng của hướng màn: bố cục ngang, khoá hướng, xoay khi đang làm, video toàn màn, máy để ngang khi mở app.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Bố cục ngang, khoá hướng |
| 02 | Xoay khi đang dùng |

## 01. Bố cục ngang, khoá hướng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| COR-0101 | Bố cục ngang trên điện thoại | Điện thoại xoay ngang | 1. Duyệt các màn chính | Không chồng lấp; tai thỏ bên cạnh không che nội dung; mọi nút bấm được | P1 | Android, iOS | Tay | |
| COR-0102 | Màn khoá hướng giữ hướng | Màn thiết kế chỉ dọc / chỉ ngang | 1. Xoay máy | Màn không xoay; vào màn khác không khoá thì xoay bình thường | P2 | Android, iOS | Tay | |
| COR-0103 | Không khoá hướng ngoài thiết kế | Máy tính bảng | 1. Xoay ở mọi màn | Mọi màn xoay được (trừ màn có lý do), bố cục đúng | P2 | Android, iOS | Tay | WCAG 1.3.4 |
| COR-0104 | Mở app khi máy đang ngang | Máy để ngang, khoá xoay tắt | 1. Mở app | Màn khởi động và màn đầu hiện đúng hướng, không méo | P3 | Android, iOS | Tay | |
| COR-0105 | Khoá xoay của hệ thống được tôn trọng | Bật khoá xoay ở trung tâm điều khiển | 1. Xoay máy | App giữ hướng dọc (trừ video toàn màn theo thiết kế) | P3 | Android, iOS | Tay | |

## 02. Xoay khi đang dùng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| COR-0201 | Video toàn màn theo hướng | Đang xem video | 1. Bấm toàn màn 2. Xoay ngang / dọc | Xoay ngang: video toàn màn ngang; xoay dọc: trở về dọc, đúng tỉ lệ; ở cả hai hướng điều khiển nằm đúng chỗ, không ở giữa màn | P2 | Android, iOS | Tay | |
| COR-0202 | Xoay liên tục nhanh | Màn có dữ liệu | 1. Xoay qua lại nhanh 5 lần | Không giật, không crash, bố cục cuối đúng | P3 | Android, iOS | Tay | |
| COR-0203 | Xoay khi đang chạy hiệu ứng / tải | Đang chuyển màn / đang tải | 1. Xoay giữa chừng | Không lỗi, kết thúc đúng | P3 | Android, iOS | Tay | |
| COR-0204 | Cảnh 3D, bản đồ, camera khi xoay | Màn có cảnh 3D, bản đồ hoặc camera | 1. Xoay | Khung hình đúng tỉ lệ; nút điều khiển xoay theo hướng màn | P2 | Android, iOS | Tay-máy thật | |
| COR-0205 | Thoát toàn màn thì trả lại hướng cũ | Máy cầm dọc, đang xem video toàn màn ngang | 1. Thoát toàn màn | Về hướng dọc; thanh hệ thống hiện lại, bố cục đúng | P1 | Android, iOS | Tay | Ngoại lệ; liên quan COR-0201 |

## Chạy lại trên ma trận máy

Chạy lại các ca sau ở hướng ngang (điện thoại và máy tính bảng):
- ISC-0702 (cuộn tới mọi nút khi ngang)
- RRS-0201 (giữ dữ liệu, dialog khi xoay)
- IKB-0705 (bàn phím khi xoay)
- UDG-0603 (dialog khi xoay)
- ULY-0201 (vùng an toàn, tai thỏ khi ngang)
