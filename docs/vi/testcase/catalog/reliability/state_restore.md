# Khôi phục trạng thái (State restore)

[English](../../../../testcase/catalog/reliability/state_restore.md) · *Tiếng Việt*

Khía cạnh: Ổn định và phục hồi (R) · Mã: RRS · Liên quan: RLC (vòng đời), INU-0503 (thu hồi khi ở giao diện gốc), ISC-04 (vị trí cuộn), INV-0503 (tải lại trang web)
Kiểm app khôi phục trạng thái khi bị hệ điều hành thu hồi ở nền, khi đổi cấu hình (xoay, ngôn ngữ, chế độ tối), khi tải lại trang web, khi mở lại app.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Cách gây thu hồi: Android chạy `adb shell am kill <mã app>` khi app ở nền, hoặc mở nhiều app nặng. "Không giữ hoạt động" (Don't keep activities) trong tuỳ chọn nhà phát triển chỉ huỷ màn, không tắt tiến trình; dùng để kiểm thêm.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Hệ điều hành thu hồi app |
| 02 | Đổi cấu hình |
| 03 | Mở lại app, tải lại trang |

## 01. Hệ điều hành thu hồi app

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RRS-0101 | Thu hồi khi ở màn sâu | Đang ở màn con sâu | 1. Xuống nền, gây thu hồi 2. Quay lại | Về đúng màn, Back đúng thứ tự | P1 | Android | Tay-máy thật | Android – Saved state |
| RRS-0102 | Thu hồi khi đang nhập | Đang nhập biểu mẫu | 1. Xuống nền, gây thu hồi 2. Quay lại | Dữ liệu đang nhập còn (đúng thiết kế) | P1 | Android | Tay-máy thật | |
| RRS-0103 | Thu hồi khi có tác vụ dở | Đang tải lên / gửi | 1. Xuống nền, gây thu hồi 2. Quay lại | Tác vụ tiếp tục / báo kết quả, không mất, không trùng | P2 | Android | Tay-máy thật | Liên quan RCN |
| RRS-0104 | iOS kết thúc app ở nền | App ở nền lâu, máy nhiều app | 1. Quay lại | Mở lại về đúng màn đang xem; dữ liệu đã lưu còn | P2 | iOS | Tay-máy thật | Liên quan RLC-0102 |

## 02. Đổi cấu hình

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RRS-0201 | Xoay màn khi đang nhập / có dialog | Đang nhập, dialog mở | 1. Xoay | Dữ liệu, dialog, vị trí cuộn giữ nguyên | P1 | Android, iOS | Tay | Liên quan COR |
| RRS-0202 | Đổi ngôn ngữ máy khi app đang chạy | App ở nền | 1. Đổi ngôn ngữ máy 2. Quay lại | Không crash; dữ liệu còn; chữ đổi đúng thiết kế | P2 | Android, iOS | Tay | Liên quan CLC |
| RRS-0203 | Đổi chế độ tối, cỡ chữ khi app đang chạy | App ở nền | 1. Đổi 2. Quay lại | Giao diện theo chế độ / cỡ chữ mới, không cần mở lại app; dữ liệu đang nhập còn | P2 | Android, iOS | Tay | |
| RRS-0204 | Đổi cỡ cửa sổ / gập máy | Máy tính bảng, máy gập | 1. Đổi cỡ / gập mở | Bố cục theo cỡ mới; dữ liệu và trạng thái đang làm giữ nguyên | P2 | Android, iOS | Tay-máy thật | |

## 03. Mở lại app, tải lại trang

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RRS-0301 | Mở lại app sau khi tắt | Đang ở màn con thì tắt hẳn app | 1. Mở lại | Về màn bắt đầu của app, không khôi phục màn cũ | P2 | Mọi | Tay | |
| RRS-0302 | Web: tải lại trang khi có dữ liệu chưa lưu | Web, đang nhập | 1. Tải lại trang | Có dữ liệu chưa lưu thì trình duyệt hỏi trước khi tải lại | P2 | Web | Tay | Liên quan INV-0503 |
| RRS-0303 | Trạng thái phát được khôi phục | Đang nghe dở | 1. Tắt app 2. Mở lại | Nhớ vị trí nghe (đúng thiết kế) | P3 | Mọi | Tay | Liên quan RAU |
