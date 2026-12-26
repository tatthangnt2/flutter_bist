# Chạm (Tap)

[English](../../../../testcase/catalog/interaction/tap.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: ITA · Liên quan: IDB (chạm hai lần), IRP (thao tác nhanh), UST (trạng thái), UAC (khả năng tiếp cận), USZ (kích thước)
Kiểm chạm một lần vào phần tử bấm được: kích hoạt đúng, phản hồi, vùng chạm, huỷ chạm, chạm trúng lớp nào.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Kích hoạt và phản hồi |
| 02 | Vùng chạm |
| 03 | Huỷ chạm |
| 04 | Chồng lớp, chạm trúng đúng phần tử |
| 05 | Chạm khi phần tử không sẵn sàng |
| 06 | Chạm vùng trống, nền |

## 01. Kích hoạt và phản hồi

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ITA-0101 | Chạm một lần kích hoạt đúng hành động | Phần tử bấm được ở trạng thái thường | 1. Chạm một lần | Hành động đúng với thiết kế chạy một lần | P0 | Mọi | Tay, Widget, BIST | |
| ITA-0102 | Có phản hồi thị giác khi nhấn | Phần tử bấm được | 1. Nhấn và giữ ngón tay trên phần tử một chút 2. Nhả | Khi nhấn có hiệu ứng (gợn sóng, đổi nền, mờ) đúng với thiết kế; nhả thì trở lại | P2 | Mọi | Tay | Material States; liên quan UST |
| ITA-0103 | Phản hồi chạm nhanh | Phần tử bấm được | 1. Chạm 2. Quan sát thời gian tới khi có phản hồi | Có phản hồi (thị giác hoặc hành động) trong khoảng 100 ms; việc lâu thì có dấu hiệu đang xử lý | P1 | Mọi | Tay | Liên quan PRS, ULD |
| ITA-0104 | Phản hồi rung khi chạm (nếu thiết kế có) | Phần tử có phản hồi rung | 1. Chạm | Máy rung nhẹ đúng thiết kế; tắt rung trong cài đặt hệ thống thì không rung | P3 | Android, iOS | Tay-máy thật | |
| ITA-0105 | Chạm bằng con trỏ chuột / bàn di | Web, máy tính, iPad có chuột | 1. Nhấp chuột vào phần tử | Hành động như chạm; con trỏ đổi hình bàn tay khi đè lên | P2 | Web, iOS | Tay | Liên quan IPT |

## 02. Vùng chạm

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ITA-0201 | Vùng chạm đủ lớn | Phần tử bấm được có hình nhỏ (biểu tượng) | 1. Đo / ước vùng chạm 2. Chạm ở rìa vùng đó | Vùng chạm tối thiểu 44 × 44 pt (iOS), 48 × 48 dp (Android), 24 × 24 px (web); chạm ở rìa vẫn nhận | P1 | Mọi | Tay, Widget | WCAG 2.5.8; HIG; Material; liên quan USZ |
| ITA-0202 | Hai phần tử gần nhau không chạm nhầm | Hai nút đặt sát nhau | 1. Chạm vào giữa từng nút nhiều lần | Luôn kích hoạt đúng nút được chạm | P1 | Mọi | Tay | |
| ITA-0203 | Chạm sát mép màn | Phần tử nằm sát mép màn / gần thanh hệ thống | 1. Chạm phần tử | Phần tử nhận chạm, không kích hoạt cử chỉ hệ thống | P2 | Android, iOS | Tay-máy thật | Liên quan ISG |
| ITA-0204 | Toàn bộ vùng thấy được đều bấm được | Thẻ, dòng danh sách bấm được | 1. Chạm ở nhiều điểm trên thẻ (chữ, ảnh, khoảng trống trong thẻ) | Đúng với thiết kế: cả thẻ bấm được, không có điểm chết | P2 | Mọi | Tay | |

## 03. Huỷ chạm

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ITA-0301 | Kéo ra ngoài trước khi nhấc tay thì không kích hoạt | Phần tử bấm được | 1. Đặt ngón tay lên phần tử 2. Kéo ra ngoài 3. Nhấc tay | Hành động không chạy; phản hồi nhấn tắt | P1 | Mọi | Tay | WCAG 2.5.2 |
| ITA-0302 | Hành động chạy khi nhấc tay, không khi chạm xuống | Phần tử bấm được | 1. Chạm xuống và giữ | Hành động chưa chạy cho tới khi nhấc tay (trừ phần tử thiết kế chạy khi chạm xuống) | P2 | Mọi | Tay | WCAG 2.5.2 |
| ITA-0303 | Chạm rồi cuộn thì không kích hoạt | Phần tử nằm trong danh sách cuộn | 1. Đặt ngón tay lên phần tử 2. Kéo để cuộn | Danh sách cuộn; phần tử không kích hoạt | P1 | Mọi | Tay | Liên quan ISC |

## 04. Chồng lớp, chạm trúng đúng phần tử

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ITA-0401 | Nút nằm trên lớp có cử chỉ thì chỉ nút nhận | Nút đặt trên vùng có cử chỉ (video, bản đồ, ảnh phóng được) | 1. Chạm nút | Chỉ hành động của nút chạy; lớp dưới không nhận (không tua, không phóng) | P1 | Mọi | Tay | |
| ITA-0402 | Phần tử bị che không nhận chạm | Phần tử bị lớp khác che (dialog, lớp phủ, thông báo) | 1. Chạm vào chỗ phần tử bị che | Phần tử bị che không kích hoạt | P1 | Mọi | Tay | |
| ITA-0403 | Phần tử con trong phần tử bấm được | Thẻ bấm được có nút con (thích, ⋯) | 1. Chạm nút con 2. Chạm phần còn lại của thẻ | Chạm nút con chỉ chạy hành động của nút con; chạm thẻ chạy hành động của thẻ | P1 | Mọi | Tay | |
| ITA-0404 | Chạm hai ngón vào hai nút cùng lúc | Hai nút cùng hiện | 1. Chạm đồng thời hai nút bằng hai ngón | Chỉ một hành động chạy; không lỗi, không mở hai màn | P3 | Android, iOS | Tay-máy thật | Liên quan IRP |

## 05. Chạm khi phần tử không sẵn sàng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ITA-0501 | Chạm phần tử vô hiệu | Phần tử ở trạng thái vô hiệu | 1. Chạm | Không có hành động, không có phản hồi nhấn; có thể có gợi ý vì sao vô hiệu (đúng với thiết kế) | P1 | Mọi | Tay, Widget | Liên quan UST |
| ITA-0502 | Chạm khi đang tải | Màn / nút đang tải | 1. Chạm nút trong lúc đang tải | Lần chạm trong lúc tải không chạy thêm lần nào; tải xong thì nút dùng lại được | P1 | Mọi | Tay | Liên quan ULD, IRP |
| ITA-0503 | Chạm khi danh sách đang cuộn quán tính | Danh sách đang trôi sau khi vuốt | 1. Chạm vào một mục khi danh sách đang trôi | Danh sách dừng; mục không được mở (đúng chuẩn hệ điều hành) | P2 | Android, iOS | Tay | |
| ITA-0504 | Chạm khi phần tử đang chạy hiệu ứng xuất hiện | Màn vừa mở, phần tử đang trượt / mờ dần vào | 1. Chạm phần tử ngay khi thấy | Hành động chạy đúng, hoặc chưa nhận cho tới khi hiệu ứng xong; không chạm nhầm phần tử khác | P3 | Mọi | Tay | Liên quan UAN |

## 06. Chạm vùng trống, nền

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ITA-0601 | Chạm vùng trống không làm gì bất ngờ | Màn có khoảng trống | 1. Chạm khoảng trống | Không có hành động ngoài ý muốn (trừ hạ bàn phím, đóng menu theo thiết kế) | P2 | Mọi | Tay | Liên quan IKB-0203 |
| ITA-0602 | Chạm nền phía sau dialog, bottom sheet | Dialog / sheet đang mở | 1. Chạm vùng tối phía sau | Lớp trên đóng, màn dưới không nhận lần chạm đó; các trường hợp không đóng theo cụm UDG-07 | P1 | Mọi | Tay | Liên quan UDG |
| ITA-0603 | Chạm ngoài menu, tooltip | Menu / tooltip đang mở | 1. Chạm ra ngoài | Menu / tooltip đóng; phần tử dưới chỗ chạm không bị kích hoạt (đúng với thiết kế) | P2 | Mọi | Tay | Liên quan UMN |
