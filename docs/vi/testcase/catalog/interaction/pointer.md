# Con trỏ: chuột, bàn di, con lăn, hover (Pointer)

[English](../../../../testcase/catalog/interaction/pointer.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: IPT · Liên quan: ISC (cuộn), IDR (kéo), UST-0103 (hover), UMN (tooltip), CDP (phóng to màn), CBR (trình duyệt)
Kiểm thao tác bằng chuột, bàn di, con lăn trên web, máy tính và iPad / Android có chuột: cuộn đúng vùng, cuộn ngang, kéo, hover, chuột phải.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Con lăn, bàn di: cuộn |
| 02 | Kéo bằng chuột |
| 03 | Hover, con trỏ, chuột phải |

## 01. Con lăn, bàn di: cuộn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IPT-0101 | Con lăn cuộn đúng vùng dưới con trỏ | Màn có nhiều vùng cuộn | 1. Đặt con trỏ trên từng vùng 2. Lăn | Chỉ vùng dưới con trỏ cuộn | P1 | Web | Tay | |
| IPT-0102 | Cuộn đúng khi màn phóng to | Windows phóng 125 % / màn Retina / trình duyệt phóng to | 1. Lăn trên các vùng | Chỉ vùng dưới con trỏ cuộn ở mọi mức phóng; không cuộn lệch sang vùng bên cạnh | P1 | Web | Tay | Liên quan CDP |
| IPT-0103 | Cuộn ngang bằng Shift + con lăn, bàn di hai ngón | Danh sách ngang | 1. Shift + lăn 2. Vuốt ngang hai ngón trên bàn di | Danh sách ngang cuộn | P1 | Web | Tay | |
| IPT-0104 | Con lăn trong danh sách chọn, bảng nhỏ | Ô chọn ngày tháng, bảng biểu tượng cảm xúc | 1. Lăn trong danh sách | Danh sách cuộn được | P1 | Web | Tay | |
| IPT-0105 | Lăn chuột khi danh sách con đã hết chỗ cuộn | Danh sách con đã ở cuối | 1. Lăn tiếp | Đúng thiết kế (trang cha cuộn theo hay không); dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm" | P2 | Web | Tay | |

## 02. Kéo bằng chuột

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IPT-0201 | Kéo danh sách, dải ảnh bằng chuột | Danh sách ngang, dải ảnh | 1. Nhấn giữ chuột, kéo | Cuộn theo khi kéo; không kéo được thì phải có nút mũi tên hoặc thanh cuộn | P2 | Web | Tay | |
| IPT-0203 | Kéo chọn chữ bằng chuột | Nội dung chữ | 1. Kéo chọn | Chọn chữ đúng (đúng thiết kế), không kéo trang | P3 | Web | Tay | Liên quan ICP |

## 03. Hover, con trỏ, chuột phải

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IPT-0302 | Con trỏ bàn tay trên phần tử bấm được | Web / máy có chuột, phần tử bấm được | 1. Đưa con trỏ lên | Con trỏ đổi thành bàn tay; trên ô chữ là con trỏ chữ | P3 | Web | Tay | |
| IPT-0303 | Tooltip khi hover | Biểu tượng có tooltip | 1. Hover 2. Rời | Tooltip hiện sau một chút, ẩn khi rời, không che nút cần bấm | P2 | Web | Tay | Liên quan UMN |
| IPT-0304 | Nội dung chỉ hiện khi hover có cách khác trên màn cảm ứng | Nút chỉ hiện khi hover (nút sửa trên dòng) | 1. Dùng trên máy cảm ứng | Vẫn truy cập được nút đó (chạm, nhấn giữ) | P2 | Mọi | Tay | |
| IPT-0306 | iPad / Android dùng chuột, bàn di | Máy tính bảng nối chuột | 1. Nhấp, cuộn, hover | Hoạt động như trên web | P3 | Android, iOS | Tay-máy thật | Apple HIG – Pointing devices |
