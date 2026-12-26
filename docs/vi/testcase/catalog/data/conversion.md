# Chuyển đổi dữ liệu (Conversion)

[English](../../../../testcase/catalog/data/conversion.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DCV · Liên quan: DFM (định dạng), DBV-0205 (số rất lớn), DMD (tệp), CAV (phiên bản app)
Kiểm dữ liệu khi đổi đơn vị, kiểu, định dạng, phiên bản: không sai giá trị, không mất độ chính xác, không mất dữ liệu.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Đơn vị, tiền, làm tròn |
| 02 | Kiểu dữ liệu |
| 03 | Định dạng tệp, phiên bản dữ liệu |

## 01. Đơn vị, tiền, làm tròn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DCV-0101 | Đổi đơn vị đúng | Chức năng đổi đơn vị (kg / g, km / m) | 1. Đổi qua lại | Giá trị đúng, đổi đi đổi lại không lệch | P2 | Mọi | Tay | |
| DCV-0102 | Đổi tiền tệ, tỉ lệ | Chức năng quy đổi | 1. Đổi với tỉ lệ hiện tại | Đúng tỉ lệ, đúng làm tròn | P2 | Mọi | Tay | |
| DCV-0103 | Làm tròn nhất quán | Tổng, trung bình, phần trăm | 1. So tổng các phần đã làm tròn với tổng chung | Đúng quy tắc nghiệp vụ, không lệch khó hiểu | P1 | Mọi | Tay | Liên quan DFM-0403 |
| DCV-0104 | Làm tròn xuống có giới hạn ngầm | Phép tính làm tròn xuống (lãi, điểm thưởng) | 1. Dùng giá trị nhỏ | Kết quả đúng tài liệu nghiệp vụ; giới hạn ngầm (trần, sàn) có ghi trong tài liệu | P2 | Mọi | Tay | |

## 02. Kiểu dữ liệu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DCV-0201 | Mã có số 0 đầu không mất | Mã dạng số (mã bưu chính, CCCD) | 1. Nhập, lưu, xuất | Số 0 đầu giữ nguyên | P1 | Mọi | Tay | Liên quan DFM-0504 |
| DCV-0202 | Số lớn không mất độ chính xác | Số 16 chữ số trở lên (mã định danh dài) | 1. Lưu, đọc lại trên web | Không bị làm tròn | P2 | Web | Tay | |
| DCV-0203 | Đúng / sai, có / không chuyển đúng | Trường đúng / sai | 1. Lưu từng giá trị | Đọc lại đúng, không lẫn null với sai | P2 | Mọi | Tay | Liên quan DNL-0203 |

## 03. Định dạng tệp, phiên bản dữ liệu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DCV-0301 | Nén, đổi cỡ ảnh không hỏng | Tải ảnh lên có nén | 1. Tải ảnh lớn, ảnh có nền trong suốt, ảnh HEIC | Ảnh sau nén đúng chiều, đủ nét, nền trong suốt không thành đen (đúng thiết kế) | P1 | Mọi | Tay | Liên quan DMD |
| DCV-0302 | Chuyển định dạng âm thanh, video | Ghi âm / quay rồi gửi | 1. Gửi 2. Mở trên nền tảng khác | Phát được trên mọi nền tảng | P1 | Mọi | Tay | |
| DCV-0303 | Dữ liệu từ phiên bản API cũ | App bản mới đọc dữ liệu tạo bởi bản cũ | 1. Mở bản ghi cũ | Đọc được đủ | P1 | Mọi | Tay | Liên quan DNL-0202, CAV |
| DCV-0304 | App bản cũ đọc dữ liệu mới | App bản cũ còn hỗ trợ, dữ liệu có trường mới | 1. Mở bằng app cũ | Không crash, bỏ qua trường lạ | P2 | Mọi | Tay | Liên quan CAV |
