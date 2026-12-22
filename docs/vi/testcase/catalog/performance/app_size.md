# Dung lượng app, bản build web, dữ liệu trên máy (App size)

[English](../../../../testcase/catalog/performance/app_size.md) · *Tiếng Việt*

Khía cạnh: Hiệu năng (P) · Mã: PSZ · Liên quan: PST-0201 (web tải lần đầu), DCH-03 (xoá cache, giới hạn), DLG-0302 (dữ liệu tăng lâu ngày)
Đo dung lượng: gói tải trên store, bản build web, dữ liệu app lưu trên máy theo thời gian.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Gói app, bản web |
| 02 | Dữ liệu trên máy |

## 01. Gói app, bản web

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PSZ-0101 | Dung lượng tải trên store | Bản phát hành | 1. Xem dung lượng tải (App Store Connect, Play Console) | Trong mức mục tiêu dự án | P3 | Android, iOS | Công cụ | |
| PSZ-0102 | Không tăng bất thường giữa hai bản | Bản mới và bản trước | 1. So dung lượng | Tăng có lý do (tính năng mới); tăng lớn bất thường thì rà (tài nguyên thừa, thư viện thừa) | P2 | Mọi | Công cụ | |
| PSZ-0103 | Bản build web | Bản web | 1. Xem tổng cỡ tải lần đầu (nén) | Trong mức mục tiêu; phần ít dùng được tải trễ | P2 | Web | Công cụ | |
| PSZ-0104 | Tài nguyên đúng cỡ | Gói app | 1. Rà ảnh, phông, âm thanh đóng gói | Không có tài nguyên quá lớn / không dùng | P3 | Mọi | Cần chuyên gia | |

## 02. Dữ liệu trên máy

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PSZ-0201 | Dung lượng app hiện đúng | Màn quản lý dung lượng trong app | 1. So với dung lượng hệ điều hành báo | Gần đúng | P3 | Android, iOS | Tay | |
| PSZ-0202 | Dung lượng cache sau nhiều ngày dùng | Dùng nhiều ngày, xem nhiều ảnh / video | 1. Theo dõi dung lượng | Không tăng mãi; xoá được | P2 | Android, iOS | Tay | |
| PSZ-0203 | Tệp tạm được dọn | Đã gửi ảnh, video, ghi âm | 1. Xem thư mục tạm (bản thử) | Tệp tạm sau khi gửi được xoá | P3 | Android, iOS | Cần chuyên gia | |
