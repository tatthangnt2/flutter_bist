# Thông báo đẩy (Push notification)

[English](../../../../testcase/catalog/function/push_notification.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FPU · Liên quan: RLC-04 (sự kiện khi app ở nền), INV-04 (mở từ thông báo), SOP (quyền thông báo), UIC-0405 (huy hiệu), CDV (máy hãng tắt app nền)
Kiểm nhận và mở thông báo đẩy: theo trạng thái app (trước, nền, đã tắt), nội dung, mở đúng màn, huy hiệu, bật / tắt, đăng xuất, nhiều máy.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Thông báo đẩy cần máy thật (iOS Simulator nhận được thông báo giả lập, không thay cho máy thật).

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Nhận theo trạng thái app |
| 02 | Nội dung, mở đúng màn |
| 03 | Huy hiệu, bật / tắt, tài khoản |
| 04 | Khi nào báo, khi nào không |

## 01. Nhận theo trạng thái app

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FPU-0101 | App đang mở (trước) | App ở màn bất kỳ | 1. Gây sự kiện tạo thông báo | Đúng thiết kế: thông báo trong app / banner hệ thống; không trùng | P1 | Android, iOS, Web | Tay-máy thật | Firebase Cloud Messaging |
| FPU-0102 | App ở nền | App ở nền | 1. Gây sự kiện | Thông báo hệ thống hiện | P0 | Android, iOS, Web | Tay-máy thật | |
| FPU-0103 | App đã tắt hẳn | App đã bị vuốt tắt khỏi đa nhiệm / máy vừa khởi động lại | 1. Gây sự kiện | Thông báo hiện; riêng app bị Buộc dừng trong Cài đặt Android thì không nhận tới khi mở lại | P0 | Android, iOS | Tay-máy thật | Liên quan RCR-0104 |
| FPU-0104 | Máy hãng tuỳ biến tiết kiệm pin | Xiaomi, Oppo… chế độ mặc định | 1. Để app ở nền lâu 2. Gây sự kiện | Thông báo tới (hoặc app hướng dẫn bật quyền chạy nền) | P2 | Android | Tay-máy thật | Liên quan CDV |
| FPU-0105 | Web: tab đóng, trình duyệt mở | Web đã cấp quyền thông báo | 1. Đóng tab 2. Gây sự kiện | Thông báo hiện (đúng thiết kế) | P2 | Web | Tay | |

## 02. Nội dung, mở đúng màn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FPU-0201 | Nội dung đúng | Thông báo có tên người, nội dung | 1. Đọc | Đúng nội dung; tên hiển thị theo người nhận (tên gợi nhớ) | P1 | Mọi | Tay-máy thật | |
| FPU-0202 | Nội dung đúng ngôn ngữ người nhận | Người nhận dùng ngôn ngữ khác người gửi | 1. Đọc | Đúng ngôn ngữ người nhận | P2 | Mọi | Tay-máy thật | Liên quan CLC |
| FPU-0203 | Không lộ nội dung nhạy cảm | Tin mã hoá / nội dung riêng tư | 1. Xem thông báo trên màn khoá | Không hiện nội dung nhạy cảm (đúng thiết kế) | P1 | Android, iOS | Tay-máy thật | Liên quan SSD |
| FPU-0204 | Chạm mở đúng màn | Thông báo | 1. Chạm khi app trước / nền / tắt | Mở đúng màn, đúng dữ liệu; Back hợp lý | P0 | Mọi | Tay-máy thật | |
| FPU-0205 | Hành động trên thông báo | Thông báo có nút (trả lời, đánh dấu đã đọc) | 1. Bấm nút trên thông báo | Hành động chạy đúng, không cần mở app (đúng thiết kế) | P2 | Android, iOS | Tay-máy thật | |
| FPU-0206 | Gom nhóm thông báo | Nhiều thông báo cùng nguồn | 1. Gây nhiều thông báo | Gom nhóm đúng; không spam | P3 | Android, iOS | Tay-máy thật | |

## 03. Huy hiệu, bật / tắt, tài khoản

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FPU-0301 | Huy hiệu biểu tượng app | Có thông báo chưa đọc | 1. Xem biểu tượng app 2. Đọc hết | Số / chấm theo cài đặt; mất khi đã đọc | P2 | Android, iOS | Tay-máy thật | |
| FPU-0302 | Tắt thông báo trong app | Cài đặt thông báo của app | 1. Tắt một loại 2. Gây sự kiện loại đó | Không nhận; loại khác vẫn nhận | P1 | Mọi | Tay-máy thật | Liên quan FST |
| FPU-0303 | Tắt quyền thông báo hệ thống | Tắt trong cài đặt máy | 1. Gây sự kiện 2. Bật lại quyền | Không nhận; bật lại thì nhận | P1 | Android, iOS | Tay-máy thật | Liên quan SOP |
| FPU-0304 | Không nhận sau khi đăng xuất | Đã đăng xuất | 1. Gây sự kiện cho tài khoản cũ | Máy không nhận | P0 | Mọi | Tay-máy thật | Liên quan SSS |
| FPU-0305 | Nhiều máy, đổi tài khoản | Tài khoản đăng nhập hai máy; máy đổi tài khoản | 1. Gây sự kiện | Tới đúng máy đang đăng nhập đúng tài khoản | P1 | Mọi | Tay-máy thật | Liên quan RRP-0301 |
| FPU-0306 | Không nhận thông báo cho hành động của chính mình | Tự làm hành động | 1. Thực hiện | Không nhận thông báo về chính mình (đúng thiết kế) | P2 | Mọi | Tay | |

## 04. Khi nào báo, khi nào không

**Quy tắc chung:** mỗi sự kiện liên quan tới người dùng được báo đúng một lần.

**Ngoại lệ, không báo:** hành động của chính mình (FPU-0306); đang xem đúng nội dung đó; đã tắt thông báo (FPU-0302).

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FPU-0401 | Đang xem đúng cuộc trò chuyện thì không báo | Đang mở cuộc trò chuyện A | 1. Nhận tin mới của A | Tin hiện trong màn; không hiện thêm thông báo, số chưa đọc không tăng | P1 | Mọi | Tay | Ngoại lệ |
| FPU-0402 | Đang xem cuộc trò chuyện khác thì vẫn báo | Đang mở cuộc trò chuyện A | 1. Nhận tin mới của B | Có thông báo của B; chạm vào thì mở B | P1 | Mọi | Tay | Giáp ngoại lệ |
| FPU-0403 | Để app ở nền tại đúng cuộc trò chuyện thì vẫn báo | Đang mở cuộc trò chuyện A | 1. Đưa app xuống nền hoặc khoá máy 2. Nhận tin mới của A | Có thông báo hệ thống | P1 | Android, iOS | Tay-máy thật | Giáp ngoại lệ |
| FPU-0404 | Một sự kiện khớp nhiều lý do chỉ báo một lần | Người nhận vừa theo dõi tác giả vừa được gắn thẻ | 1. Tác giả đăng bài có gắn thẻ | Một thông báo duy nhất, nêu lý do liên quan nhất | P1 | Mọi | Tay | Quy tắc chung |
| FPU-0405 | Đã tắt thông báo nhóm mà được nhắc tên | Đã tắt thông báo nhóm; dự án đã ghi có báo khi được nhắc tên hay không | 1. Người khác nhắc tên mình trong nhóm | Đúng lựa chọn dự án đã ghi; dự án chưa ghi thì kết quả là "chưa kiểm" | P1 | Mọi | Tay | Giáp ngoại lệ; liên quan FPU-0302 |
| FPU-0406 | Sửa nội dung chỉ báo cho người mới được thêm | Bài đã gắn thẻ A | 1. Sửa bài, gắn thêm B | B nhận thông báo; A không nhận lại | P1 | Mọi | Tay | Lặp, chậm, lỗi |
| FPU-0407 | Nội dung đã thu hồi thì thông báo cũ cũng hết | Đã nhận thông báo gắn thẻ hoặc tin nhắn | 1. Người gửi gỡ thẻ hoặc xoá nội dung 2. Mở danh sách thông báo | Thông báo đó không còn; lỡ chạm vào thông báo cũ thì báo nội dung không còn, không lỗi | P2 | Mọi | Tay | Lặp, chậm, lỗi; liên quan INV-0404 |
| FPU-0408 | Đã đọc trên máy khác | Hai máy cùng tài khoản đều nhận thông báo | 1. Đọc trên máy A 2. Xem máy B | Số chưa đọc ở máy B giảm theo | P2 | Mọi | Tay-máy thật | Mọi biến thể; liên quan DSY-0302 |
