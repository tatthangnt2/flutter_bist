# Dữ liệu lớn (Large data)

[English](../../../../testcase/catalog/data/large_data.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DLG · Liên quan: PSM (mượt), PME (bộ nhớ), PLD (tốc độ tải), DBV (biên), FPG (phân trang)
Kiểm app với lượng dữ liệu lớn: danh sách rất dài, nội dung rất dài, tài khoản dùng lâu, tệp lớn.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Chuẩn bị: dữ liệu thử trên máy chủ DEV (tài khoản có hàng nghìn mục). Không tạo dữ liệu lớn trên Production.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Danh sách rất dài |
| 02 | Nội dung rất dài |
| 03 | Tài khoản dùng lâu, tệp lớn |

## 01. Danh sách rất dài

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DLG-0101 | Cuộn danh sách hàng nghìn mục | Danh sách hàng nghìn mục | 1. Cuộn, tải thêm nhiều lần | Mượt, không tăng bộ nhớ mãi, không crash | P1 | Mọi | Tay-máy thật | Liên quan PSM, PME |
| DLG-0102 | Tìm, lọc trên danh sách lớn | Danh sách hàng nghìn mục | 1. Tìm, lọc | Kết quả đúng, thời gian chấp nhận được | P2 | Mọi | Tay | Liên quan FSE |
| DLG-0103 | Danh sách chọn rất nhiều giá trị | Ô chọn có hàng trăm giá trị | 1. Mở, cuộn, tìm | Mở nhanh, có ô tìm (đúng thiết kế) | P2 | Mọi | Tay | |

## 02. Nội dung rất dài

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DLG-0201 | Bài / tin rất dài | Nội dung tới giới hạn tối đa | 1. Mở, cuộn | Hiện đủ (có "Xem thêm" nếu thiết kế), không treo | P2 | Mọi | Tay | Liên quan DBV |
| DLG-0202 | Cuộc trò chuyện rất dài | Hội thoại hàng nghìn tin | 1. Mở, cuộn lên đầu, tìm tin cũ | Tải dần, mượt, nhảy tới tin cũ được | P2 | Mọi | Tay | |
| DLG-0203 | Nhiều ảnh trong một mục | Mục có tối đa số ảnh | 1. Mở, lướt ảnh | Hiện đúng, không tăng bộ nhớ quá mức | P2 | Mọi | Tay | Liên quan UIC-0301 |

## 03. Tài khoản dùng lâu, tệp lớn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DLG-0301 | Mở app với tài khoản nhiều dữ liệu | Tài khoản dùng lâu | 1. Mở app | Khởi động trong ngưỡng của dự án | P2 | Mọi | Tay-máy thật | Liên quan PST |
| DLG-0302 | Dữ liệu lưu trên máy tăng lâu ngày | Dùng lâu, nhiều cache | 1. Xem dung lượng app | Có giới hạn / xoá được | P3 | Android, iOS | Tay | Liên quan PSZ, DCH |
| DLG-0303 | Tải lên, tải xuống tệp lớn | Tệp gần giới hạn dung lượng | 1. Tải lên 2. Tải xuống | Có tiến trình, hoàn tất được, huỷ được | P1 | Mọi | Tay | Liên quan ULD-03 |
