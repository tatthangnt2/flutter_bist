# Cache, dữ liệu tạm (Cache)

[English](../../../../testcase/catalog/data/cache.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DCH · Liên quan: ULD-0203 (hiện dữ liệu đã lưu trước), UIC-0205 (ảnh cache), CAV (bản mới), DST (lưu), PSZ (dung lượng)
Kiểm dữ liệu tạm trên máy: hiện nhanh rồi làm mới, không hiện mãi bản cũ, bản web mới triển khai, xoá cache.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Dữ liệu cache và làm mới |
| 02 | Web: bản mới triển khai |
| 03 | Xoá cache, giới hạn |

## 01. Dữ liệu cache và làm mới

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DCH-0101 | Hiện cache rồi cập nhật | Đã mở màn trước đó | 1. Mở lại | Hiện ngay dữ liệu cũ, rồi cập nhật dữ liệu mới (đúng thiết kế) | P2 | Mọi | Tay | |
| DCH-0102 | Không hiện mãi dữ liệu cũ | Dữ liệu đã đổi trên máy chủ | 1. Mở màn / kéo làm mới | Thấy dữ liệu mới; cache không che dữ liệu mới | P1 | Mọi | Tay | |
| DCH-0103 | Cache không lẫn giữa tài khoản | Đăng xuất, đăng nhập tài khoản khác | 1. Mở các màn | Không thấy dữ liệu cache của tài khoản cũ | P0 | Mọi | Tay | Liên quan DST-0303, SSD |
| DCH-0104 | Cache khi mất mạng | Đã có cache, tắt mạng | 1. Mở màn | Hiện cache kèm báo đang offline (đúng thiết kế) | P2 | Mọi | Tay | Liên quan RNW |
| DCH-0105 | Ảnh đổi nhưng cùng đường dẫn | Người dùng đổi ảnh đại diện | 1. Xem ở các màn | Ảnh mới hiện (không kẹt ảnh cũ) | P2 | Mọi | Tay | |

## 02. Web: bản mới triển khai

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DCH-0201 | Tải đúng bản mới sau khi triển khai | Trình duyệt đã mở bản cũ | 1. Triển khai bản mới 2. Tải lại trang | Chạy bản mới (không còn bản cũ trong cache) | P1 | Web | Tay | |
| DCH-0202 | Trang đang mở khi có bản mới | Tab mở bản cũ lâu | 1. Triển khai bản mới 2. Thao tác tiếp trên tab cũ | Báo có bản mới / tự tải lại, không lỗi do lẫn hai bản (như CAV) | P2 | Web | Tay | |

## 03. Xoá cache, giới hạn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DCH-0301 | Xoá cache trong app | Cài đặt có "Xoá bộ nhớ đệm" | 1. Xoá 2. Dùng lại | Dung lượng giảm; app chạy đúng, tải lại dữ liệu | P2 | Mọi | Tay | Liên quan PSZ |
| DCH-0302 | Cache bị xoá từ cài đặt của máy | App đã có cache | 1. Xoá cache của app trong cài đặt máy 2. Mở app | Không lỗi, không mất dữ liệu quan trọng (không phải cache) | P2 | Android | Tay | |
| DCH-0303 | Cache tự dọn khi đầy | Cache có giới hạn dung lượng, đã xem nhiều ảnh, video tới gần giới hạn | 1. Xem thêm ảnh, video 2. Xem dung lượng cache | Dữ liệu cũ bị dọn, dung lượng không vượt giới hạn (đúng thiết kế) | P3 | Mọi | Tay | Liên quan DLG-0302 |
| DCH-0304 | Trang dung lượng đúng nền tảng | Màn quản lý dung lượng | 1. Xem trên web và app | Chỉ hiện tuỳ chọn áp dụng cho nền tảng đó | P3 | Mọi | Tay | |
