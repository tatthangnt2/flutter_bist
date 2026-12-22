# Xem danh sách (List)

[English](../../../../testcase/catalog/function/list.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FLS · Liên quan: FPG (phân trang), FSO (sắp xếp), UEM (trống), ISC-05 (làm mới), SAZ (quyền xem)
Kiểm danh sách: số mục 0 / 1 / nhiều, thứ tự mặc định, thông tin tóm tắt đúng, làm mới, chỉ thấy mục được phép thấy.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Nội dung danh sách |
| 02 | Cập nhật danh sách |
| 03 | Đang chọn nhiều mục |

## 01. Nội dung danh sách

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FLS-0101 | 0, 1, nhiều mục | Tài khoản có 0 / 1 / nhiều mục | 1. Mở danh sách | 0: trạng thái trống; 1 và nhiều: hiện đúng | P1 | Mọi | Tay, BIST | Liên quan UEM |
| FLS-0102 | Thông tin tóm tắt đúng dữ liệu | Danh sách có dữ liệu | 1. So từng cột / dòng với chi tiết | Khớp | P1 | Mọi | Tay, BIST | |
| FLS-0103 | Thứ tự mặc định | Danh sách | 1. Mở | Đúng thứ tự tài liệu (mới nhất trước…) | P1 | Mọi | Tay | Liên quan FSO |
| FLS-0104 | Chỉ thấy mục được phép thấy | Hai tài khoản khác quyền | 1. Mở cùng danh sách | Mỗi tài khoản chỉ thấy mục của mình / được chia sẻ; mục bị chặn, riêng tư không hiện | P0 | Mọi | Tay | Liên quan SAZ |
| FLS-0105 | Nhãn cột, tiêu đề đúng | Danh sách dạng bảng (web quản trị) | 1. Xem | Đúng tài liệu | P2 | Mọi | Tay, BIST | |

## 02. Cập nhật danh sách

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FLS-0203 | Cập nhật thời gian thực (nếu có) | Danh sách thời gian thực | 1. Có thay đổi từ người khác | Cập nhật không cần làm mới, không nhảy vị trí đang xem (như ISC-0404) | P2 | Mọi | Tay | |

## 03. Đang chọn nhiều mục

**Quy tắc chung:** các mục đã chọn giữ nguyên khi người dùng cuộn, tải thêm, làm mới.

**Ngoại lệ, bỏ chọn:** hành động đã xong; người dùng thoát chế độ chọn; mục không còn tồn tại.

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FLS-0301 | Cuộn, tải thêm, làm mới giữ các mục đã chọn | Đã chọn vài mục | 1. Cuộn và tải thêm 2. Kéo làm mới | Các mục đã chọn còn được chọn, số đếm không đổi | P1 | Mọi | Tay | Quy tắc chung; liên quan UST-0402 |
| FLS-0302 | Lọc, tìm khi đang chọn nhiều | Đã chọn vài mục | 1. Lọc để một số mục đã chọn bị khuất 2. Chạy hành động hàng loạt | Số mục nêu ở bước xác nhận bằng đúng số mục bị xử lý; không xử lý mục khuất mà không báo | P1 | Mọi | Tay | Giáp ngoại lệ |
| FLS-0303 | "Chọn tất cả" nói rõ phạm vi | Danh sách dài hơn số mục đã tải | 1. Bấm "Chọn tất cả" | Biết rõ là mọi mục hay chỉ các mục đã tải; hành động áp đúng phạm vi đó | P1 | Mọi | Tay | Mọi biến thể |
| FLS-0304 | Hành động xong thì thoát chế độ chọn | Đã chọn vài mục | 1. Chạy hành động (xoá, chuyển) | Hết chế độ chọn; lần chọn sau bắt đầu từ 0 mục | P2 | Mọi | Tay, Widget | Ngoại lệ |
| FLS-0305 | Hành động hàng loạt lỗi một phần | Một số mục đã chọn không xử lý được | 1. Chạy hành động | Báo mấy mục xong, mấy mục lỗi; các mục lỗi còn được chọn để làm lại | P1 | Mọi | Tay | Lặp, chậm, lỗi |
| FLS-0306 | Mục đang chọn bị xoá ở nơi khác | Đã chọn 3 mục, máy khác xoá 1 mục | 1. Làm mới 2. Chạy hành động | Số đếm còn 2; hành động chạy cho 2 mục còn lại, không lỗi | P2 | Mọi | Tay | Ngoại lệ; liên quan DCF-0201 |
