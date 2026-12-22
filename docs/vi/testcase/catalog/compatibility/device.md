# Máy, hãng máy (Device)

[English](../../../../testcase/catalog/compatibility/device.md) · *Tiếng Việt*

Khía cạnh: Tương thích (C) · Mã: CDV · Liên quan: RRL-0201 (máy ít RAM), FPU-0104 (máy hãng tắt app nền), ULY-0201 (tai thỏ), CSZ (cỡ màn)
Kiểm app trên các loại máy: cấu hình thấp, hãng tuỳ biến mạnh, máy có tai thỏ / đục lỗ, máy thiếu phần cứng (camera, sinh trắc học).

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Cấu hình, hãng máy |
| 02 | Phần cứng có / không có |

## 01. Cấu hình, hãng máy

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CDV-0101 | Máy cấu hình thấp | Máy Android 2–3 GB RAM / iPhone cũ nhất hỗ trợ | 1. Chạy luồng chính | Dùng được, không crash (có thể giảm hiệu ứng) | P1 | Android, iOS | Tay-máy thật | Liên quan RRL-0201, PSM |
| CDV-0102 | Máy hãng tuỳ biến tắt app nền | Xiaomi, Oppo, Vivo, Samsung | 1. Để app ở nền lâu 2. Kiểm thông báo, đồng bộ | Thông báo tới, mở lại app thì dữ liệu đã đồng bộ; hoặc có hướng dẫn bật quyền chạy nền | P1 | Android | Tay-máy thật | Liên quan FPU-0104 |
| CDV-0104 | Máy tính bảng | iPad, máy tính bảng Android | 1. Chạy luồng chính | Bố cục cho màn lớn đúng thiết kế (nhiều cột, độ rộng tối đa); không thiếu nội dung ở mép | P2 | Android, iOS | Tay-máy thật | |

## 02. Phần cứng có / không có

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CDV-0201 | Máy không có camera / micro | Máy ảo, máy tính không camera | 1. Dùng tính năng cần camera / micro | Báo rõ, không crash | P2 | Mọi | Tay | Liên quan INU-0204 |
| CDV-0202 | Máy không có sinh trắc học | Máy không vân tay / khuôn mặt | 1. Mở cài đặt đăng nhập sinh trắc | Ẩn / báo không hỗ trợ | P2 | Android, iOS | Tay-máy thật | Liên quan SAU |
| CDV-0203 | Máy không có GPS / cảm biến | Máy thiếu cảm biến | 1. Dùng tính năng cần vị trí / cảm biến | Báo / dùng cách khác | P3 | Android, iOS | Tay-máy thật | |
| CDV-0204 | Máy không có dịch vụ Google | Máy Android không Google Play (Huawei) | 1. Cài, đăng nhập, nhận thông báo | Đúng thiết kế (hỗ trợ / báo không hỗ trợ) | P3 | Android | Tay-máy thật | |

## Chạy lại trên ma trận máy

Chạy lại trên các máy đại diện (máy yếu, máy hãng tuỳ biến, máy có tai thỏ / Dynamic Island, máy tính bảng, máy gập):
- ULY-0201, ULY-0202 (vùng an toàn)
- CSZ-0204 (gập / mở máy gập)
- FPU-0104 (thông báo trên máy hãng tuỳ biến)
- PSM-0102, PST-0105 (máy yếu)
