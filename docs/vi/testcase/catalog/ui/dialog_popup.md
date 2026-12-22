# Dialog, popup, bottom sheet

[English](../../../../testcase/catalog/ui/dialog_popup.md) · *Tiếng Việt*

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
| 07 | Chạm nền, Back, vuốt: đóng hay giữ |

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
| UDG-0202 | Đóng bằng chạm nền | Dialog đang mở | 1. Chạm nền mờ | Dialog đóng, không chạy hành động nào; hộp bắt buộc chọn, đang nhập dở, đang xử lý thì theo cụm UDG-07 | P1 | Mọi | Tay | Liên quan ITA-0602 |
| UDG-0203 | Back đóng lớp trên cùng | Dialog / sheet đang mở | 1. Nhấn Back / Esc | Chỉ lớp trên cùng đóng, màn phía sau giữ nguyên; dialog bắt buộc chọn thì không đóng (UDG-0701) | P1 | Android, Web | Tay | Liên quan INV, IHW |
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
| UDG-0404 | Sheet không bị thanh hệ thống che | Máy có home bar / thanh điều hướng | 1. Mở sheet | Nút cuối của sheet không bị home bar hoặc thanh điều hướng che | P1 | Android, iOS | Tay | Liên quan ULY |

## 05. Có ô nhập, bàn phím

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UDG-0501 | Dialog có ô nhập không bị bàn phím che | Dialog / sheet có ô nhập | 1. Chạm ô | Lớp dịch lên, ô và nút hành động thấy được (chi tiết IKB-0503) | P0 | Mọi | Tay | |
| UDG-0502 | Đóng lớp thì bàn phím đóng | Ô trong lớp đang focus | 1. Đóng lớp | Bàn phím đóng cùng (chi tiết IKB-0504) | P0 | Mọi | Tay | |
| UDG-0503 | Đóng lớp có chữ đang gõ | Đã gõ trong dialog | 1. Đóng | Hỏi trước khi bỏ; chọn ở lại thì chữ còn nguyên | P2 | Mọi | Tay | Liên quan DST |

## 06. Cỡ màn, xoay, vòng đời

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UDG-0601 | Dialog trên màn rộng | Máy tính bảng / web màn rộng | 1. Mở dialog / sheet | Độ rộng hợp lý (không giãn hết màn), căn giữa, đúng thiết kế | P2 | Mọi | Tay | Liên quan URE |
| UDG-0602 | Dialog trên màn nhỏ | Màn nhỏ nhất hỗ trợ | 1. Mở dialog | Hiện trọn, cuộn được, nút bấm được | P1 | Mọi | Tay | Liên quan CSZ |
| UDG-0603 | Xoay màn khi dialog mở | Dialog đang mở | 1. Xoay máy | Dialog vẫn mở, bố cục đúng, dữ liệu đã nhập còn | P2 | Android, iOS | Tay | Liên quan COR |
| UDG-0604 | Xuống nền khi dialog mở | Dialog đang mở | 1. Đưa app xuống nền 2. Quay lại | Dialog vẫn mở, nội dung còn; không còn lớp phủ lơ lửng | P2 | Android, iOS | Tay | Liên quan RLC |
| UDG-0605 | Rời màn khi dialog còn mở | Đang mở dialog, có thông báo đẩy dẫn tới màn khác | 1. Chạm thông báo để mở màn khác | Dialog của màn cũ không đè lên màn mới | P2 | Mọi | Tay | |

## 07. Chạm nền, Back, vuốt: đóng hay giữ

**Quy tắc chung:** hộp thoại, bottom sheet đang mở mà người dùng chạm nền, nhấn Back hoặc vuốt xuống thì lớp trên cùng đóng, và tính là Huỷ.

**Ngoại lệ, không đóng ngay:** hộp bắt buộc chọn; lớp có nội dung đang nhập dở (hỏi trước); lớp đang xử lý. Hộp xác nhận kiểu iOS cũng không đóng khi chạm nền; app dùng kiểu này thì ghi vào thiết kế.

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UDG-0701 | Hộp bắt buộc chọn chỉ đóng khi đã chọn | Hộp bắt buộc chọn (bắt cập nhật, chấp nhận điều khoản) | 1. Chạm nền 2. Nhấn Back / Esc 3. Vuốt xuống (nếu là sheet) | Hộp vẫn mở sau cả ba cách; chọn một nút thì hộp đóng | P1 | Mọi | Tay, Widget | Ngoại lệ; liên quan CAV-0201 |
| UDG-0702 | Đóng không qua nút nào thì tính là Huỷ | Hộp xác nhận một hành động (xoá, gửi) | 1. Đóng bằng chạm nền, Back, Esc hoặc vuốt | Hành động không chạy, dữ liệu không đổi, giống bấm Huỷ | P1 | Mọi | Tay, Widget | Quy tắc chung; liên quan FDL-0102 |
| UDG-0703 | Mọi cách đóng đều hỏi khi có nội dung đang nhập dở | Lớp có ô nhập, đã gõ hoặc đã thêm ảnh | 1. Đóng lần lượt bằng ✕, chạm nền, Back, vuốt xuống | Cách nào cũng hỏi trước khi bỏ; chọn ở lại thì nội dung còn đủ | P1 | Mọi | Tay | Mọi biến thể; liên quan UDG-0503 |
| UDG-0704 | Đóng lớp khi đang xử lý | Đã bấm nút chính, máy chủ chưa trả lời | 1. Chạm nền / nhấn Back trong lúc chờ | Lớp giữ nguyên tới khi có kết quả; hành động không chạy hai lần | P1 | Mọi | Tay | Ngoại lệ; liên quan IRP-0305, IHW-0103 |
| UDG-0705 | Hành động trong lớp bị lỗi thì lớp còn mở | Lớp có ô nhập, máy chủ trả lỗi hoặc mất mạng | 1. Bấm nút chính | Lớp còn mở, báo lỗi trong lớp, dữ liệu đã nhập còn, bấm lại được | P1 | Mọi | Tay, Widget | Lặp, chậm, lỗi; liên quan DST-0104 |
| UDG-0706 | Chạm chỗ trống bên trong lớp không đóng | Lớp đang mở, có khoảng trống quanh chữ, nút | 1. Chạm chỗ trống bên trong lớp | Lớp vẫn mở | P2 | Mọi | Tay, Widget | Giáp ngoại lệ |
| UDG-0707 | Bôi đen chữ rồi thả chuột ra ngoài không đóng | Lớp có ô nhập, dùng chuột | 1. Nhấn trong ô, kéo để chọn chữ 2. Thả chuột ở nền | Lớp vẫn mở, chữ được chọn | P2 | Web | Tay | Giáp ngoại lệ |
| UDG-0708 | Hai lớp chồng nhau thì chạm nền chỉ đóng lớp trên | Dialog mở trên một sheet hoặc dialog khác | 1. Chạm nền một lần | Chỉ lớp trên cùng đóng, lớp dưới còn nguyên | P2 | Mọi | Tay, Widget | Giáp ngoại lệ; liên quan UDG-0203 |
| UDG-0709 | Bấm nhanh hai lần vào nút mở thì lớp không tự đóng | Nút mở nằm ở chỗ mà nền sẽ phủ lên | 1. Bấm nút hai lần thật nhanh | Lớp mở và ở lại; lần chạm thứ hai không trúng nền làm đóng | P2 | Mọi | Tay | Lặp, chậm, lỗi; liên quan UDG-0102 |
