# Xoá (Delete)

[English](../../../../testcase/catalog/function/delete.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FDL · Liên quan: DIT-02 (bản ghi liên quan), UEM-0301 (xoá mục cuối), UFB-0201 (hoàn tác), ISW-0103 (vuốt hết cỡ để xoá), SAZ (quyền xoá)
Kiểm xoá bản ghi: xác nhận, huỷ xác nhận, biến mất khỏi mọi nơi, hoàn tác, xoá nhiều, quyền xoá.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Xoá một bản ghi |
| 02 | Xoá nhiều, hoàn tác, quyền |

## 01. Xoá một bản ghi

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FDL-0101 | Xoá có xác nhận | Bản ghi của mình | 1. Bấm xoá 2. Xác nhận | Xoá; thông báo đã xoá | P0 | Mọi | Tay, BIST | |
| FDL-0102 | Huỷ ở bước xác nhận | Bản ghi của mình | 1. Bấm xoá 2. Huỷ | Không xoá | P1 | Mọi | Tay, BIST | |
| FDL-0103 | Biến mất khỏi mọi nơi | Bản ghi hiện ở danh sách, tab khác, kết quả tìm, bộ đếm, xem trước | 1. Xoá 2. Xem các nơi | Không còn ở đâu; bộ đếm giảm | P1 | Mọi | Tay | Liên quan DIT |
| FDL-0105 | Thông báo sau khi xoá đúng | Bản ghi của mình | 1. Xoá một bản ghi 2. Đọc thông báo | Thông báo nói đúng việc vừa xoá, hiện đúng chỗ thiết kế (như UFB-0101) | P3 | Mọi | Tay | |

## 02. Xoá nhiều, hoàn tác, quyền

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FDL-0201 | Xoá nhiều mục | Chế độ chọn nhiều | 1. Chọn vài mục 2. Xoá | Đúng các mục chọn bị xoá; báo số lượng | P2 | Mọi | Tay | Liên quan ILP-0103 |
| FDL-0202 | Hoàn tác xoá | Có nút hoàn tác | 1. Xoá 2. Hoàn tác | Khôi phục đúng vị trí, đúng dữ liệu (như UFB-0201) | P2 | Mọi | Tay | |
| FDL-0203 | Xoá mềm, thùng rác | Thiết kế xoá mềm | 1. Xoá 2. Vào thùng rác 3. Khôi phục / xoá hẳn | Đúng thiết kế; hết hạn tự xoá hẳn | P3 | Mọi | Tay | |
| FDL-0204 | Không có quyền xoá | Bản ghi người khác | 1. Tìm nút xoá 2. Gọi xoá trực tiếp (DEV) | Không có nút; gọi trực tiếp bị từ chối | P0 | Mọi | Tay, Cần chuyên gia | Liên quan SAZ |
| FDL-0205 | Xoá khi mất mạng | Tắt mạng | 1. Xoá | Báo lỗi / xếp hàng (đúng thiết kế); không hiện là đã xoá nếu chưa xoá được | P2 | Mọi | Tay | Liên quan RNW |
