# Nhấn giữ (Long press)

[English](../../../../testcase/catalog/interaction/long_press.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: ILP · Liên quan: ITA (chạm), IDR (kéo), ICP (chọn chữ), UMN (menu), UAC (khả năng tiếp cận)
Kiểm nhấn giữ: mở menu ngữ cảnh, chế độ chọn, xem trước; ngưỡng thời gian; nhấn giữ rồi kéo; có cách thay thế.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Kích hoạt nhấn giữ |
| 02 | Ngưỡng thời gian, nhả tay |
| 03 | Nhấn giữ rồi kéo |
| 04 | Cách thay thế, web |

## 01. Kích hoạt nhấn giữ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ILP-0101 | Nhấn giữ mở menu ngữ cảnh | Phần tử có hành động nhấn giữ | 1. Nhấn giữ khoảng 0,5 giây | Menu / hành động đúng với thiết kế hiện ra; menu đúng chỗ, không tràn màn | P1 | Mọi | Tay, Widget | Liên quan UMN |
| ILP-0102 | Có phản hồi khi đủ thời gian giữ | Phần tử có hành động nhấn giữ | 1. Nhấn giữ | Có rung nhẹ / hiệu ứng (phóng, mờ nền) lúc kích hoạt, đúng với thiết kế | P2 | Android, iOS | Tay-máy thật | |
| ILP-0103 | Nhấn giữ vào chế độ chọn nhiều | Danh sách hỗ trợ chọn nhiều | 1. Nhấn giữ một mục 2. Chạm các mục khác | Vào chế độ chọn; mục đầu được chọn; chạm mục khác thêm / bỏ chọn; có cách thoát chế độ chọn | P2 | Mọi | Tay | |
| ILP-0104 | Nhấn giữ trên chữ | Nội dung chữ cho phép chọn | 1. Nhấn giữ một từ | Từ được chọn, hiện menu chép / dán của hệ điều hành | P2 | Mọi | Tay | Liên quan ICP |
| ILP-0105 | Nhấn giữ trên ảnh, link | Ảnh / link trong nội dung | 1. Nhấn giữ | Đúng với thiết kế: menu lưu ảnh, chép link, xem trước; không mở link ngay | P3 | Mọi | Tay | |
| ILP-0106 | Phần tử không có nhấn giữ | Phần tử chỉ có chạm | 1. Nhấn giữ | Không có hành động lạ; nhả tay có thể tính là chạm (đúng chuẩn hệ điều hành) | P3 | Mọi | Tay | |

## 02. Ngưỡng thời gian, nhả tay

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ILP-0201 | Nhả trước ngưỡng là chạm thường | Phần tử có cả chạm và nhấn giữ | 1. Nhấn rồi nhả nhanh | Chạy hành động chạm; không mở menu nhấn giữ | P1 | Mọi | Tay | Liên quan ITA-0101 |
| ILP-0202 | Nhả sau khi menu hiện | Đã nhấn giữ, menu đã hiện | 1. Nhả tay | Menu vẫn mở; hành động chạm không chạy thêm | P1 | Mọi | Tay | |
| ILP-0203 | Nhấn giữ khi đang cuộn | Danh sách cuộn được, mục có hành động nhấn giữ | 1. Kéo để cuộn 2. Dừng tay trên một mục, chưa nhấc tay, giữ hơn 1 giây | Hành động nhấn giữ không chạy, vì tay vẫn đang trong lượt cuộn | P3 | Mọi | Tay | Liên quan ISC |
| ILP-0204 | Nhấn giữ lâu không lặp hành động | Phần tử có nhấn giữ | 1. Giữ rất lâu (5 giây) | Hành động chỉ chạy một lần, trừ nút thiết kế lặp (tăng giảm số) | P2 | Mọi | Tay | |
| ILP-0205 | Nút giữ để lặp (tăng, giảm) | Nút + / − có giữ để lặp | 1. Giữ nút | Giá trị đổi liên tục, có thể tăng tốc; dừng đúng khi nhả, không vượt giới hạn | P3 | Mọi | Tay | Liên quan DBV |

## 03. Nhấn giữ rồi kéo

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ILP-0301 | Nhấn giữ rồi kéo để sắp xếp | Danh sách sắp xếp bằng kéo | 1. Nhấn giữ mục 2. Kéo tới vị trí mới 3. Thả | Mục chuyển chỗ đúng (chi tiết ở IDR) | P2 | Mọi | Tay | Liên quan IDR |
| ILP-0302 | Nhấn giữ rồi kéo chọn trong menu | Menu ngữ cảnh mở bằng nhấn giữ | 1. Nhấn giữ 2. Không nhả, kéo tới một mục menu 3. Nhả | Chạy mục được nhả lên (đúng chuẩn iOS / thiết kế) | P3 | iOS | Tay | |
| ILP-0303 | Nhấn giữ rồi kéo ra ngoài thì huỷ | Nút giữ để thực hiện (vd. giữ để ghi âm) | 1. Nhấn giữ 2. Kéo ra vùng huỷ / ra ngoài 3. Nhả | Huỷ đúng với thiết kế, không thực hiện hành động | P1 | Mọi | Tay | |
| ILP-0304 | Giữ để làm, nhả để gửi | Nút giữ để ghi âm / quay | 1. Nhấn giữ 2. Nhả 3. Nhấn giữ lại, vuốt tới biểu tượng khoá rồi nhả (nếu thiết kế có khoá) | Bắt đầu khi giữ, kết thúc / gửi khi nhả; đã vuốt tới khoá thì nhả tay vẫn tiếp tục, không tự gửi | P1 | Mọi | Tay | |

## 04. Cách thay thế, web

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ILP-0401 | Có cách thay thế cho nhấn giữ | Hành động mở bằng nhấn giữ | 1. Tìm nút khác (⋯, nút chọn) cho cùng hành động | Có cách làm bằng chạm một lần | P2 | Mọi | Tay | WCAG 2.5.1 |
| ILP-0402 | Trình đọc màn hình mở được hành động | Bật VoiceOver / TalkBack | 1. Mở danh sách hành động của phần tử | Hành động nhấn giữ có trong danh sách hành động của trình đọc | P2 | Android, iOS | Tay-máy thật | Liên quan UAC |
| ILP-0403 | Web: chuột phải thay nhấn giữ | Web, máy tính; phần tử có menu nhấn giữ trên app | 1. Nhấp chuột phải vào phần tử | Hiện menu của app, không hiện menu trình duyệt | P2 | Web | Tay | Liên quan IPT |
| ILP-0404 | Web trên điện thoại: nhấn giữ không mở menu trình duyệt ngoài ý muốn | Web trên điện thoại, phần tử có nhấn giữ | 1. Nhấn giữ | Hành động của app chạy; menu chép / lưu của trình duyệt không chen vào (đúng thiết kế) | P3 | Web | Tay | |
| ILP-0405 | Web: chuột phải ở chỗ không có menu của app | Web, máy tính; chỗ không có menu của app (đoạn chữ, vùng trống) | 1. Nhấp chuột phải vào chỗ đó | Hiện menu của trình duyệt | P2 | Web | Tay | Liên quan ILP-0403 |
