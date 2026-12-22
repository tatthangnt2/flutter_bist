# Cử chỉ hệ thống (System gesture)

[English](../../../../testcase/catalog/interaction/system_gesture.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: ISG · Liên quan: INV (Back), ISW-0303 (vuốt cạnh), RLC (xuống nền), ITA-0203 (chạm sát mép)
Kiểm cử chỉ của hệ điều hành không bị app chặn hay kích hoạt nhầm: vuốt cạnh quay lại, vuốt từ đáy về màn chính / chuyển app, kéo trung tâm thông báo / điều khiển.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Vuốt cạnh quay lại |
| 02 | Vuốt từ đáy, chuyển app |
| 03 | Trung tâm thông báo, điều khiển |

## 01. Vuốt cạnh quay lại

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISG-0101 | Vuốt cạnh trái quay lại (iOS) | Màn con trên iOS | 1. Vuốt từ cạnh trái | Về màn trước theo tay; huỷ giữa chừng thì ở lại | P1 | iOS | Tay-máy thật | Apple HIG |
| ISG-0103 | Màn chủ ý chặn vuốt quay lại | Màn thiết kế không cho vuốt (đang ghi âm, vẽ) | 1. Vuốt cạnh | Không quay lại; vẫn có cách thoát rõ (nút) | P2 | Android, iOS | Tay-máy thật | |
| ISG-0104 | Vùng vuốt của app sát cạnh không giành cử chỉ | Màn có dải vuốt ngang / bản đồ sát cạnh | 1. Vuốt từ cạnh | Cử chỉ hệ thống thắng, trừ màn chủ ý chặn | P1 | Android, iOS | Tay-máy thật | Liên quan ISW-0303 |

## 02. Vuốt từ đáy, chuyển app

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISG-0201 | Vuốt từ đáy về màn chính | App đang mở | 1. Vuốt lên từ đáy | Về màn chính của máy; nút / thanh dưới của app không bị kích hoạt | P1 | Android, iOS | Tay-máy thật | Liên quan RLC |
| ISG-0202 | Vuốt ngang ở đáy chuyển app | App đang mở | 1. Vuốt ngang ở thanh đáy | Chuyển sang app trước; quay lại app đúng trạng thái | P2 | Android, iOS | Tay-máy thật | Liên quan IKB-0704 |
| ISG-0203 | Thanh dưới của app không chồng home bar | Máy có home bar | 1. Chạm nút sát đáy | Nút nằm trong vùng an toàn; chạm không kích hoạt cử chỉ hệ thống | P1 | iOS | Tay-máy thật | Liên quan ULY |

## 03. Trung tâm thông báo, điều khiển

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ISG-0301 | Kéo trung tâm thông báo xuống rồi đóng | App đang mở | 1. Kéo từ đỉnh xuống 2. Đóng | App không đổi trạng thái lạ; đang phát vẫn phát | P2 | Android, iOS | Tay-máy thật | Liên quan RIR |
| ISG-0302 | Kéo từ đỉnh không kích hoạt nút đầu trang | Nút sát đỉnh màn | 1. Kéo từ đỉnh | Chỉ mở trung tâm thông báo, không bấm nút | P3 | Android, iOS | Tay-máy thật | |
| ISG-0303 | Toàn màn (video, ảnh) cử chỉ hệ thống cần vuốt hai lần | Chế độ toàn màn ẩn thanh hệ thống | 1. Vuốt từ đáy / đỉnh | Đúng thiết kế: hiện thanh trước, vuốt lần nữa mới thực hiện | P3 | Android, iOS | Tay-máy thật | |
