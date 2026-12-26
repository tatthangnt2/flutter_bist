# Bố cục theo cỡ màn (Responsive)

[English](../../../../testcase/catalog/ui/responsive.md) · *Tiếng Việt*

Khía cạnh: Giao diện (U) · Mã: URE · Liên quan: CSZ (cỡ màn, chia màn), COR (xoay), ULY (bố cục), UAC-0303 (bề rộng 320 px)
Kiểm bố cục đổi theo cỡ cửa sổ: điện thoại nhỏ, điện thoại lớn, máy tính bảng, máy tính; đổi cỡ cửa sổ khi đang dùng. Ca chạy trên máy / hệ điều hành cụ thể ở `compatibility/screen_size.md`.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Theo lớp cỡ cửa sổ |
| 02 | Đổi cỡ khi đang dùng |

## 01. Theo lớp cỡ cửa sổ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| URE-0101 | Màn hẹp (dưới 600 dp) | Điện thoại / cửa sổ hẹp | 1. Duyệt các màn chính | Một cột, không cắt, không cuộn ngang ngoài ý muốn | P0 | Mọi | Tay, Widget | Material 3 – Window size classes |
| URE-0102 | Màn hẹp nhất hỗ trợ (320–360 px) | Cửa sổ 320–360 px | 1. Duyệt | Nút, chữ không tràn; thanh lọc / tab cuộn được | P1 | Mọi | Tay, Widget | Liên quan UAC-0303 |
| URE-0103 | Màn vừa (600–840 dp) | Máy tính bảng dọc / cửa sổ vừa | 1. Duyệt | Bố cục đúng thiết kế cho cỡ vừa (vd. hai cột, thanh điều hướng bên) | P2 | Mọi | Tay | |
| URE-0104 | Màn rộng (trên 840 dp) | Máy tính bảng ngang / máy tính | 1. Duyệt | Nội dung không giãn quá rộng; tận dụng chỗ (nhiều cột) đúng thiết kế; không thiếu phần bên phải | P1 | Mọi | Tay | |
| URE-0105 | Cùng chức năng ở mọi cỡ | Mọi cỡ | 1. So chức năng có ở cỡ nhỏ và lớn | Không mất chức năng khi đổi cỡ (chỉ đổi cách bày) | P1 | Mọi | Tay | |

## 02. Đổi cỡ khi đang dùng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| URE-0201 | Kéo đổi cỡ cửa sổ web | Web, máy tính | 1. Kéo hẹp dần rồi rộng dần | Bố cục chuyển mượt qua các lớp cỡ, không vỡ ở điểm chuyển | P1 | Web | Tay | |
| URE-0202 | Đổi cỡ không mất dữ liệu đang nhập | Đang nhập / dialog mở | 1. Đổi cỡ cửa sổ / chia màn | Dữ liệu, trạng thái giữ nguyên | P1 | Mọi | Tay | Liên quan RRS |
| URE-0203 | Đổi cỡ giữ màn đang xem | Đang ở màn chi tiết (bố cục hai cột trên màn rộng) | 1. Thu hẹp sang một cột | Vẫn ở đúng nội dung đang xem, Back hợp lý | P2 | Mọi | Tay | |
| URE-0204 | Chia đôi màn, Slide Over, Stage Manager | Máy tính bảng | 1. Mở app ở chế độ chia màn các cỡ | Bố cục theo cỡ thật của cửa sổ, không theo loại máy | P2 | Android, iOS | Tay-máy thật | Liên quan CSZ |
