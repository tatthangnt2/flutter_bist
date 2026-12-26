# Khả năng tiếp cận (Accessibility)

[English](../../../../testcase/catalog/ui/accessibility.md) · *Tiếng Việt*

Khía cạnh: Giao diện (U) · Mã: UAC · Liên quan: IFC (focus), UST (trạng thái), UCO (màu), USZ (vùng chạm), CSY (cài đặt hệ thống), UAN (chuyển động)
Kiểm app dùng được cho người khiếm thị, khó nhìn, khó thao tác: trình đọc màn hình, cỡ chữ lớn, tương phản, không chỉ dùng màu, vùng chạm, điều khiển bằng bàn phím, giảm chuyển động.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ (vd. Accessibility Scanner, Accessibility Inspector, Lighthouse), Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Trình đọc màn hình: tên, vai trò, trạng thái |
| 02 | Trình đọc màn hình: thứ tự, thông báo, thao tác |
| 03 | Cỡ chữ, phóng to, dàn lại nội dung |
| 04 | Màu, tương phản |
| 05 | Vùng chạm, cử chỉ, bàn phím |
| 06 | Chuyển động, thời gian |

## 01. Trình đọc màn hình: tên, vai trò, trạng thái

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UAC-0101 | Mọi phần tử bấm được có tên đọc được | Bật VoiceOver / TalkBack / trình đọc web | 1. Duyệt toàn màn | Nghe tên là biết nút, link, ô nhập đó làm gì; nút hiện "Lưu" thì trình đọc cũng nói "Lưu" | P1 | Mọi | Tay-máy thật | WCAG 4.1.2, 2.5.3 |
| UAC-0102 | Đọc đúng vai trò | Bật VoiceOver / TalkBack / trình đọc web | 1. Duyệt nút, link, công tắc, ô nhập, tiêu đề | Đọc kèm vai trò (nút, công tắc, tiêu đề…) | P2 | Mọi | Tay-máy thật | WCAG 4.1.2 |
| UAC-0103 | Đọc trạng thái | Bật VoiceOver / TalkBack, thành phần có trạng thái (công tắc, ô đánh dấu, nút vô hiệu) | 1. Duyệt công tắc, ô đánh dấu, tab, mục đã chọn, phần tử vô hiệu | Đọc trạng thái hiện tại (bật, đã chọn, vô hiệu) và trạng thái mới sau khi đổi | P1 | Mọi | Tay-máy thật | Liên quan UST-0204 |
| UAC-0104 | Ô nhập có nhãn, lỗi được đọc | Bật VoiceOver / TalkBack, biểu mẫu có ô nhập | 1. Tới ô nhập 2. Gây lỗi | Đọc nhãn ô (không chỉ chữ gợi ý); lỗi được đọc khi xuất hiện | P1 | Mọi | Tay-máy thật | |

## 02. Trình đọc màn hình: thứ tự, thông báo, thao tác

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UAC-0201 | Thứ tự đọc hợp lý | Bật trình đọc màn hình | 1. Vuốt tới lần lượt từ đầu tới cuối màn | Thứ tự theo bố cục nhìn thấy; không nhảy lung tung, không bỏ sót | P1 | Mọi | Tay-máy thật | WCAG 1.3.2, 2.4.3 |
| UAC-0202 | Không đọc phần tử bị che / ẩn | Màn có nút mở dialog và có phần tử ẩn | 1. Mở dialog, duyệt hết các phần tử 2. Đóng dialog, duyệt hết màn | Khi dialog mở chỉ đọc nội dung dialog, không đọc màn phía sau; phần tử ẩn không được đọc | P1 | Mọi | Tay-máy thật | Liên quan IFC-0301 |
| UAC-0203 | Thông báo trạng thái được đọc | Thao tác tạo thông báo (đã lưu, lỗi, đang tải) | 1. Kích hoạt | Nghe được thông báo ngay khi nó hiện; người dùng vẫn ở nguyên chỗ đang thao tác | P2 | Mọi | Tay-máy thật | WCAG 4.1.3; liên quan UFB, ULD-0104 |
| UAC-0204 | Kích hoạt mọi chức năng bằng trình đọc | Bật trình đọc | 1. Dùng chạm hai lần / hành động tuỳ chỉnh để làm luồng chính | Làm được hết luồng chính, kể cả thao tác vuốt, nhấn giữ, kéo (qua hành động thay thế) | P1 | Mọi | Tay-máy thật | Liên quan ILP-0402 |
| UAC-0205 | Tiêu đề màn được đọc khi mở màn | Bật trình đọc | 1. Mở màn mới | Đọc tiêu đề màn / focus vào đầu màn | P2 | Mọi | Tay-máy thật | |

