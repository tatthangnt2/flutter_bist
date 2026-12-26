# Xem chi tiết (Detail)

[English](../../../../testcase/catalog/function/detail.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FDT · Liên quan: FLS (danh sách), DIT (nhất quán), SAZ (quyền), INV-0404 (link tới nội dung đã xoá, không có quyền)
Kiểm màn chi tiết của một bản ghi: khớp dữ liệu, hành động theo quyền, bản ghi đã xoá / không có quyền, cập nhật khi dữ liệu đổi.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Nội dung chi tiết |
| 02 | Bản ghi không xem được |

## 01. Nội dung chi tiết

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FDT-0101 | Chi tiết khớp dữ liệu | Bản ghi đủ trường | 1. Mở chi tiết | Mọi trường đúng, khớp với danh sách và dữ liệu đã nhập | P0 | Mọi | Tay, BIST | |
| FDT-0102 | Hành động theo quyền | Bản ghi của mình / của người khác | 1. Mở chi tiết | Chỉ hiện hành động được phép (sửa, xoá chỉ với chủ sở hữu…) | P1 | Mọi | Tay | Liên quan SAZ, UMN-0102 |
| FDT-0103 | Hành động không áp dụng cho chính mình bị ẩn | Mở chi tiết của chính mình | 1. Xem | Không có "Theo dõi", "Nhắn tin" với chính mình (đúng thiết kế) | P2 | Mọi | Tay | |
| FDT-0104 | Dữ liệu đổi khi đang xem | Người khác sửa bản ghi đang xem | 1. Kéo làm mới, hoặc rời màn rồi mở lại | Thấy dữ liệu mới | P2 | Mọi | Tay | Liên quan DIT |

## 02. Bản ghi không xem được

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FDT-0201 | Bản ghi đã bị xoá | Mở từ link / thông báo cũ | 1. Mở | Báo không còn tồn tại, không màn trắng | P1 | Mọi | Tay | |
| FDT-0202 | Không có quyền xem | Bản ghi riêng tư / bị chặn | 1. Mở trực tiếp | Báo không có quyền, không lộ dữ liệu | P0 | Mọi | Tay | Liên quan SAZ |
| FDT-0203 | Bản ghi bị xoá khi đang xem | Đang xem; người khác xoá | 1. Thao tác trên bản ghi | Báo không còn, đưa về danh sách | P2 | Mọi | Tay | Liên quan DCF-0201 |
