# Hình ảnh, biểu tượng (Image, icon)

[English](../../../../testcase/catalog/ui/image_icon.md) · *Tiếng Việt*

Khía cạnh: Giao diện (U) · Mã: UIC · Liên quan: ULD (đang tải), DMD (tệp ảnh), CDP (mật độ điểm ảnh), UCO (màu), UAC (khả năng tiếp cận), PME (bộ nhớ)
Kiểm ảnh và biểu tượng hiển thị: đúng ảnh, nét, đúng tỉ lệ và vùng cắt; ảnh đang tải, ảnh lỗi, ảnh mặc định; biểu tượng nhất quán, có nhãn.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Ảnh hiển thị đúng |
| 02 | Ảnh đang tải, lỗi, không có ảnh |
| 03 | Ảnh theo dữ liệu bất thường |
| 04 | Biểu tượng |
| 05 | Ảnh, biểu tượng theo chế độ hiển thị và khả năng tiếp cận |

## 01. Ảnh hiển thị đúng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UIC-0101 | Ảnh đúng nội dung | Màn có ảnh từ dữ liệu | 1. So ảnh hiện với dữ liệu nguồn | Đúng ảnh của bản ghi; không lẫn ảnh bản ghi khác (kể cả khi cuộn nhanh danh sách) | P0 | Mọi | Tay | |
| UIC-0102 | Ảnh nét trên màn mật độ cao | Máy màn mật độ cao (Retina, 3x) | 1. Xem ảnh, logo | Ảnh không mờ, không vỡ hạt | P2 | Mọi | Tay-máy thật | Liên quan CDP |
| UIC-0103 | Ảnh giữ đúng tỉ lệ | Ảnh có tỉ lệ khác khung (dọc, ngang, vuông) | 1. Xem ảnh trong khung | Ảnh không méo | P1 | Mọi | Tay | |
| UIC-0104 | Vùng cắt ảnh hợp lý | Ảnh đại diện, ảnh bìa bị cắt cho vừa khung | 1. Xem ảnh với nhiều kiểu ảnh gốc | Phần chính (mặt người, giữa ảnh) nằm trong khung, đúng thiết kế | P2 | Mọi | Tay | |
| UIC-0105 | Ảnh xoay đúng chiều | Ảnh chụp điện thoại có thông tin xoay (EXIF) | 1. Tải ảnh chụp dọc / ngang lên 2. Xem | Ảnh hiện đúng chiều | P1 | Mọi | Tay | Liên quan DMD |
| UIC-0106 | Xem ảnh phóng to | Ảnh mở được ở chế độ xem đầy đủ | 1. Chạm ảnh 2. Phóng to | Mở bản đủ nét; phóng, kéo được; đóng về đúng chỗ cũ | P2 | Mọi | Tay | Liên quan IPN |

## 02. Ảnh đang tải, lỗi, không có ảnh

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UIC-0201 | Ảnh đang tải có giữ chỗ | Mạng chậm | 1. Mở màn có ảnh | Nền / ảnh mờ giữ chỗ đúng tỉ lệ; bố cục không nhảy khi ảnh về | P2 | Mọi | Tay | Liên quan ULD-0202 |
| UIC-0202 | Ảnh lỗi có ảnh thay thế | Đường dẫn ảnh hỏng / ảnh đã xoá | 1. Mở bản ghi có ảnh lỗi | Hiện ảnh thay thế / biểu tượng lỗi; không khung trắng trơn, không crash | P1 | Mọi | Tay, Widget | |
| UIC-0203 | Ảnh đại diện mặc định | Người dùng chưa đặt ảnh đại diện | 1. Xem ảnh đại diện | Hiện ảnh mặc định / chữ cái đầu tên, đúng thiết kế | P1 | Mọi | Tay | |
| UIC-0204 | Mất mạng giữa lúc tải ảnh | Đang tải ảnh | 1. Tắt mạng 2. Bật lại | Ảnh hiện lỗi / giữ chỗ; có mạng lại thì tải tiếp (đúng thiết kế) | P2 | Mọi | Tay | Liên quan RNW |
| UIC-0205 | Ảnh đã tải không tải lại | Đã xem ảnh | 1. Rời màn 2. Quay lại | Ảnh hiện ngay từ cache | P2 | Mọi | Tay | Liên quan DCH, PNW |

