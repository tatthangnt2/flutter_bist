# Trạng thái thành phần (State)

[English](../../../../testcase/catalog/ui/state.md) · *Tiếng Việt*

Khía cạnh: Giao diện (U) · Mã: UST · Liên quan: ITA (chạm), IFC (focus), IPT (hover), UCO (màu), UAC (khả năng tiếp cận)
Kiểm thành phần hiển thị đúng mọi trạng thái: thường, nhấn, hover, focus, chọn, vô hiệu, lỗi, đang xử lý; đổi trạng thái đúng lúc, giữ trạng thái đúng.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Đủ các trạng thái hiển thị |
| 02 | Vô hiệu |
| 03 | Chọn, bật / tắt |
| 04 | Đổi và giữ trạng thái |
| 05 | Trạng thái theo chế độ hiển thị |

## 01. Đủ các trạng thái hiển thị

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UST-0101 | Trạng thái thường đúng thiết kế | Thành phần ở trạng thái thường | 1. Mở màn, quan sát | Màu, viền, chữ, biểu tượng đúng với thiết kế | P1 | Mọi | Tay | |
| UST-0103 | Trạng thái hover | Web / máy có chuột | 1. Đưa con trỏ lên thành phần | Hiển thị trạng thái hover đúng với thiết kế; con trỏ đổi hình | P2 | Web | Tay | Liên quan IPT |
| UST-0105 | Trạng thái lỗi | Thành phần có trạng thái lỗi (ô nhập sai) | 1. Làm thành phần vào trạng thái lỗi | Viền / màu lỗi kèm chữ hoặc biểu tượng, không chỉ dùng màu | P1 | Mọi | Tay, Widget | WCAG 1.4.1; liên quan UER |
| UST-0106 | Trạng thái đang xử lý | Nút gọi máy chủ | 1. Bấm 2. Quan sát trong lúc chờ | Hiện dấu hiệu đang xử lý (vòng quay trong nút, chữ đổi), kích thước nút không nhảy | P1 | Mọi | Tay | Liên quan ULD, IRP-0301 |

## 02. Vô hiệu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UST-0201 | Vô hiệu nhìn rõ là vô hiệu | Thành phần vô hiệu | 1. Quan sát | Khác rõ với trạng thái thường (mờ, xám) nhưng chữ vẫn đọc được | P1 | Mọi | Tay | |
| UST-0203 | Hết vô hiệu khi đủ điều kiện | Thiết kế vô hiệu nút tới khi biểu mẫu hợp lệ | 1. Điền đủ, đúng 2. Xoá một trường bắt buộc | Nút bật ngay khi đủ; tắt lại khi thiếu | P1 | Mọi | Tay, Widget | Liên quan DNL-0106 |
| UST-0204 | Trình đọc màn hình đọc là vô hiệu | Bật VoiceOver / TalkBack | 1. Di chuyển tới thành phần vô hiệu | Đọc kèm "vô hiệu" / "không khả dụng" | P2 | Android, iOS | Tay-máy thật | Liên quan UAC |

## 03. Chọn, bật / tắt

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UST-0301 | Trạng thái chọn khác rõ chưa chọn | Tab, thẻ lọc, mục danh sách, nút chọn | 1. Chọn một mục | Mục chọn hiển thị khác rõ, không chỉ bằng màu | P1 | Mọi | Tay | WCAG 1.4.1 |
| UST-0302 | Chỉ một mục chọn khi chọn một | Nhóm chọn một | 1. Chọn A 2. Chọn B | Chỉ B hiện là đã chọn | P1 | Mọi | Tay, Widget | |
| UST-0303 | Trạng thái bật / tắt khớp dữ liệu | Công tắc, ô đánh dấu, nút thích | 1. Đổi trạng thái 2. Tải lại màn | Trạng thái hiển thị khớp với dữ liệu đã lưu | P1 | Mọi | Tay | Liên quan DIT |
| UST-0304 | Trạng thái nửa chọn | Ô đánh dấu cha có con chọn một phần | 1. Chọn một phần con | Ô cha ở trạng thái nửa chọn (đúng thiết kế) | P3 | Mọi | Tay | |

## 04. Đổi và giữ trạng thái

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UST-0401 | Đổi trạng thái ngay khi thao tác | Thành phần đổi trạng thái khi bấm | 1. Bấm | Trạng thái đổi ngay (lạc quan), quay lại trạng thái cũ và báo lỗi nếu máy chủ từ chối | P1 | Mọi | Tay | Liên quan PRS |
| UST-0402 | Giữ trạng thái khi cuộn ra khỏi màn | Mục đã chọn trong danh sách dài | 1. Cuộn mục ra khỏi màn 2. Cuộn lại | Vẫn ở trạng thái chọn | P2 | Mọi | Tay | Liên quan ISC |
| UST-0403 | Giữ trạng thái khi quay lại màn | Đã đổi giá trị của thành phần (công tắc, ô đánh dấu, thanh trượt), đã cuộn, đổi tab, đặt bộ lọc | 1. Mở màn khác 2. Quay lại bằng Back | Giá trị vừa đổi, chỗ cuộn, tab đang chọn, bộ lọc còn nguyên | P2 | Mọi | Tay | |
| UST-0404 | Đồng bộ trạng thái giữa các màn | Cùng dữ liệu hiện ở hai màn (danh sách, chi tiết) | 1. Đổi ở màn chi tiết 2. Quay về danh sách | Danh sách hiện trạng thái mới | P1 | Mọi | Tay | Liên quan DIT |
| UST-0405 | Trạng thái nhấn không bị kẹt | Thành phần bấm được | 1. Nhấn rồi kéo ra ngoài / chuyển màn khi đang nhấn | Không còn kẹt ở trạng thái nhấn khi quay lại | P3 | Mọi | Tay | |

## 05. Trạng thái theo chế độ hiển thị

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UST-0501 | Mọi trạng thái ở chế độ tối | Chế độ tối | 1. Xem các trạng thái của thành phần | Mọi trạng thái phân biệt rõ, đủ tương phản | P2 | Mọi | Tay | Liên quan UCO |
| UST-0502 | Trạng thái khi tăng tương phản | Bật tăng tương phản / chữ đậm của hệ thống | 1. Xem các trạng thái | Vẫn phân biệt được, đúng với thiết kế | P3 | Android, iOS | Tay | Liên quan CSY |
