# Xem danh sách (List)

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
