# Đồng bộ, offline (Sync)

[English](../../../../testcase/catalog/data/sync.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DSY · Liên quan: DCF (xung đột), DDU (trùng), RNW (mất mạng), DCH (cache), DIT (nhất quán)
Kiểm dữ liệu giữa máy và máy chủ, giữa các thiết bị: thao tác lúc mất mạng được giữ và gửi lại, không trùng, các máy / web thấy cùng dữ liệu.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Thao tác lúc mất mạng |
| 02 | Gửi lại khi có mạng |
| 03 | Đồng bộ giữa thiết bị, web |

## 01. Thao tác lúc mất mạng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DSY-0101 | Thao tác offline được giữ | App hỗ trợ offline, tắt mạng | 1. Thực hiện thao tác | Thao tác được xếp hàng, giao diện báo "chờ gửi" (đúng thiết kế) | P1 | Mọi | Tay | |
| DSY-0102 | Thao tác offline còn sau khi tắt app | Có thao tác chờ gửi | 1. Tắt hẳn app 2. Mở lại | Hàng chờ còn | P1 | Mọi | Tay | |
| DSY-0103 | App không hỗ trợ offline báo rõ | App không hỗ trợ offline, tắt mạng | 1. Thử gửi | Báo mất mạng, không mất dữ liệu đang nhập | P1 | Mọi | Tay | Liên quan RNW |
| DSY-0104 | Hàng chờ đầy | Hàng chờ có giới hạn | 1. Tạo quá giới hạn thao tác offline | Báo đầy, không mất thao tác cũ | P3 | Mọi | Tay | |

## 02. Gửi lại khi có mạng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DSY-0201 | Có mạng thì tự gửi | Có thao tác chờ gửi | 1. Bật mạng | Tự gửi; giao diện hết "chờ gửi" | P1 | Mọi | Tay | |
| DSY-0202 | Gửi lại không tạo trùng | Mạng chập chờn khi gửi | 1. Gửi khi mạng chập chờn | Máy chủ chỉ có một bản ghi cho mỗi thao tác | P0 | Mọi | Tay | Liên quan DDU |
| DSY-0203 | Gửi đúng thứ tự | Nhiều thao tác chờ (tạo rồi sửa) | 1. Bật mạng | Thực hiện đúng thứ tự, kết quả cuối đúng | P1 | Mọi | Tay | |
| DSY-0204 | Máy chủ từ chối thao tác chờ | Thao tác hết hợp lệ khi gửi (bản ghi đã bị xoá) | 1. Bật mạng | Báo cho người dùng thao tác nào không gửi được, vì sao | P2 | Mọi | Tay | Liên quan DCF |
| DSY-0205 | Không gửi lặp mãi khi lỗi | Máy chủ lỗi kéo dài | 1. Để app chạy | Gửi lại với khoảng cách giãn dần, không dội máy chủ, không hao pin | P2 | Mọi | Công cụ | Liên quan PNW |

## 03. Đồng bộ giữa thiết bị, web

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DSY-0301 | Sửa trên máy này, máy kia thấy | Đăng nhập cùng tài khoản trên hai máy / web | 1. Sửa / xoá trên máy A 2. Xem trên máy B | B thấy thay đổi (ngay nếu thời gian thực, hoặc sau khi làm mới) | P1 | Mọi | Tay | |
| DSY-0302 | Trạng thái cá nhân đồng bộ | Đã đọc, đã thích, đã lưu trên máy A | 1. Xem trên máy B | Cùng trạng thái | P2 | Mọi | Tay | |
| DSY-0303 | Đồng bộ ra lịch, danh bạ của máy | Tính năng thêm vào lịch / danh bạ | 1. Thêm, sửa, xoá | Lịch / danh bạ máy cập nhật đúng, không tạo mục trùng | P2 | Android, iOS | Tay-máy thật | |
| DSY-0304 | Thời gian thực mất kết nối rồi nối lại | Màn thời gian thực (chat, bình luận) | 1. Tắt mạng 2. Có người khác gửi 3. Bật mạng | Thấy đủ nội dung bỏ lỡ, không trùng | P1 | Mọi | Tay | Liên quan RNW |
