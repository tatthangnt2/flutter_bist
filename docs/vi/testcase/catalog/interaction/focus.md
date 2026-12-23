# Focus

[English](../../../../testcase/catalog/interaction/focus.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: IFC · Liên quan: IKB (bàn phím), IHW (bàn phím rời), UAC (khả năng tiếp cận), UDG (dialog)
Kiểm phần tử nào đang nhận thao tác: nhận focus, dấu hiệu focus, thứ tự chuyển focus, giữ và trả focus khi mở / đóng lớp, không kẹt focus.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Nhận focus, dấu hiệu focus |
| 02 | Thứ tự chuyển focus |
| 03 | Mở, đóng lớp (dialog, sheet, menu) |
| 04 | Phần tử đang focus thay đổi (ẩn, xoá, vô hiệu) |
| 05 | Mất focus, bỏ focus |

## 01. Nhận focus, dấu hiệu focus

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IFC-0101 | Chạm ô thì ô nhận focus | Màn có ô nhập | 1. Chạm ô | Ô có dấu hiệu focus (viền, con trỏ nhấp nháy); chỉ một ô focus | P0 | Mọi | Tay, Widget | |
| IFC-0102 | Focus nhìn thấy được khi dùng bàn phím | Web / máy có bàn phím rời | 1. Nhấn Tab qua các phần tử | Phần tử đang focus có dấu hiệu rõ (viền, nền), đủ tương phản | P1 | Web, Android, iOS | Tay | WCAG 2.4.7; liên quan UAC |
| IFC-0103 | Phần tử đang focus không bị che | Phần tử nằm gần thanh dưới, đầu trang ghim, bàn phím | 1. Chuyển focus tới phần tử đó | Màn tự cuộn để thấy phần tử đang focus; thanh dưới, đầu trang ghim, bàn phím không đè kín nó | P1 | Mọi | Tay | WCAG 2.4.11 |
| IFC-0104 | Focus tự đặt khi mở màn | Màn chỉ có một việc chính (tìm kiếm, soạn tin) | 1. Mở màn | Ô chính nhận focus ngay khi mở màn | P2 | Mọi | Tay, Widget | Liên quan IKB-0102 |
| IFC-0105 | Trình đọc màn hình đọc phần tử đang focus | Bật VoiceOver / TalkBack | 1. Di chuyển focus của trình đọc qua các phần tử | Đọc đúng tên, vai trò, trạng thái của phần tử đang focus | P1 | Mọi | Tay-máy thật | Liên quan UAC |

## 02. Thứ tự chuyển focus

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IFC-0201 | Thứ tự Tab / Tiếp hợp lý | Biểu mẫu nhiều ô | 1. Từ ô đầu nhấn Tab (bàn phím rời) hoặc Tiếp (bàn phím ảo) liên tục | Focus đi theo thứ tự đọc (trên xuống, trái sang phải), không nhảy lung tung | P1 | Mọi | Tay | WCAG 2.4.3; liên quan IKB-0601 |
| IFC-0202 | Shift+Tab đi ngược | Web / bàn phím rời | 1. Nhấn Shift+Tab | Focus đi ngược đúng thứ tự | P2 | Web | Tay | |
| IFC-0203 | Không kẹt focus | Web / bàn phím rời | 1. Nhấn Tab qua toàn bộ màn, kể cả qua thành phần nhúng (bản đồ, video, trình soạn thảo) | Focus đi ra được khỏi mọi thành phần, không kẹt ở một chỗ | P1 | Web | Tay | WCAG 2.1.2 |
| IFC-0204 | Bỏ qua phần tử ẩn, vô hiệu | Có phần tử ẩn / vô hiệu giữa các ô | 1. Nhấn Tab / Tiếp qua vùng đó | Focus không dừng ở phần tử ẩn hay vô hiệu | P2 | Mọi | Tay | |
| IFC-0205 | Mọi phần tử bấm được đều tới được bằng bàn phím | Web / bàn phím rời | 1. Nhấn Tab qua toàn màn | Mọi nút, link, ô nhập đều nhận focus và kích hoạt được bằng Enter / Space | P1 | Web | Tay | WCAG 2.1.1; liên quan IHW |

## 03. Mở, đóng lớp

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IFC-0301 | Mở dialog thì focus vào dialog | Màn có nút mở dialog | 1. Mở dialog bằng bàn phím / trình đọc màn hình | Focus nằm trong dialog; Tab không ra phần tử phía sau | P1 | Mọi | Tay | Liên quan UDG |
| IFC-0302 | Đóng dialog thì focus trở về chỗ cũ | Đã mở dialog từ một nút | 1. Đóng dialog | Focus về nút đã mở dialog (hoặc phần tử hợp lý) | P2 | Mọi | Tay | |
| IFC-0303 | Esc đóng dialog, menu | Web / bàn phím rời, dialog hoặc menu đang mở | 1. Nhấn Esc | Lớp trên cùng đóng, đúng với thiết kế | P2 | Web | Tay | Liên quan IHW |
| IFC-0304 | Đóng sheet có ô đang focus | Bottom sheet có ô đang focus | 1. Đóng sheet | Ô mất focus; không còn bàn phím; màn dưới không có ô nào bị focus ngoài ý muốn | P1 | Mọi | Tay, Widget | Liên quan IKB-0504 |
| IFC-0305 | Quay lại màn cũ không tự focus ngoài ý muốn | Đã rời màn có ô từng focus | 1. Quay lại màn đó | Đúng với thiết kế; không tự bật bàn phím ngoài ý muốn | P1 | Mọi | Tay | Liên quan IKB-0303 |

## 04. Phần tử đang focus thay đổi

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IFC-0401 | Phần tử đang focus bị ẩn | Phần tử đang focus sẽ ẩn theo điều kiện | 1. Làm điều kiện khiến phần tử ẩn | Focus chuyển sang phần tử hợp lý; không còn bàn phím mồ côi | P1 | Mọi | Tay, Widget | Liên quan IKB-0605 |
| IFC-0402 | Mục đang focus bị xoá khỏi danh sách | Danh sách từ 3 mục; một mục đang focus | 1. Xoá mục ở giữa khi nó đang focus 2. Xoá mục cuối khi nó đang focus | Focus sang mục kế; mục cuối thì sang mục trước | P2 | Mọi | Tay | |
| IFC-0403 | Phần tử đang focus bị vô hiệu | Ô / nút đang focus | 1. Làm điều kiện khiến nó vô hiệu (vd. đang gửi) | Không gõ / bấm được nữa; focus hợp lý | P2 | Mọi | Tay | |
| IFC-0404 | Dữ liệu tải lại khi đang focus | Ô đang focus trong danh sách / biểu mẫu | 1. Để dữ liệu làm mới (kéo làm mới, đồng bộ) | Ô giữ focus, chữ đang gõ và vị trí con trỏ còn nguyên | P1 | Mọi | Tay | Liên quan DST |

## 05. Mất focus, bỏ focus

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IFC-0501 | Rời ô thì kiểm dữ liệu (nếu thiết kế) | Ô có kiểm dữ liệu khi rời ô | 1. Gõ giá trị sai 2. Chuyển sang ô khác | Lỗi hiện khi rời ô, không hiện từ ký tự đầu | P2 | Mọi | Tay, Widget | Liên quan DVL |
| IFC-0502 | Bỏ focus khi chạm ra ngoài | Ô đang focus | 1. Chạm vùng trống | Ô mất focus, bàn phím ẩn; trừ các ngoại lệ ở cụm 12 của IKB | P2 | Mọi | Tay | Liên quan IKB-0203 |
| IFC-0503 | Xuống nền rồi quay lại khi đang gõ | Ô đang focus, đã gõ vài chữ | 1. Đưa app xuống nền 2. Quay lại | Không có bàn phím mà không ô nào focus; chữ đã gõ còn | P1 | Android, iOS | Tay-máy thật | Liên quan IKB-0701, RLC |
| IFC-0504 | Web: cửa sổ mất focus rồi lấy lại | Web, ô đang focus | 1. Chuyển sang tab / cửa sổ khác 2. Quay lại | Ô vẫn focus, con trỏ ở chỗ cũ | P3 | Web | Tay | |