## 03. Cỡ chữ, phóng to, dàn lại nội dung

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UAC-0301 | Cỡ chữ hệ thống lớn nhất | Đặt cỡ chữ hệ thống lớn nhất (cả cỡ khả năng tiếp cận trên iOS) | 1. Duyệt các màn chính | Chữ to lên; không cắt, không chồng, không mất nút; cuộn được tới hết | P1 | Android, iOS | Tay | WCAG 1.4.4; liên quan CSY, ISC-0703 |
| UAC-0302 | Phóng to 200 % trên web | Trình duyệt phóng to 200 % | 1. Duyệt các màn chính | Đọc được hết chữ, bấm được mọi nút như ở mức 100 % | P1 | Web | Tay | WCAG 1.4.4 |
| UAC-0303 | Bề rộng 320 px không cuộn ngang | Web, cửa sổ rộng 320 px (hoặc phóng to 400 %) | 1. Duyệt các màn | Nội dung dàn lại một cột, không cần cuộn ngang (trừ bảng, bản đồ) | P2 | Web | Tay | WCAG 1.4.10 |
| UAC-0304 | Giãn dòng, giãn chữ không vỡ | Tăng giãn dòng / giãn chữ (công cụ, cài đặt) | 1. Xem các màn | Không mất chữ, không chồng | P3 | Web | Công cụ | WCAG 1.4.12 |
| UAC-0305 | Phóng to màn hệ thống | Bật thu phóng màn (Zoom, phóng đại) | 1. Dùng luồng chính | Vẫn dùng được; nội dung quan trọng không chỉ nằm ở mép | P3 | Android, iOS | Tay | |

## 04. Màu, tương phản

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UAC-0401 | Tương phản chữ đủ | Màn có chữ trên nền màu / ảnh | 1. Đo tương phản | Chữ thường ≥ 4,5:1, chữ lớn ≥ 3:1, ở cả chế độ sáng và tối | P1 | Mọi | Công cụ | WCAG 1.4.3; liên quan UCO |
| UAC-0402 | Tương phản thành phần không phải chữ | Viền ô nhập, biểu tượng, công tắc | 1. Đo tương phản | ≥ 3:1 | P2 | Mọi | Công cụ | WCAG 1.4.11 |
| UAC-0403 | Không chỉ dùng màu để báo | Lỗi, trạng thái, biểu đồ | 1. Xem ở chế độ xám (tắt màu) | Nhìn ảnh xám vẫn biết mục nào lỗi, mục nào xong, nhờ chữ, biểu tượng hoặc hình | P1 | Mọi | Tay | WCAG 1.4.1 |
| UAC-0404 | Đảo màu, bộ lọc màu của hệ thống | Bật đảo màu / bộ lọc mù màu | 1. Xem các màn | Vẫn đọc được; ảnh, video không bị đảo màu sai (đúng chuẩn hệ điều hành) | P3 | Android, iOS | Tay | Liên quan CSY |

## 05. Vùng chạm, cử chỉ, bàn phím

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UAC-0501 | Vùng chạm đủ lớn | Màn có phần tử bấm được | 1. Kiểm bằng công cụ quét | Không có phần tử bấm được nhỏ hơn mức tối thiểu | P1 | Mọi | Công cụ | WCAG 2.5.8; liên quan ITA-0201 |
| UAC-0502 | Cử chỉ phức tạp có cách thay thế | Thao tác vuốt, chụm, kéo, nhấn giữ | 1. Tìm cách làm bằng một chạm | Có nút / hành động thay thế | P2 | Mọi | Tay | WCAG 2.5.1, 2.5.7 |
| UAC-0503 | Dùng được hoàn toàn bằng bàn phím | Web / bàn phím rời | 1. Làm luồng chính chỉ bằng bàn phím | Làm được hết; focus nhìn thấy (chi tiết IFC-0205) | P1 | Web | Tay | WCAG 2.1.1 |
| UAC-0504 | Điều khiển bằng công tắc / giọng nói | Bật Switch Control / Voice Control / Voice Access | 1. Làm một thao tác chính | Phần tử chọn được, đọc tên được để ra lệnh | P3 | Android, iOS | Tay-máy thật | |
| UAC-0505 | Không bắt lắc, nghiêng máy | Tính năng dùng chuyển động máy | 1. Tìm cách khác | Có cách khác để làm việc đó; tắt được phản hồi theo chuyển động | P3 | Android, iOS | Tay | WCAG 2.5.4 |

## 06. Chuyển động, thời gian

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UAC-0601 | Tôn trọng giảm chuyển động | Bật giảm chuyển động của hệ thống | 1. Chuyển màn, mở dialog, xem hiệu ứng | Hiệu ứng lớn tắt / thay bằng mờ dần | P2 | Mọi | Tay | WCAG 2.3.3; liên quan UAN |
| UAC-0602 | Không nhấp nháy nguy hiểm | Màn có hiệu ứng nhấp nháy | 1. Quan sát | Không nháy quá 3 lần mỗi giây | P1 | Mọi | Tay | WCAG 2.3.1 |
| UAC-0603 | Thông báo tự ẩn đủ thời gian đọc | Snackbar / toast có nút hành động | 1. Bật trình đọc màn hình 2. Gây thông báo | Đủ thời gian đọc và bấm; hoặc có cách mở lại | P2 | Mọi | Tay-máy thật | WCAG 2.2.1; liên quan UFB |
| UAC-0604 | Nội dung tự chạy dừng được | Băng chuyền, video tự phát | 1. Tìm cách dừng | Có nút dừng / tạm dừng | P2 | Mọi | Tay | WCAG 2.2.2 |
