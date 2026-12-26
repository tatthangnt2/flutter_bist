# Menu, tooltip

[English](../../../../testcase/catalog/ui/menu_tooltip.md) · *Tiếng Việt*

Khía cạnh: Giao diện (U) · Mã: UMN · Liên quan: ILP (nhấn giữ), IPT-03 (hover), ITA-0603 (chạm ngoài), IFC (focus), UDG (dialog)
Kiểm menu (menu ⋯, menu ngữ cảnh, menu thả xuống) và tooltip: mở đúng chỗ, không tràn, mục đúng, mục vô hiệu, đóng, bàn phím.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Menu |
| 02 | Tooltip |

## 01. Menu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UMN-0101 | Menu mở đúng chỗ, không tràn màn | Nút mở menu ở giữa, sát mép, sát đáy | 1. Mở menu | Menu hiện trọn trong màn, gần nút mở | P1 | Mọi | Tay | |
| UMN-0102 | Mục menu đúng theo ngữ cảnh | Menu có mục tuỳ quyền / tuỳ dữ liệu | 1. Mở menu với bản ghi của mình, của người khác | Chỉ hiện mục áp dụng được (vd. không có "Xoá" với bài người khác) | P1 | Mọi | Tay | Liên quan FRU, SAZ |
| UMN-0103 | Mục vô hiệu nhìn rõ | Menu có mục vô hiệu | 1. Mở menu | Mục vô hiệu mờ, không chọn được | P2 | Mọi | Tay | Liên quan UST-02 |
| UMN-0104 | Chọn mục chạy đúng, menu đóng | Menu đang mở | 1. Chọn một mục | Chạy đúng hành động, menu đóng | P1 | Mọi | Tay, Widget | |
| UMN-0105 | Đóng menu không chạy gì | Menu đang mở | 1. Chạm ngoài / Back / Esc | Menu đóng, không chạy hành động (liên quan ITA-0603) | P2 | Mọi | Tay | |
| UMN-0106 | Menu dài cuộn được | Menu nhiều mục | 1. Mở trên màn nhỏ | Cuộn được tới mục cuối | P2 | Mọi | Tay | |
| UMN-0107 | Menu trong vùng cuộn ngang / khung cắt | Menu mở từ phần tử nằm trong vùng cuộn ngang hoặc khung cắt phần tràn | 1. Mở menu | Menu không bị khung cắt mất | P2 | Web | Tay | |
| UMN-0108 | Menu một mục | Menu chỉ có một mục | 1. Xem | Đúng thiết kế (cân nhắc thay bằng nút trực tiếp) | P3 | Mọi | Tay | |
| UMN-0109 | Điều khiển menu bằng bàn phím | Web / bàn phím rời | 1. Mở bằng Enter 2. Mũi tên chọn 3. Enter / Esc | Hoạt động đúng; focus về nút mở khi đóng | P2 | Web | Tay | Liên quan IFC-0302 |

## 02. Tooltip

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UMN-0201 | Tooltip hiện khi hover / nhấn giữ | Phần tử có tooltip | 1. Hover (web) / nhấn giữ (điện thoại) | Tooltip hiện đúng nội dung, gần phần tử | P2 | Mọi | Tay | |
| UMN-0202 | Tooltip ẩn đúng lúc | Tooltip đang hiện | 1. Rời con trỏ / nhả tay / cuộn | Tooltip ẩn | P3 | Mọi | Tay | |
| UMN-0203 | Tooltip không che nút cần bấm, không tràn màn | Phần tử sát mép màn, gần nút khác | 1. Gây tooltip | Hiện trọn trong màn, không che nút cần bấm | P3 | Mọi | Tay | |
| UMN-0204 | Thông tin quan trọng không chỉ nằm trong tooltip | Màn cảm ứng | 1. Tìm thông tin của tooltip | Có cách xem trên máy cảm ứng (liên quan IPT-0304) | P2 | Mọi | Tay | |
