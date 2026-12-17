# Phiên âm thanh, video (Audio, media session)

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

## 01. Phát nền, màn khoá

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RAU-0101 | Xuống nền khi đang phát | Đang phát âm thanh | 1. Xuống nền | Tiếp tục (âm thanh thiết kế phát nền) hoặc dừng (video), đúng thiết kế | P1 | Android, iOS | Tay-máy thật | |
| RAU-0102 | Điều khiển trên màn khoá, trung tâm điều khiển | Phát nền | 1. Khoá máy 2. Dùng nút phát / dừng / tua trên màn khoá | Hoạt động đúng; tên, ảnh bài hiện đúng | P2 | Android, iOS | Tay-máy thật | |
| RAU-0103 | Phát qua đêm / lâu | Phát danh sách dài ở nền | 1. Để phát 1 giờ | Không dừng bất thường, không hao pin bất thường | P3 | Android, iOS | Tay-máy thật | Liên quan PBT |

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
| RAU-0302 | Rời màn đang phát | Đang phát ở một màn | 1. Rời màn | Dừng, hoặc tiếp ở thanh phát nhỏ, đúng thiết kế; không phát hai luồng chồng | P1 | Mọi | Tay | Liên quan IRP-0402 |
| RAU-0303 | Trạng thái phát đồng bộ giữa các màn | Phát ở danh sách, mở chi tiết | 1. Quan sát nút phát, tiến trình | Cùng trạng thái, cùng vị trí ở mọi màn | P1 | Mọi | Tay | |
| RAU-0304 | Đổ chuông, âm báo đúng | Cuộc gọi đến, tin nhắn đến | 1. Nhận | Có chuông / âm báo theo cài đặt; không bị tắt sai | P1 | Android, iOS | Tay-máy thật | |
| RAU-0305 | Web: trình duyệt chặn tự phát | Web, chưa tương tác với trang | 1. Mở màn tự phát âm thanh | Không lỗi; có nút để người dùng bấm phát | P2 | Web | Tay | Liên quan CBR |
