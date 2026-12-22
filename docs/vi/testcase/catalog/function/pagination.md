# Phân trang, tải thêm (Pagination)

[English](../../../../testcase/catalog/function/pagination.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FPG · Liên quan: ISC-05 (tải thêm khi cuộn), DDU-0201 (không lặp mục), FSO-0106 (giữ thứ tự), ULD-0204 (dấu hiệu tải ở cuối)
Kiểm phân trang có số trang và tải thêm khi cuộn: số bản ghi quanh biên trang, hết dữ liệu, không trùng, không sót, lỗi khi tải thêm.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Dữ liệu thử: với cỡ trang N, chuẩn bị N − 1, N, N + 1, 2N + 1 bản ghi (vd. 9 / 10 / 11 / 21 với N = 10).

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Số bản ghi quanh biên trang |
| 02 | Điều khiển phân trang |
| 03 | Dữ liệu đổi, lỗi khi tải |

## 01. Số bản ghi quanh biên trang

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FPG-0101 | Ít hơn một trang | N − 1 bản ghi | 1. Mở danh sách | Một trang, không có điều khiển trang sau / không tải thêm | P1 | Mọi | Tay, BIST | |
| FPG-0102 | Đúng một trang | N bản ghi | 1. Mở, cuộn tới cuối | Một trang; không trang thứ hai rỗng; không gọi tải thêm mãi | P1 | Mọi | Tay, BIST | |
| FPG-0103 | Hơn một trang một bản ghi | N + 1 bản ghi | 1. Sang trang 2 / tải thêm | Trang 2 có đúng 1 bản ghi | P1 | Mọi | Tay, BIST | |
| FPG-0104 | Nhiều trang | 2N + 1 bản ghi | 1. Đi hết các trang | Đủ bản ghi, không trùng, không sót | P1 | Mọi | Tay, BIST | |
| FPG-0105 | Hết dữ liệu thì dừng | Đã tải hết | 1. Cuộn tiếp ở cuối | Không gọi tải thêm; có dấu hiệu đã hết (đúng thiết kế) | P2 | Mọi | Tay | |

## 02. Điều khiển phân trang

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FPG-0201 | Nút trang đầu, trước, sau, cuối | Phân trang có số (web quản trị) | 1. Bấm từng nút ở trang đầu, giữa, cuối | Đúng trang; nút không áp dụng bị vô hiệu | P2 | Mọi | Tay, BIST | |
| FPG-0202 | Đổi cỡ trang | Có chọn số dòng mỗi trang | 1. Đổi cỡ trang | Hiện đúng số dòng, về trang hợp lý | P3 | Mọi | Tay | |
| FPG-0203 | Tooltip, số trang hiện tại | Web | 1. Hover nút trang | Tooltip đúng (như UMN-0201); trang hiện tại đánh dấu rõ | P3 | Web | Tay | |

## 03. Dữ liệu đổi, lỗi khi tải

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FPG-0302 | Lỗi khi tải thêm | Mất mạng khi tải trang sau | 1. Tải thêm | Có thử lại; phần đã tải còn | P1 | Mọi | Tay | Liên quan RNW |
| FPG-0303 | Lọc / tìm thì về trang đầu | Đang ở trang 3 | 1. Đổi bộ lọc / từ khoá | Về trang đầu của kết quả mới | P2 | Mọi | Tay | |
