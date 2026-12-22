# Phiên âm thanh, video (Audio, media session)

[English](../../../../testcase/catalog/reliability/audio_media_session.md) · *Tiếng Việt*

Khía cạnh: Ổn định và phục hồi (R) · Mã: RAU · Liên quan: RLC (xuống nền, khoá máy), RIR (cuộc gọi, tai nghe), IHW-0201 (nút âm lượng), IRP-0402 (phát / dừng nhanh)
Kiểm phát âm thanh, video trong mọi hoàn cảnh: phát nền, màn khoá, app khác phát, tai nghe, im lặng, rời màn, đồng bộ trạng thái phát giữa các màn.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Phát nền, màn khoá |
| 02 | Tranh chấp âm thanh |
| 03 | Bật / tắt, rời màn, đồng bộ |
| 04 | Rời màn, đổi nội dung khi đang phát: dừng hay phát tiếp |

## 01. Phát nền, màn khoá

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RAU-0101 | Xuống nền khi đang phát | Đang phát video, bản nghe thử hoặc âm thanh | 1. Xuống nền | Video, bản nghe thử dừng; âm thanh được phép nghe nền thì theo RAU-0402 | P1 | Android, iOS | Tay-máy thật | |
| RAU-0102 | Điều khiển trên màn khoá, trung tâm điều khiển | Phát nền | 1. Khoá máy 2. Dùng nút phát / dừng / tua trên màn khoá | Hoạt động đúng; tên, ảnh bài hiện đúng | P2 | Android, iOS | Tay-máy thật | |
| RAU-0103 | Phát lâu ở nền | Phát danh sách dài ở nền | 1. Để phát ít nhất 1 giờ | Không dừng bất thường, không hao pin bất thường | P3 | Android, iOS | Tay-máy thật | Liên quan PBT |

## 02. Tranh chấp âm thanh

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RAU-0201 | App khác phát nhạc | App đang phát | 1. Mở app nhạc khác, phát | App tạm dừng (đúng chuẩn); quay lại tiếp tục đúng thiết kế | P2 | Android, iOS | Tay-máy thật | |
| RAU-0202 | Mở app khi app khác đang phát | App nhạc khác đang phát | 1. Mở app, vào màn có âm thanh | Đúng thiết kế (dừng nhạc kia / trộn / hạ nhỏ) | P2 | Android, iOS | Tay-máy thật | |
| RAU-0204 | Chế độ im lặng (iOS) | Gạt im lặng | 1. Phát video / âm thanh / âm báo | Đúng thiết kế (media vẫn phát, âm báo tắt) | P2 | iOS | Tay-máy thật | Liên quan IHW |

## 03. Bật / tắt, rời màn, đồng bộ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RAU-0301 | Tắt âm thanh trong app thì im hẳn | Cài đặt tắt âm thanh nền / hiệu ứng | 1. Tắt toàn bộ 2. Dùng các màn | Không còn tiếng nào | P1 | Mọi | Tay | |
| RAU-0302 | Rời màn đang phát | Đang phát ở một màn | 1. Rời màn | Dừng phát; âm thanh dài và cuộc gọi thì theo RAU-0401, RAU-0403; không phát hai luồng chồng | P1 | Mọi | Tay | Liên quan IRP-0402 |
| RAU-0303 | Trạng thái phát đồng bộ giữa các màn | Phát ở danh sách, mở chi tiết | 1. Quan sát nút phát, tiến trình | Cùng trạng thái, cùng vị trí ở mọi màn | P1 | Mọi | Tay | |
| RAU-0304 | Đổ chuông, âm báo đúng | Cuộc gọi đến, tin nhắn đến | 1. Nhận | Có chuông / âm báo theo cài đặt; không bị tắt sai | P1 | Android, iOS | Tay-máy thật | |
| RAU-0305 | Web: trình duyệt chặn tự phát | Web, chưa tương tác với trang | 1. Mở màn tự phát âm thanh | Không lỗi; có nút để người dùng bấm phát | P2 | Web | Tay | Liên quan CBR |

## 04. Rời màn, đổi nội dung khi đang phát: dừng hay phát tiếp

**Quy tắc chung:** rời màn, đưa app xuống nền hoặc phát nội dung khác thì thứ đang phát dừng.

**Ngoại lệ, phát tiếp:** nhạc, bài nói, âm thanh dài mà sản phẩm cho nghe nền; cuộc gọi; video đang ở cửa sổ nhỏ.

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RAU-0401 | Âm thanh dài phát tiếp khi rời màn | App cho nghe nền, đang phát nhạc hoặc bài nói | 1. Sang màn khác trong app | Phát tiếp không ngắt; có thanh phát nhỏ để dừng và quay lại | P1 | Mọi | Tay | Ngoại lệ; liên quan RAU-0302 |
| RAU-0402 | Âm thanh dài phát tiếp khi xuống nền, khoá máy | App cho nghe nền, đang phát nhạc hoặc bài nói | 1. Xuống nền 2. Khoá máy | Phát tiếp; điều khiển được từ màn khoá | P1 | Android, iOS | Tay-máy thật | Ngoại lệ; liên quan RAU-0101, RAU-0102 |
| RAU-0403 | Cuộc gọi không ngắt khi rời màn gọi | Đang gọi thoại hoặc gọi video | 1. Sang màn khác trong app 2. Xuống nền 3. Quay lại | Cuộc gọi tiếp tục; luôn có lối quay lại màn gọi | P0 | Mọi | Tay-máy thật | Ngoại lệ |
| RAU-0404 | Phát mục khác thì mục đang phát dừng | Nhiều tin thoại hoặc bản nghe thử trong một danh sách | 1. Phát mục A 2. Phát mục B | A dừng, nút của A về trạng thái chưa phát; chỉ nghe thấy B | P1 | Mọi | Tay | Quy tắc chung; liên quan IRP-0402 |
| RAU-0405 | Rời màn khi nội dung còn đang tải | Mạng chậm, vừa bấm phát | 1. Rời màn trước khi có tiếng 2. Chờ tải xong | Không tự phát ra tiếng sau khi đã rời màn | P1 | Mọi | Tay | Lặp, chậm, lỗi; liên quan IRP-0305 |
| RAU-0406 | Người dùng đã tạm dừng thì không tự phát lại | Đã bấm tạm dừng | 1. Xuống nền rồi quay lại 2. Nhận rồi kết thúc một cuộc gọi | Vẫn tạm dừng, đúng vị trí cũ | P2 | Android, iOS | Tay-máy thật | Giáp ngoại lệ; liên quan RIR-0101 |
| RAU-0407 | Mở menu, sheet trên màn đang phát thì không dừng | Đang phát ở một màn | 1. Mở menu hoặc sheet của chính màn đó 2. Đóng | Vẫn phát liên tục | P2 | Mọi | Tay | Giáp ngoại lệ; liên quan ISG-0301 |
| RAU-0408 | Video trong danh sách dừng khi cuộn khỏi màn | Danh sách bài có video đang phát | 1. Cuộn cho video khuất hẳn | Video và tiếng dừng | P1 | Mọi | Tay | Mọi biến thể |
