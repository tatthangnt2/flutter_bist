# Chạm hai lần (Double tap)

[English](../../../../testcase/catalog/interaction/double_tap.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: IDB · Liên quan: ITA (chạm), IRP (thao tác nhanh), IPN (chụm, phóng to), UAN (hiệu ứng)
Kiểm chạm hai lần liền: hành động riêng (thích, phóng to, tua), phân biệt với chạm một lần, chạm đôi vào phần tử không có hành động chạm đôi.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Hành động chạm hai lần |
| 02 | Phân biệt chạm một lần và hai lần |
| 03 | Chạm hai lần vào phần tử không có hành động riêng |

## 01. Hành động chạm hai lần

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IDB-0101 | Chạm hai lần chạy hành động riêng | Phần tử có hành động chạm hai lần (thích, phóng to, tua) | 1. Chạm hai lần liền | Hành động chạm hai lần chạy một lần | P1 | Mọi | Tay | |
| IDB-0102 | Hiệu ứng hiện đúng chỗ chạm | Hành động chạm hai lần có hiệu ứng (tim, lá bay) | 1. Chạm hai lần ở nhiều vị trí | Hiệu ứng hiện tại đúng chỗ chạm | P3 | Mọi | Tay | Liên quan UAN |
| IDB-0103 | Chạm hai lần liên tục nhiều lượt | Phần tử có hành động chạm hai lần | 1. Chạm hai lần, lặp lại nhiều lượt liền | Mỗi lượt đều được nhận và có hiệu ứng; trạng thái (đã thích) không bị đảo ngược ngoài thiết kế | P2 | Mọi | Tay | |
| IDB-0104 | Chạm hai lần phóng to / thu nhỏ ảnh | Ảnh, bản đồ phóng được | 1. Chạm hai lần 2. Chạm hai lần lần nữa | Phóng to quanh điểm chạm; lần sau về cỡ cũ (đúng thiết kế) | P2 | Mọi | Tay | Liên quan IPN |
| IDB-0105 | Chạm hai lần trái / phải để tua | Trình phát video có tua bằng chạm hai lần | 1. Chạm hai lần bên phải 2. Chạm hai lần bên trái | Tua tới / lùi đúng số giây thiết kế; hiển thị số giây | P2 | Mọi | Tay | |

## 02. Phân biệt chạm một lần và hai lần

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IDB-0201 | Chạm hai lần không chạy hành động chạm một lần | Phần tử có cả chạm và chạm hai lần | 1. Chạm hai lần | Chỉ hành động chạm hai lần chạy, hoặc đúng với thiết kế (vd. chạm một lần hiện điều khiển vẫn được phép); dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm" | P1 | Mọi | Tay | |
| IDB-0202 | Chạm một lần vẫn nhạy | Phần tử có cả chạm và chạm hai lần | 1. Chạm một lần | Hành động chạm một lần chạy sau độ trễ ngắn (không quá khoảng 300 ms) | P2 | Mọi | Tay | Liên quan PRS |
| IDB-0203 | Hai lần chạm cách xa thời gian | Phần tử có chạm hai lần | 1. Chạm 2. Chờ khoảng 1 giây 3. Chạm | Tính là hai lần chạm đơn | P2 | Mọi | Tay | |
| IDB-0204 | Hai lần chạm cách xa vị trí | Phần tử lớn có chạm hai lần | 1. Chạm một chỗ rồi chạm chỗ cách xa | Không tính là chạm hai lần (đúng chuẩn hệ điều hành) | P3 | Mọi | Tay | |

## 03. Chạm hai lần vào phần tử không có hành động riêng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IDB-0301 | Chạm hai lần vào nút thường | Nút chỉ có chạm một lần | 1. Chạm hai lần nhanh | Hành động không chạy hai lần (vd. không gửi hai lần, không mở hai màn) | P1 | Mọi | Tay, Widget | Liên quan IRP-0101, IRP-0102 |
| IDB-0302 | Chạm hai lần vào công tắc | Công tắc / ô đánh dấu | 1. Chạm hai lần nhanh | Trạng thái về như cũ (đổi hai lần), hiển thị và dữ liệu khớp nhau | P3 | Mọi | Tay | |
| IDB-0303 | Chạm hai lần vào chữ trong ô nhập | Ô nhập có chữ | 1. Chạm hai lần vào một từ | Chọn từ đó (chuẩn hệ điều hành) | P3 | Mọi | Tay | Liên quan ICP |
| IDB-0304 | Web: nhấp đúp không bôi đen ngoài ý muốn | Web, nút / thẻ | 1. Nhấp đúp | Không bôi đen chữ của nút / thẻ, đúng với thiết kế | P3 | Web | Tay | Liên quan IPT |
