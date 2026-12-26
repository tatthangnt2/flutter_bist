# Màu, giao diện sáng / tối (Color)

[English](../../../../testcase/catalog/ui/color.md) · *Tiếng Việt*

Khía cạnh: Giao diện (U) · Mã: UCO · Liên quan: UAC-04 (tương phản), UST (trạng thái), UIC-0501 (ảnh ở chế độ tối), CSY (cài đặt hệ thống)
Kiểm màu đúng thiết kế, đúng vai trò; chế độ sáng / tối; đổi chế độ khi đang dùng; không chỉ dùng màu.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Màu đúng thiết kế, đúng vai trò |
| 02 | Chế độ sáng, tối |
| 03 | Đổi chế độ khi đang dùng |

## 01. Màu đúng thiết kế, đúng vai trò

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UCO-0101 | Màu đúng bản thiết kế | Có bản thiết kế / bộ màu | 1. So màu nền, chữ, nút, viền | Đúng mã màu thiết kế | P2 | Mọi | Tay, Công cụ | |
| UCO-0102 | Màu đúng vai trò | Thông báo thành công, lỗi, cảnh báo; nút chính, phụ, nguy hiểm | 1. Gây từng loại | Đúng màu vai trò, nhất quán giữa các màn | P2 | Mọi | Tay | Material 3 – Color roles |

## 02. Chế độ sáng, tối

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UCO-0201 | Chế độ tối không còn màu cứng | Bật chế độ tối | 1. Duyệt mọi màn, dialog, sheet, menu | Không còn nền trắng / chữ đen cứng lạc tông; chữ đọc được | P1 | Mọi | Tay | Apple HIG – Dark Mode |
| UCO-0204 | Thành phần gốc của hệ thống theo chế độ | Chế độ tối | 1. Mở bộ chọn ngày, bàn phím, hộp hỏi quyền | Cùng tông với app, không chói | P3 | Android, iOS | Tay | |
| UCO-0205 | Chế độ của app khác chế độ máy | App có tuỳ chọn Sáng / Tối / Theo hệ thống | 1. Chọn từng tuỳ chọn | Áp dụng đúng; "Theo hệ thống" đổi theo máy | P2 | Mọi | Tay | Liên quan FST |
| UCO-0206 | Mã QR, ảnh không bị đổi màu ở chế độ tối | Chế độ tối; màn có mã QR, ảnh chụp | 1. Xem màn 2. Quét mã QR bằng máy khác | Ảnh đúng màu gốc; mã QR nền sáng, quét được | P1 | Mọi | Tay | Ngoại lệ; liên quan UIC-0501 |

## 03. Đổi chế độ khi đang dùng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UCO-0301 | Đổi chế độ máy khi app đang mở | App mở ở chế độ sáng | 1. Đổi máy sang tối (iOS: Trung tâm điều khiển; Android: Cài đặt nhanh) 2. Quay lại app | App đổi ngay, không cần mở lại; không mất dữ liệu đang nhập | P2 | Android, iOS | Tay | Liên quan RRS |
| UCO-0302 | Tự đổi theo giờ trong ngày | Máy đặt chế độ tối tự động | 1. Để qua giờ chuyển | App đổi theo | P3 | Android, iOS | Tay | |
| UCO-0303 | Web theo chế độ của hệ điều hành | Web | 1. Đổi chế độ của hệ điều hành / trình duyệt | Trang đổi theo (đúng thiết kế) | P3 | Web | Tay | |
