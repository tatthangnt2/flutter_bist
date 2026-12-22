# Bố cục, căn chỉnh, vùng an toàn (Layout)

[English](../../../../testcase/catalog/ui/layout.md) · *Tiếng Việt*

Khía cạnh: Giao diện (U) · Mã: ULY · Liên quan: USZ (kích thước), URE (cỡ màn), UTX (chữ dài), CSZ (cỡ màn), COR (xoay)
Kiểm vị trí và thứ tự thành phần: đúng thiết kế, thẳng hàng, không chồng, không bị vùng hệ thống che, không tràn khung.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Đúng thiết kế, thẳng hàng |
| 02 | Vùng an toàn, thanh hệ thống |
| 03 | Chồng lấp, che khuất, tràn |

## 01. Đúng thiết kế, thẳng hàng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ULY-0101 | Bố cục đúng bản thiết kế | Có bản thiết kế | 1. So vị trí, thứ tự, căn lề các thành phần | Đúng với thiết kế | P1 | Mọi | Tay | |
| ULY-0102 | Thành phần cùng hàng thẳng hàng | Hàng có nhiều thành phần (biểu tượng, chữ, nút) | 1. Quan sát căn dọc, căn ngang | Thẳng hàng theo thiết kế (căn giữa / căn đường chữ) | P2 | Mọi | Tay | |
| ULY-0103 | Bố cục nhất quán giữa các màn cùng loại | Nhiều màn danh sách / chi tiết | 1. So | Tiêu đề, nút chính cùng vị trí; lề bằng nhau | P2 | Mọi | Tay | |
| ULY-0104 | Bố cục không nhảy khi tải xong | Màn tải dữ liệu / ảnh / phông | 1. Mở màn khi mạng chậm | Thành phần không dịch chỗ đột ngột | P2 | Mọi | Tay | Liên quan ULD-0201 |

## 02. Vùng an toàn, thanh hệ thống

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ULY-0201 | Không bị tai thỏ, Dynamic Island, camera đục lỗ che | Máy có tai thỏ / Dynamic Island / đục lỗ | 1. Xem đầu màn ở dọc và ngang | Nội dung, nút nằm trong vùng an toàn | P1 | Android, iOS | Tay-máy thật | Apple HIG – Layout; liên quan CDV |
| ULY-0202 | Không bị home bar, thanh điều hướng che | Máy có home bar / thanh điều hướng | 1. Xem đáy màn, cuộn tới cuối | Nút cuối, thanh dưới không bị che | P1 | Android, iOS | Tay-máy thật | Liên quan ISG-0203 |
| ULY-0203 | Tràn viền đúng (Android 15+) | Android 15+ | 1. Xem các màn | Nền kéo tràn viền; nội dung không nằm dưới thanh trạng thái / điều hướng | P1 | Android 15+ | Tay-máy thật | Android Core app quality |
| ULY-0204 | Màu thanh trạng thái hợp nền | Màn nền sáng / tối / ảnh | 1. Xem biểu tượng thanh trạng thái | Biểu tượng đọc được (sáng trên nền tối, tối trên nền sáng) | P2 | Android, iOS | Tay | Liên quan UCO |

## 03. Chồng lấp, che khuất, tràn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ULY-0301 | Thành phần không chồng nhau | Dữ liệu dài, chữ phóng to | 1. Dùng dữ liệu dài nhất 2. Xem các màn | Không chồng | P1 | Mọi | Tay | |
| ULY-0302 | Nút nổi không che thông tin | Màn có nút nổi / lớp nổi (Back, ⋯, nút tạo) | 1. Cuộn, xem thông tin dưới nút | Nút không che thông tin quan trọng | P1 | Mọi | Tay | |
| ULY-0303 | Nội dung không tràn khung | Khối có viền / bo góc | 1. Dùng nội dung lớn (ảnh, chữ dài) | Nội dung bị cắt trong khung, không vẽ đè ra ngoài | P2 | Mọi | Tay | |
| ULY-0304 | Không có cảnh báo tràn bố cục | Bản debug / widget test | 1. Mở các màn ở cỡ nhỏ | Không có dải sọc vàng đen tràn bố cục | P1 | Mọi | Widget | |
| ULY-0305 | Thông báo, nhãn hiện đúng vị trí | Màn có thông báo ngắn, nhãn trạng thái | 1. Gây thông báo | Hiện đúng vị trí thiết kế, không lệch | P2 | Mọi | Tay | Liên quan UFB |
