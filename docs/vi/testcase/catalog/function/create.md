# Thêm mới (Create)

[English](../../../../testcase/catalog/function/create.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FCR · Liên quan: DVL (hợp lệ), DNL (rỗng), DDU (trùng), IRP-0101 (gửi nhiều lần), DST-02 (bản nháp), FNT (thông báo)
Kiểm tạo bản ghi mới: dữ liệu tối thiểu, dữ liệu đủ, hiện ở danh sách, lỗi khi tạo, thoát giữa chừng.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Tạo thành công |
| 02 | Tạo không thành công |
| 03 | Thoát giữa chừng |

## 01. Tạo thành công

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FCR-0101 | Tạo với trường bắt buộc tối thiểu | Màn tạo | 1. Nhập trường bắt buộc 2. Lưu | Tạo được, thông báo thành công | P0 | Mọi | Tay, BIST | |
| FCR-0102 | Tạo với đủ trường | Màn tạo | 1. Nhập mọi trường, đính kèm 2. Lưu | Tạo được; đọc lại đủ (như DST-0101) | P1 | Mọi | Tay, BIST | |
| FCR-0103 | Bản ghi mới hiện đúng chỗ | Vừa tạo | 1. Về danh sách | Bản ghi hiện đúng vị trí (đầu / theo sắp xếp), đúng dữ liệu; bộ đếm tăng | P1 | Mọi | Tay | Liên quan DIT |
| FCR-0104 | Người liên quan thấy bản ghi mới | Bản ghi chia sẻ / gửi cho người khác | 1. Tạo 2. Xem bằng tài khoản người nhận | Người nhận thấy (và nhận thông báo, nếu thiết kế) | P1 | Mọi | Tay | Liên quan FPU |
| FCR-0105 | Tạo ở trạng thái chờ duyệt | Bản ghi cần duyệt | 1. Tạo | Báo đang chờ duyệt; chỉ người tạo / người duyệt thấy (đúng thiết kế) | P2 | Mọi | Tay | |
| FCR-0106 | Lưu và thêm tiếp | Màn tạo có nút "Lưu và thêm tiếp" | 1. Nhập, bấm "Lưu và thêm tiếp" | Bản ghi được lưu; vẫn ở màn tạo, ô trống, sẵn sàng nhập bản kế | P2 | Mọi | Tay | Ngoại lệ; liên quan INV-0303 |
| FCR-0107 | Tạo bản thứ hai không còn dữ liệu bản trước | Vừa tạo xong một bản ghi có ảnh, có lựa chọn | 1. Mở lại màn tạo | Mọi trường, ảnh, lựa chọn về mặc định | P1 | Mọi | Tay | Lặp, chậm, lỗi; liên quan DST-0204, FCA-0105 |
| FCR-0108 | Tạo nhanh từ ô chọn thì mục mới được chọn sẵn | Ô chọn có lối "Thêm mới" | 1. Thêm một mục mới từ ô chọn 2. Lưu | Về biểu mẫu cũ, mục mới đã được chọn, dữ liệu khác còn | P2 | Mọi | Tay | Ngoại lệ |

## 02. Tạo không thành công

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FCR-0201 | Thiếu / sai dữ liệu | Màn tạo | 1. Để trống / nhập sai 2. Lưu | Báo lỗi (như DVL, DNL); không tạo | P0 | Mọi | Tay, BIST | |
| FCR-0202 | Máy chủ lỗi khi tạo | Máy chủ DEV lỗi | 1. Lưu | Báo lỗi; dữ liệu đã nhập không mất | P1 | Mọi | Tay | Liên quan DST-0104 |

## 03. Thoát giữa chừng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FCR-0302 | Thoát khi chưa nhập gì | Màn tạo trống | 1. Thoát | Thoát ngay, không hỏi | P3 | Mọi | Tay | |
| FCR-0303 | Tiếp tục từ bản nháp | Có bản nháp | 1. Mở lại chức năng tạo | Gợi ý / nạp bản nháp đúng thiết kế (như DST-0202) | P2 | Mọi | Tay | |
