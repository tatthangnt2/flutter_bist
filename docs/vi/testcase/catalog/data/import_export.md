# Nhập, xuất (Import, export)

[English](../../../../testcase/catalog/data/import_export.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DIE · Liên quan: DMD (tệp), DFM (định dạng), DUC (tiếng Việt), DBV (biên), ULD-03 (tiến trình)
Kiểm nhập dữ liệu từ tệp (Excel, CSV) và xuất dữ liệu ra tệp: tệp mẫu, tệp lỗi, báo lỗi theo dòng, tệp xuất mở được, đủ dữ liệu, đúng định dạng.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Nhập tệp |
| 02 | Xuất tệp |

## 01. Nhập tệp

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DIE-0101 | Tải tệp mẫu | Chức năng nhập có tệp mẫu | 1. Tải tệp mẫu 2. Mở | Mở được, đúng cột, có hướng dẫn | P2 | Mọi | Tay | |
| DIE-0102 | Nhập tệp đúng mẫu | Tệp đúng mẫu, dữ liệu hợp lệ | 1. Nhập | Nhập đủ số dòng; báo số dòng thành công | P1 | Mọi | Tay, BIST | |
| DIE-0103 | Tệp có dòng lỗi | Tệp có vài dòng sai dữ liệu | 1. Nhập | Báo lỗi theo dòng, nói lý do; dòng đúng nhập hay không theo thiết kế (tất cả hoặc từng dòng); dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm" | P1 | Mọi | Tay | |
| DIE-0104 | Tệp sai mẫu, sai định dạng, rỗng | Tệp thiếu cột / sai loại tệp / 0 dòng | 1. Nhập | Báo rõ, không nhập gì | P1 | Mọi | Tay | Liên quan DNL-0304 |
| DIE-0105 | Tệp lớn | Một tệp đúng giới hạn, một tệp vượt giới hạn số dòng hoặc dung lượng | 1. Nhập từng tệp | Đúng giới hạn: nhập được, có tiến trình; vượt: báo | P2 | Mọi | Tay | Liên quan DBV |
| DIE-0106 | Tệp có tiếng Việt, ngày, số | Tệp có chữ có dấu, ngày nhiều định dạng, số có phân cách | 1. Nhập | Đọc đúng chữ, ngày, số | P1 | Mọi | Tay | Liên quan DUC, DTZ |
| DIE-0107 | Nhập trùng | Tệp có dòng trùng nhau / trùng dữ liệu có sẵn | 1. Nhập | Xử lý trùng đúng thiết kế, báo rõ | P2 | Mọi | Tay | Liên quan DDU |

## 02. Xuất tệp

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DIE-0201 | Xuất tệp mở được | Danh sách có dữ liệu | 1. Xuất 2. Mở bằng Excel / ứng dụng xem | Mở được, đúng tên tệp, đúng định dạng | P1 | Mọi | Tay | |
| DIE-0202 | Xuất đủ dữ liệu theo bộ lọc | Đang lọc | 1. Xem nút xuất 2. Xuất, mở tệp | Nút xuất nói rõ phạm vi; tệp có đúng các dòng đang lọc (hoặc tất cả, đúng thiết kế), đủ cột; dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm" | P1 | Mọi | Tay | Liên quan FFL |
| DIE-0203 | Tiếng Việt, số, ngày trong tệp xuất | Dữ liệu có dấu, số tiền, ngày | 1. Xuất 2. Mở bằng Excel | Không lỗi phông, số là số (cộng được), ngày đúng định dạng | P1 | Mọi | Tay | |
| DIE-0204 | Xuất danh sách rỗng | Không có dữ liệu | 1. Xuất | Tệp có dòng tiêu đề cột, không có dòng dữ liệu | P3 | Mọi | Tay | |
| DIE-0205 | Xuất nhiều dữ liệu | Hàng chục nghìn dòng | 1. Xuất | Hoàn tất, có tiến trình, không treo | P2 | Mọi | Tay | Liên quan PPR |
| DIE-0206 | Lưu / chia sẻ tệp xuất trên điện thoại | App điện thoại | 1. Xuất 2. Lưu vào Tệp / chia sẻ | Lưu được, mở được từ app khác | P2 | Android, iOS | Tay-máy thật | Liên quan INU-04 |
