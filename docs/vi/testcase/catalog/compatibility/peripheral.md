# Thiết bị ngoại vi (Peripheral)

[English](../../../../testcase/catalog/compatibility/peripheral.md) · *Tiếng Việt*

Khía cạnh: Tương thích (C) · Mã: CPH · Liên quan: IHW-03 (bàn phím rời), IPT (chuột, bàn di), RIR-03 (tai nghe, Bluetooth), RAU (âm thanh)
Kiểm điều riêng khi nối thiết bị ngoài: bút cảm ứng, tai nghe nhiều loại, loa ngoài, chia sẻ màn hình / AirPlay / Cast, máy in, camera ngoài.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Nhập liệu ngoài |
| 02 | Âm thanh, hình ảnh ra ngoài |

## 01. Nhập liệu ngoài

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CPH-0101 | Bút cảm ứng (Apple Pencil, S Pen) | Máy tính bảng có bút | 1. Chạm, cuộn, vẽ (nếu có) bằng bút 2. Viết tay vào ô nhập (Scribble) | Chạm, cuộn như ngón tay; viết tay vào ô chuyển thành chữ (đúng chuẩn hệ điều hành) | P3 | Android, iOS | Tay-máy thật | |
| CPH-0102 | Camera ngoài, đầu đọc mã | Nối camera USB / máy quét mã | 1. Dùng tính năng chụp / quét | Nhận thiết bị hoặc báo không hỗ trợ (đúng thiết kế); dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm" | P3 | Mọi | Tay-máy thật | |
| CPH-0103 | Rút thiết bị khi đang dùng | Đang dùng bàn phím rời / chuột / bút | 1. Rút thiết bị | Chuyển về cảm ứng, bàn phím ảo hiện lại khi chạm ô | P2 | Android, iOS | Tay-máy thật | |

## 02. Âm thanh, hình ảnh ra ngoài

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CPH-0201 | Tai nghe có micro (cuộc gọi, ghi âm) | Tai nghe có dây / Bluetooth có micro | 1. Gọi, ghi âm | Dùng micro của tai nghe; âm thanh ra tai nghe | P2 | Android, iOS | Tay-máy thật | |
| CPH-0202 | Nút điều khiển trên tai nghe | Tai nghe có nút phát / dừng | 1. Bấm nút khi đang phát | Phát / dừng / chuyển bài đúng | P3 | Android, iOS | Tay-máy thật | |
| CPH-0203 | AirPlay, Chromecast | Video / âm thanh hỗ trợ truyền | 1. Truyền tới TV / loa | Phát trên thiết bị ngoài; điều khiển được trên máy (đúng thiết kế) | P3 | Android, iOS | Tay-máy thật | |
| CPH-0204 | Chia sẻ, ghi màn hình | Đang chia sẻ màn hình qua cuộc gọi / ghi màn hình | 1. Mở màn nhạy cảm | Nội dung nhạy cảm bị che (đúng thiết kế) | P2 | Android, iOS | Tay-máy thật | Liên quan SSD |
| CPH-0205 | In (nếu có) | Tính năng in | 1. In qua AirPrint / máy in mạng | Bản in đúng nội dung, đúng khổ | P3 | Mọi | Tay-máy thật | |

## Chạy lại trên ma trận máy

Chạy lại khi nối bàn phím rời, chuột, tai nghe Bluetooth:
- IFC-0201, IHW-0302, IHW-0306, IKB-1005 (bàn phím rời)
- IPT-0306 (chuột, bàn di trên máy tính bảng)
- RIR-0302, RIR-0303, IHW-0201 (tai nghe, Bluetooth, âm lượng)
