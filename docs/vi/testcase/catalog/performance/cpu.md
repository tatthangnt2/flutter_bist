# CPU, nóng máy (CPU)

[English](../../../../testcase/catalog/performance/cpu.md) · *Tiếng Việt*

Khía cạnh: Hiệu năng (P) · Mã: PCP · Liên quan: PBT (pin), UAN-0202 (hiệu ứng dừng khi rời), PSM-0202 (màn đồ hoạ)
Đo CPU app dùng: ở màn tĩnh, ở nền, khi dùng tính năng nặng; máy có nóng và bị hạ hiệu năng không.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | CPU khi rảnh |
| 02 | CPU khi tải nặng, nóng máy |

## 01. CPU khi rảnh

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PCP-0101 | Màn tĩnh gần như không dùng CPU | Để yên ở màn không có hiệu ứng | 1. Đo CPU 1 phút | Gần 0; không có vòng lặp dựng lại liên tục | P2 | Mọi | Công cụ | |
| PCP-0102 | App ở nền không dùng CPU | App ở nền, không phát | 1. Đo CPU | Gần 0 (trừ tác vụ nền đúng thiết kế) | P1 | Android, iOS | Công cụ | Liên quan PBT |
| PCP-0103 | Web: tab ẩn không chạy nặng | Tab web ở nền | 1. Đo CPU | Hiệu ứng, kết nối thăm dò giảm / dừng | P3 | Web | Công cụ | |

## 02. CPU khi tải nặng, nóng máy

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PCP-0201 | Tính năng nặng 15 phút | Cảnh 3D, gọi video, quay / xử lý video | 1. Dùng liên tục 15 phút | Máy không quá nóng; không bị hệ điều hành hạ hiệu năng rõ | P2 | Android, iOS | Tay-máy thật | |
| PCP-0202 | Danh sách cuộn liên tục | Danh sách dài | 1. Cuộn liên tục 2 phút, đo | CPU ở mức hợp lý, không tăng dần | P3 | Mọi | Công cụ | |
| PCP-0203 | Máy nóng thì app giảm tải (nếu thiết kế) | Máy ở trạng thái nóng | 1. Dùng tính năng nặng | Giảm chất lượng / khung hình đúng thiết kế thay vì treo | P3 | Android, iOS | Tay-máy thật | |
