# Dialog, popup, bottom sheet

Khía cạnh: Giao diện (U) · Mã: UDG · Liên quan: IKB (bàn phím), IFC (focus), INV (Back), ITA-0602 (chạm nền), IRP (mở lặp), URE (cỡ màn)
Kiểm lớp hiện đè lên màn: hộp thoại, hộp xác nhận, popup, bottom sheet, màn toàn màn hình dạng modal. Mở, đóng, nội dung, nút hành động, bàn phím, cỡ màn.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Mở |
| 02 | Đóng |
| 03 | Nội dung, nút hành động |
| 04 | Bottom sheet |
| 05 | Có ô nhập, bàn phím |
| 06 | Cỡ màn, xoay, vòng đời |

## 01. Mở

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UDG-0101 | Mở đúng lớp, đúng nội dung | Nút / thao tác mở dialog | 1. Kích hoạt | Lớp hiện đúng nội dung, có nền mờ phía sau (đúng thiết kế), hiệu ứng mở mượt | P1 | Mọi | Tay, Widget | Liên quan UAN |
| UDG-0102 | Không mở chồng hai lớp giống nhau | Nút mở dialog | 1. Bấm hai lần nhanh | Chỉ một lớp | P1 | Mọi | Tay | Liên quan IRP-0103 |
| UDG-0103 | Dialog tự mở đúng lúc | Dialog tự hiện (thông báo, đánh giá, cập nhật) | 1. Làm đúng điều kiện hiện | Hiện đúng lúc, không chồng với dialog khác, không hiện lặp lại sau khi đã đóng / chọn "không hỏi lại" | P2 | Mọi | Tay | |
| UDG-0104 | Phần phía sau không bấm được khi lớp đang mở | Dialog modal đang mở | 1. Chạm vào phần tử phía sau | Không kích hoạt phần tử phía sau | P1 | Mọi | Tay | Liên quan ITA-0402 |

## 02. Đóng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UDG-0201 | Đóng bằng nút đóng / huỷ | Dialog đang mở | 1. Bấm ✕ / Huỷ | Lớp đóng, không thay đổi dữ liệu | P1 | Mọi | Tay, Widget | |
| UDG-0202 | Đóng bằng chạm nền | Dialog đang mở | 1. Chạm nền mờ | Đúng với thiết kế: đóng, hoặc giữ (dialog bắt buộc chọn) | P1 | Mọi | Tay | Liên quan ITA-0602 |
| UDG-0203 | Back đóng lớp trên cùng | Dialog / sheet đang mở | 1. Nhấn Back / Esc | Chỉ lớp trên cùng đóng, màn phía sau giữ nguyên; dialog bắt buộc thì đúng thiết kế | P1 | Android, Web | Tay | Liên quan INV, IHW |
| UDG-0204 | Đóng sau khi chọn hành động | Dialog xác nhận | 1. Chọn hành động | Hành động chạy một lần, lớp đóng, có kết quả (liên quan FNT) | P1 | Mọi | Tay | |
| UDG-0205 | Không còn lớp phủ sau khi đóng | Đã đóng dialog | 1. Quan sát màn | Không còn nền mờ, không chặn chạm | P1 | Mọi | Tay | Liên quan IRP-0403 |

## 03. Nội dung, nút hành động

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UDG-0301 | Nội dung dài cuộn được | Dialog có nội dung dài | 1. Mở 2. Cuộn | Cuộn tới hết; nút hành động luôn thấy và bấm được | P1 | Mọi | Tay | Liên quan ISC-0104 |
| UDG-0302 | Tiêu đề, nội dung, nút rõ nghĩa | Dialog xác nhận | 1. Đọc | Nói rõ việc gì sẽ xảy ra; nút ghi rõ hành động (Xoá / Giữ lại), hành động nguy hiểm có màu cảnh báo | P2 | Mọi | Tay | Liên quan UTX-0104 |
| UDG-0303 | Thứ tự nút theo chuẩn nền tảng | Dialog có hai nút | 1. Xem vị trí nút | Đúng với thiết kế / chuẩn nền tảng; nhất quán giữa các dialog | P3 | Mọi | Tay | |
| UDG-0304 | Không có nội dung che mất | Dialog có ảnh, chữ dài, chữ phóng to | 1. Bật chữ hệ thống lớn 2. Mở dialog | Không cắt, không tràn; nút không bị đẩy ra ngoài | P1 | Mọi | Tay | Liên quan UAC |

