# Không có dữ liệu (Empty state)

[English](../../../../testcase/catalog/ui/empty_state.md) · *Tiếng Việt*

Khía cạnh: Giao diện (U) · Mã: UEM · Liên quan: DNL-03 (danh sách rỗng), UER (lỗi), ULD (đang tải), FSE (tìm kiếm), FDL (xoá)
Kiểm màn khi không có dữ liệu: có giải thích và việc nên làm tiếp, khác với màn lỗi và màn đang tải.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Chưa có dữ liệu |
| 02 | Không có kết quả tìm, lọc |
| 03 | Trống sau khi thay đổi |

## 01. Chưa có dữ liệu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UEM-0101 | Danh sách trống có giải thích | Tài khoản chưa có dữ liệu | 1. Mở danh sách | Hình / chữ giải thích vì sao trống, đúng thiết kế; không màn trắng | P1 | Mọi | Tay, Widget | |
| UEM-0102 | Có việc nên làm tiếp | Tài khoản chưa có dữ liệu | 1. Xem trạng thái trống | Có nút / gợi ý hành động (Tạo mới, Khám phá) nếu thiết kế có | P2 | Mọi | Tay | |
| UEM-0103 | Trống khác lỗi | Danh sách trống (máy chủ trả 0 mục) | 1. Mở danh sách | Không hiện "Thử lại" / thông báo lỗi khi chỉ là chưa có dữ liệu | P1 | Mọi | Tay | |
| UEM-0104 | Trống không hiện trước khi tải xong | Mạng chậm | 1. Mở danh sách | Hiện đang tải trước; chỉ hiện trống sau khi tải xong và thật sự rỗng | P1 | Mọi | Tay | Liên quan ULD |
| UEM-0105 | Khách / chưa đăng nhập thấy trống đúng nghĩa | Chưa đăng nhập | 1. Mở màn cá nhân (đã chặn, đã lưu) | Mời đăng nhập, không nói "Bạn chưa có…" gây hiểu nhầm (đúng thiết kế) | P2 | Mọi | Tay | |

## 02. Không có kết quả tìm, lọc

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UEM-0201 | Tìm không thấy | Từ khoá không có kết quả | 1. Tìm | Nói rõ không tìm thấy, kèm từ khoá; gợi ý sửa từ khoá (đúng thiết kế) | P1 | Mọi | Tay | Liên quan FSE |
| UEM-0202 | Lọc không còn mục | Bộ lọc không có kết quả | 1. Lọc | Nói rõ, có nút bỏ lọc | P2 | Mọi | Tay | Liên quan FFL |

## 03. Trống sau khi thay đổi

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UEM-0301 | Xoá mục cuối cùng | Danh sách còn một mục | 1. Xoá | Chuyển sang trạng thái trống ngay | P2 | Mọi | Tay | Liên quan FDL |
| UEM-0302 | Có dữ liệu mới thì hết trống | Đang ở trạng thái trống | 1. Tạo mục mới (ở màn này / nơi khác) 2. Quay lại / làm mới | Hiện mục mới, hết trạng thái trống | P2 | Mọi | Tay | |
| UEM-0303 | Tab trống trong màn nhiều tab | Một tab không có dữ liệu | 1. Mở tab đó | Trạng thái trống riêng của tab, tab khác vẫn đúng | P3 | Mọi | Tay | |
