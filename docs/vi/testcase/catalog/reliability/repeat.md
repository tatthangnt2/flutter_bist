# Lặp lại nhiều lần (Repeat)

[English](../../../../testcase/catalog/reliability/repeat.md) · *Tiếng Việt*

Khía cạnh: Ổn định và phục hồi (R) · Mã: RRP · Liên quan: IRP (thao tác nhanh trong vài giây), PME (bộ nhớ), PSK (chạy lâu)
Kiểm lỗi tích luỹ khi lặp một thao tác nhiều lần (10–20 lần): chậm dần, rò bộ nhớ, lỗi trạng thái, trùng dữ liệu.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Mở, đóng lặp lại |
| 02 | Thao tác dữ liệu lặp lại |
| 03 | Tài khoản, cấu hình lặp lại |

## 01. Mở, đóng lặp lại

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RRP-0101 | Mở / đóng một màn 20 lần | Màn bất kỳ (nhất là màn nặng: video, bản đồ, 3D) | 1. Mở rồi quay lại 20 lần | Không chậm dần, không crash, bộ nhớ không tăng mãi | P1 | Mọi | Tay-máy thật, Công cụ | Liên quan PME |
| RRP-0102 | Mở / đóng dialog, sheet 20 lần | Nút mở lớp | 1. Mở, đóng 20 lần | Không kẹt lớp phủ, không chậm | P2 | Mọi | Tay | |
| RRP-0103 | Phát / dừng media nhiều lần | Trình phát | 1. Mở media khác nhau 20 lần | Không chồng âm thanh, không rò bộ nhớ | P2 | Mọi | Tay-máy thật | Liên quan RAU |

## 02. Thao tác dữ liệu lặp lại

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RRP-0201 | Tạo / xoá lặp nhiều lần | Chức năng tạo, xoá | 1. Tạo rồi xoá 10 lần | Dữ liệu đúng, bộ đếm đúng, không mục ma | P2 | Mọi | Tay | Liên quan DIT |
| RRP-0202 | Gửi nhiều tin / bình luận liên tiếp | Chat, bình luận | 1. Gửi 20 tin liên tục (bình thường, không cố ý nhanh) | Đủ 20, đúng thứ tự, không trùng | P1 | Mọi | Tay | |
| RRP-0203 | Làm mới danh sách nhiều lần | Danh sách | 1. Kéo làm mới 20 lần | Không nhân đôi, không chậm dần | P2 | Mọi | Tay | Liên quan DDU-0202 |

## 03. Tài khoản, cấu hình lặp lại

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RRP-0301 | Đăng nhập / đăng xuất nhiều lần | Hai tài khoản thử | 1. Đăng nhập A, đăng xuất, đăng nhập B, lặp 5 lần | Không lẫn dữ liệu, không lỗi phiên, thông báo đẩy tới đúng tài khoản | P1 | Mọi | Tay | Liên quan DST-0303, FPU |
| RRP-0302 | Xoay màn nhiều lần | Màn có dữ liệu | 1. Xoay 10 lần | Dữ liệu còn, không chậm | P3 | Android, iOS | Tay | Liên quan RRS-0201 |
| RRP-0303 | Đổi ngôn ngữ, chế độ tối nhiều lần | App | 1. Đổi qua lại nhiều lần | Không lỗi hiển thị còn sót | P3 | Mọi | Tay | |