## 04. Bottom sheet

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UDG-0401 | Vuốt xuống đóng sheet | Sheet đang mở | 1. Vuốt xuống từ thanh kéo / đầu sheet | Sheet đóng (đúng thiết kế) | P1 | Mọi | Tay | |
| UDG-0402 | Kéo sheet đổi chiều cao | Sheet nhiều nấc chiều cao | 1. Kéo lên 2. Kéo xuống | Dừng ở nấc đúng; nội dung cuộn khi sheet đã cao nhất | P2 | Mọi | Tay | |
| UDG-0403 | Cuộn nội dung sheet không đóng nhầm | Sheet có danh sách | 1. Cuộn danh sách lên xuống | Cuộn danh sách; chỉ đóng khi đã ở đầu danh sách và kéo xuống | P1 | Mọi | Tay | Liên quan ISC |
| UDG-0404 | Sheet không bị thanh hệ thống che | Máy có home bar / thanh điều hướng | 1. Mở sheet | Nút cuối của sheet không bị home bar che | P1 | Android, iOS | Tay | Liên quan ULY |

## 05. Có ô nhập, bàn phím

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UDG-0501 | Dialog có ô nhập không bị bàn phím che | Dialog / sheet có ô nhập | 1. Chạm ô | Lớp dịch lên, ô và nút hành động thấy được (chi tiết IKB-0503) | P0 | Mọi | Tay | |
| UDG-0502 | Đóng lớp thì bàn phím đóng | Ô trong lớp đang focus | 1. Đóng lớp | Bàn phím đóng cùng (chi tiết IKB-0504) | P0 | Mọi | Tay | |
| UDG-0503 | Đóng lớp có chữ đang gõ | Đã gõ trong dialog | 1. Đóng | Hỏi bỏ thay đổi, hoặc đúng thiết kế; không mất lặng lẽ nếu là nội dung dài | P2 | Mọi | Tay | Liên quan DST |

## 06. Cỡ màn, xoay, vòng đời

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UDG-0601 | Dialog trên màn rộng | Máy tính bảng / web màn rộng | 1. Mở dialog / sheet | Độ rộng hợp lý (không giãn hết màn), căn giữa, đúng thiết kế | P2 | Mọi | Tay | Liên quan URE |
| UDG-0602 | Dialog trên màn nhỏ | Màn nhỏ nhất hỗ trợ | 1. Mở dialog | Hiện trọn, cuộn được, nút bấm được | P1 | Mọi | Tay | Liên quan CSZ |
| UDG-0603 | Xoay màn khi dialog mở | Dialog đang mở | 1. Xoay máy | Dialog vẫn mở, bố cục đúng, dữ liệu đã nhập còn | P2 | Android, iOS | Tay | Liên quan COR |
| UDG-0604 | Xuống nền khi dialog mở | Dialog đang mở | 1. Đưa app xuống nền 2. Quay lại | Dialog vẫn mở hoặc đóng đúng thiết kế; không mất lớp phủ lơ lửng | P2 | Android, iOS | Tay | Liên quan RLC |
| UDG-0605 | Rời màn khi dialog còn mở | Dialog tự mở khi có sự kiện (thông báo đẩy mở màn khác) | 1. Mở màn khác bằng thông báo | Dialog của màn cũ không đè lên màn mới | P2 | Mọi | Tay | |
