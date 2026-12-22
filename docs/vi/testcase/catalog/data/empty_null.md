# Rỗng, null, khoảng trắng (Empty, null)

[English](../../../../testcase/catalog/data/empty_null.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DNL · Liên quan: DVL (hợp lệ), UTX-0301 (chữ rỗng), UEM (trống), RER (dữ liệu lạ)
Kiểm giá trị rỗng ở đầu vào (ô trống, chỉ khoảng trắng) và ở dữ liệu trả về (trường thiếu, null, danh sách rỗng).

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Ô nhập rỗng, chỉ khoảng trắng |
| 02 | Dữ liệu trả về thiếu, null |
| 03 | Danh sách, đối tượng rỗng |

## 01. Ô nhập rỗng, chỉ khoảng trắng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DNL-0101 | Trường bắt buộc để trống | Biểu mẫu có trường bắt buộc | 1. Để trống 2. Gửi | Báo trường bắt buộc; không gửi | P0 | Mọi | Tay, BIST | |
| DNL-0102 | Trường bắt buộc chỉ có khoảng trắng | Biểu mẫu có trường bắt buộc | 1. Nhập toàn khoảng trắng 2. Gửi | Coi như trống, báo bắt buộc | P1 | Mọi | Tay, BIST | |
| DNL-0103 | Chỉ có xuống dòng, ký tự vô hình | Ô nhiều dòng / ô chữ | 1. Nhập chỉ xuống dòng / ký tự vô hình 2. Gửi | Coi như trống (đúng thiết kế); không tạo bản ghi rỗng | P2 | Mọi | Tay | Big List of Naughty Strings; liên quan DUC |
| DNL-0104 | Trường không bắt buộc để trống | Trường không bắt buộc | 1. Để trống 2. Gửi 3. Đọc lại | Lưu được; hiện trống / "Chưa có", không hiện "null" | P1 | Mọi | Tay | Liên quan UTX-0301 |
| DNL-0105 | Xoá hết giá trị đã có | Bản ghi đã có giá trị ở trường không bắt buộc | 1. Sửa, xoá hết trường 2. Lưu | Giá trị được xoá thật (không giữ giá trị cũ) | P1 | Mọi | Tay | Liên quan FUP |
| DNL-0106 | Nút gửi khi biểu mẫu trống | Biểu mẫu trống; thiết kế để nút gửi luôn bấm được | 1. Quan sát / bấm nút gửi | Nút bấm được; bấm thì báo thiếu ở đúng ô, không gửi | P2 | Mọi | Tay | Liên quan UST-0203 |

## 02. Dữ liệu trả về thiếu, null

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DNL-0201 | Trường không bắt buộc bị null | Bản ghi trên máy chủ thiếu trường (ảnh, mô tả) | 1. Mở danh sách, chi tiết | App không lỗi; hiện mặc định / ẩn, đúng thiết kế | P1 | Mọi | Tay | Liên quan RER |
| DNL-0202 | Bản ghi cũ thiếu trường mới | Dữ liệu tạo trước khi có trường mới | 1. Mở bản ghi cũ | Hiện được; trường mới dùng giá trị mặc định | P1 | Mọi | Tay | Liên quan CAV |
| DNL-0203 | Số null khác số 0 | Trường số có thể chưa có giá trị | 1. Xem bản ghi chưa có số | Hiện "Chưa có" / "—", không hiện "0" sai nghĩa (đúng thiết kế) | P2 | Mọi | Tay | |
| DNL-0204 | Người dùng liên quan đã bị xoá | Bản ghi tham chiếu người dùng / đối tượng đã xoá | 1. Mở bản ghi | Hiện "Tài khoản đã xoá" / mặc định, không lỗi | P2 | Mọi | Tay | Liên quan DIT |

## 03. Danh sách, đối tượng rỗng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DNL-0301 | Danh sách rỗng | Tài khoản chưa có dữ liệu | 1. Mở danh sách | Hiện trạng thái trống (UEM), không lỗi | P1 | Mọi | Tay | Liên quan UEM |
| DNL-0302 | Danh sách con rỗng trong chi tiết | Bản ghi không có mục con (không bình luận, không ảnh) | 1. Mở chi tiết | Khối con ẩn hoặc hiện trống, đúng thiết kế; dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm" | P2 | Mọi | Tay | |
| DNL-0303 | Tìm kiếm, lọc ra rỗng | Từ khoá / bộ lọc không có kết quả | 1. Tìm / lọc | Thông báo không có kết quả (UEM), không lỗi | P1 | Mọi | Tay | Liên quan FSE |
| DNL-0304 | Tệp rỗng | Tải lên / nhập tệp 0 byte | 1. Chọn tệp rỗng | Báo lỗi rõ, không tạo bản ghi hỏng | P2 | Mọi | Tay | Liên quan DMD, DIE |
