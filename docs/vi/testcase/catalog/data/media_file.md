# Tệp, ảnh, âm thanh, video (Media file)

[English](../../../../testcase/catalog/data/media_file.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DMD · Liên quan: INU (chọn ảnh, tệp), DBV-04 (dung lượng), DCV-03 (chuyển định dạng), UIC (hiển thị ảnh), SIV-0202 (tệp giả loại)
Kiểm dữ liệu tệp: loại cho phép, tệp hỏng, tệp 0 byte, định dạng đặc biệt, thông tin tệp (tên, dung lượng, thời lượng) đúng sau khi lưu, mở được trên mọi nền tảng.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Loại tệp |
| 02 | Tệp bất thường |
| 03 | Thông tin tệp, mở tệp |

## 01. Loại tệp

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DMD-0101 | Loại cho phép được nhận | Danh sách loại tệp cho phép | 1. Tải lên từng loại | Nhận đủ | P1 | Mọi | Tay | |
| DMD-0102 | Loại không cho phép bị từ chối | Danh sách loại tệp cho phép | 1. Tải lên loại không cho phép | Báo rõ loại cho phép | P1 | Mọi | Tay | |

## 02. Tệp bất thường

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DMD-0201 | Tệp hỏng | Tệp hỏng nội dung nhưng đúng đuôi | 1. Tải lên / mở | Báo không đọc được, không crash | P1 | Mọi | Tay | |
| DMD-0203 | Đuôi sai với nội dung | Đổi đuôi tệp (vd. `.exe` thành `.jpg`) | 1. Tải lên | Bị từ chối (kiểm nội dung thật) | P1 | Mọi | Tay | Liên quan SIV-0202 |
| DMD-0204 | Tên tệp lạ | Tên rất dài, có dấu, ký tự đặc biệt, không có đuôi | 1. Tải lên 2. Xem, tải về | Tên hiện đúng (cắt "…" nếu dài), tải về đúng tên | P2 | Mọi | Tay | |
| DMD-0205 | Video rất dài, ảnh rất lớn | Như DBV-04, UIC-0301 | 1. Chọn | Xử lý đúng, không treo | P2 | Mọi | Tay | |

## 03. Thông tin tệp, mở tệp

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DMD-0301 | Dung lượng, thời lượng hiện đúng | Tệp đã gửi / bản nháp có tệp | 1. Xem thông tin tệp, mở lại nháp | Dung lượng, thời lượng đúng, không thành 0 | P2 | Mọi | Tay | |
| DMD-0302 | Mở tệp đã gửi trên mọi nền tảng | Tệp gửi từ iOS, mở trên Android / web và ngược lại | 1. Mở | Mở / phát / tải về được | P1 | Mọi | Tay | |
| DMD-0303 | Tải tệp về máy | Nút tải về | 1. Tải 2. Mở bằng app khác | Lưu đúng chỗ, mở được | P2 | Mọi | Tay-máy thật | Liên quan DIE-0206 |
| DMD-0304 | Xem trước tệp | Tệp PDF, Office, ảnh | 1. Chạm tệp | Xem được nội dung tệp, không lỗi | P2 | Mọi | Tay | |
