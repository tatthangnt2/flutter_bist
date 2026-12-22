# Lưu, đọc lại (Storage)

[English](../../../../testcase/catalog/data/storage.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DST · Liên quan: DSY (đồng bộ), DCH (cache), SSG (lưu an toàn), RRS (khôi phục trạng thái), CAV (cập nhật app)
Kiểm dữ liệu lưu xong đọc lại đúng: sau khi tắt app, cập nhật app, đăng xuất; bản nháp; rời màn khi chưa lưu.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Lưu và đọc lại |
| 02 | Bản nháp, rời màn khi chưa lưu |
| 03 | Qua tắt app, cập nhật, đăng xuất |

## 01. Lưu và đọc lại

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DST-0101 | Đọc lại đủ mọi trường | Đã lưu bản ghi đủ trường | 1. Mở lại chi tiết, màn sửa | Mọi trường đúng giá trị đã lưu | P0 | Mọi | Tay, BIST | |
| DST-0102 | Lưu ký tự đặc biệt, chữ dài | Dữ liệu có dấu, emoji, xuống dòng, chuỗi dài | 1. Lưu 2. Đọc lại | Giữ nguyên, không mất ký tự, không thêm ký tự lạ | P1 | Mọi | Tay | Liên quan DUC |
| DST-0103 | Cài đặt người dùng được lưu | Đổi cài đặt | 1. Đổi 2. Tắt app, mở lại | Cài đặt còn | P1 | Mọi | Tay | Liên quan FST |
| DST-0104 | Lưu lỗi thì không mất dữ liệu đang nhập | Máy chủ lỗi khi lưu | 1. Lưu | Báo lỗi; dữ liệu đang nhập còn để thử lại | P1 | Mọi | Tay | Liên quan DVL-0305 |

## 02. Bản nháp, rời màn khi chưa lưu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DST-0201 | Rời màn khi chưa lưu | Đang nhập dở | 1. Rời màn (Back, đổi tab, thông báo) | Hỏi / tự lưu nháp, đúng thiết kế; không mất lặng lẽ | P1 | Mọi | Tay | |
| DST-0202 | Mở lại bản nháp đủ dữ liệu | Có bản nháp chữ, ảnh, ghi âm | 1. Mở bản nháp | Đủ chữ, tệp đính kèm, đúng dung lượng / thời lượng | P1 | Mọi | Tay | |
| DST-0203 | Bản nháp không lẫn giữa các bài | Nhiều bản nháp / nhiều ô soạn | 1. Soạn nháp ở hai chỗ | Mỗi chỗ giữ nháp riêng | P2 | Mọi | Tay | |
| DST-0204 | Xoá bản nháp sau khi gửi | Gửi từ bản nháp | 1. Gửi thành công | Bản nháp bị xoá | P2 | Mọi | Tay | |
| DST-0205 | Đã chọn bỏ thì bản nháp không hiện lại | Đang soạn dở, app hỏi khi rời màn | 1. Rời màn 2. Chọn Bỏ 3. Mở lại màn soạn | Màn soạn trống | P2 | Mọi | Tay, Widget | Ngoại lệ; liên quan DST-0201 |

## 03. Qua tắt app, cập nhật, đăng xuất

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DST-0301 | Dữ liệu lưu trên máy còn sau khi tắt hẳn app | Dữ liệu lưu trên máy (offline, cài đặt) | 1. Tắt hẳn app 2. Mở lại | Còn | P1 | Mọi | Tay | |
| DST-0302 | Dữ liệu còn sau khi cập nhật app | Bản cũ có dữ liệu trên máy | 1. Cài đè bản mới 2. Mở | Còn, đọc được | P0 | Android, iOS | Tay-máy thật | Liên quan CAV |
| DST-0303 | Đăng xuất xoá dữ liệu tài khoản | Đã đăng nhập, có dữ liệu trên máy | 1. Đăng xuất 2. Đăng nhập tài khoản khác | Không thấy dữ liệu của tài khoản cũ | P0 | Mọi | Tay | Liên quan SSG, SSD |
| DST-0304 | Xoá dữ liệu app / gỡ cài | Có dữ liệu trên máy | 1. Xoá dữ liệu app (Android) / gỡ và cài lại | App chạy như mới, không lỗi; dữ liệu máy chủ tải lại được | P2 | Android, iOS | Tay-máy thật | |
| DST-0305 | Web: dữ liệu trình duyệt bị xoá | Web, xoá dữ liệu trang / chế độ riêng tư | 1. Mở lại trang | Về trạng thái chưa đăng nhập, không lỗi | P2 | Web | Tay | Liên quan CBR |
