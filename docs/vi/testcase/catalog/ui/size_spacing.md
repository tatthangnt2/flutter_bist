# Kích thước, khoảng cách (Size, spacing)

[English](../../../../testcase/catalog/ui/size_spacing.md) · *Tiếng Việt*

Khía cạnh: Giao diện (U) · Mã: USZ · Liên quan: ULY (bố cục), ITA-0201 (vùng chạm), URE (cỡ màn), UAC (khả năng tiếp cận)
Kiểm kích thước thành phần và khoảng cách giữa chúng: đúng thiết kế, nhất quán, đủ chỗ chạm, giữ tỉ lệ khi nội dung đổi.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Kích thước thành phần |
| 02 | Khoảng cách, lề |
| 03 | Kích thước khi nội dung đổi |

## 01. Kích thước thành phần

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| USZ-0101 | Kích thước đúng thiết kế | Có bản thiết kế | 1. So chiều cao, rộng, bo góc của thành phần | Đúng với thiết kế (sai lệch trong mức cho phép) | P2 | Mọi | Tay, Công cụ | |
| USZ-0102 | Thành phần cùng loại cùng cỡ | Nhiều nút / thẻ cùng loại trên các màn | 1. So kích thước | Cùng cỡ, cùng bo góc | P2 | Mọi | Tay | |
| USZ-0104 | Ảnh, thẻ giữ tỉ lệ | Thẻ có ảnh tỉ lệ cố định | 1. Xem với ảnh khác tỉ lệ | Khung giữ tỉ lệ thiết kế, ảnh không méo | P2 | Mọi | Tay | Liên quan UIC-0103 |

## 02. Khoảng cách, lề

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| USZ-0201 | Khoảng cách theo nhịp thống nhất | Màn có nhiều khối | 1. Đo khoảng cách giữa các khối | Theo nhịp thiết kế (vd. bội số 4 / 8), nhất quán giữa các màn | P3 | Mọi | Tay, Công cụ | |
| USZ-0202 | Lề hai bên đều | Màn có nội dung | 1. So lề trái, phải | Bằng nhau, đúng thiết kế; nội dung không sát mép | P2 | Mọi | Tay | |
| USZ-0203 | Khoảng cách giữa phần tử bấm được | Hai nút / liên kết gần nhau | 1. Đo khoảng cách | Đủ để không chạm nhầm (liên quan ITA-0202) | P2 | Mọi | Tay | WCAG 2.5.8 |
| USZ-0204 | Khoảng cách chữ với biểu tượng, chữ với viền | Nút có biểu tượng và chữ | 1. Xem | Đều, đúng thiết kế; chữ không sát viền | P3 | Mọi | Tay | |

## 03. Kích thước khi nội dung đổi

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| USZ-0301 | Thành phần giãn theo chữ dài | Nút / nhãn có chữ dài | 1. Dùng chữ dài / ngôn ngữ dài | Không tràn, không cắt mất nghĩa | P1 | Mọi | Tay | Liên quan UTX-0203 |
| USZ-0302 | Kích thước theo cỡ chữ hệ thống | Cỡ chữ hệ thống lớn | 1. Xem nút, ô nhập, thẻ | Cao lên theo chữ, không cắt chữ | P1 | Mọi | Tay | Liên quan UAC-0301 |
| USZ-0303 | Kích thước không nhảy khi đổi trạng thái | Nút đổi sang đang xử lý / đã chọn | 1. Đổi trạng thái | Kích thước giữ nguyên, không đẩy phần tử xung quanh | P2 | Mọi | Tay | Liên quan UST-0106 |
| USZ-0304 | Thành phần trên màn rộng không giãn quá | Máy tính bảng, web màn rộng | 1. Xem nút, ô nhập, thẻ | Có độ rộng tối đa hợp lý, đúng thiết kế | P2 | Mọi | Tay | Liên quan URE |