## 03. Ảnh theo dữ liệu bất thường

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UIC-0301 | Ảnh rất lớn | Ảnh độ phân giải rất cao (vd. 8000 px) | 1. Mở màn có ảnh | Hiện được, không treo, không tăng bộ nhớ quá mức | P1 | Mọi | Tay | Liên quan PME, DMD |
| UIC-0302 | Ảnh rất nhỏ | Ảnh rất nhỏ (vd. 20 px) trong khung lớn | 1. Xem | Hiện đúng thiết kế (căn giữa / phóng), không vỡ bố cục | P3 | Mọi | Tay | |
| UIC-0303 | Ảnh định dạng đặc biệt | Ảnh HEIC, WebP, GIF động, PNG trong suốt | 1. Xem từng loại | Hiện đúng; GIF chạy (đúng thiết kế); nền trong suốt không thành đen | P2 | Mọi | Tay | Liên quan DMD |
| UIC-0304 | Danh sách nhiều ảnh cuộn nhanh | Danh sách dài có ảnh | 1. Cuộn nhanh lên xuống | Ảnh không nhảy lộn chỗ; không giật rõ | P2 | Mọi | Tay | Liên quan PSM |

## 04. Biểu tượng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UIC-0401 | Biểu tượng đúng thiết kế | Màn có biểu tượng | 1. So với thiết kế | Đúng hình, cỡ, màu | P2 | Mọi | Tay | |
| UIC-0402 | Biểu tượng nhất quán | Nhiều màn dùng biểu tượng | 1. So biểu tượng cùng nghĩa ở các màn | Cùng bộ, cùng độ đậm; cùng nghĩa thì cùng hình | P2 | Mọi | Tay | |
| UIC-0403 | Biểu tượng không bị che, không chồng | Biểu tượng nằm trên ảnh hoặc cạnh chữ | 1. Xem với dữ liệu dài / ảnh sáng tối | Biểu tượng nhìn rõ, không bị che, không che thông tin | P1 | Mọi | Tay | |
| UIC-0404 | Biểu tượng có hướng lật đúng | Ngôn ngữ viết phải sang trái (nếu hỗ trợ) | 1. Đổi ngôn ngữ | Mũi tên quay lại / tiến lật đúng; biểu tượng không có hướng giữ nguyên | P3 | Mọi | Tay | Liên quan CLC |
| UIC-0405 | Huy hiệu trên biểu tượng | Biểu tượng có huy hiệu số / chấm | 1. Có 1, 99, hơn 99 mục 2. Đọc hết | Hiện đúng số / "99+" / chấm theo cài đặt; mất khi đã đọc | P2 | Mọi | Tay | |

## 05. Theo chế độ hiển thị và khả năng tiếp cận

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UIC-0501 | Ảnh, biểu tượng ở chế độ tối | Chế độ tối | 1. Xem logo, biểu tượng, ảnh minh hoạ | Nhìn rõ, đủ tương phản; logo nền trong suốt không mất | P2 | Mọi | Tay | Liên quan UCO |
| UIC-0502 | Nút chỉ có biểu tượng có nhãn | Bật VoiceOver / TalkBack | 1. Di chuyển tới nút chỉ có biểu tượng | Đọc nhãn rõ nghĩa (vd. "Đóng", "Tìm kiếm"), không đọc tên tệp ảnh | P1 | Mọi | Tay-máy thật | WCAG 1.1.1; liên quan UAC |
| UIC-0503 | Ảnh có chữ thay thế, ảnh trang trí bị bỏ qua | Bật trình đọc màn hình | 1. Duyệt ảnh nội dung và ảnh trang trí | Ảnh nội dung có mô tả; ảnh trang trí bị bỏ qua | P2 | Mọi | Tay-máy thật | WCAG 1.1.1 |
| UIC-0504 | Biểu tượng đủ tương phản | Biểu tượng mang thông tin | 1. Đo tương phản với nền | Tối thiểu 3:1 | P2 | Mọi | Công cụ | WCAG 1.4.11 |
