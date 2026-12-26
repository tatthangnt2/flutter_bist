# Phiên bản app, cài đè, phiên bản tối thiểu (App upgrade)

[English](../../../../testcase/catalog/compatibility/app_upgrade.md) · *Tiếng Việt*

Khía cạnh: Tương thích (C) · Mã: CAV · Liên quan: RIN-0102 (mở lần đầu sau cập nhật), DST-0302 (dữ liệu còn sau cập nhật), DCV-0303, DCV-0304 (dữ liệu giữa các bản), DCH-0202 (web có bản mới)
Kiểm điều riêng của phiên bản app: cài đè, bản quá cũ bị bắt cập nhật, báo có bản mới, hạ cấp, nhiều bản cùng chạy với một máy chủ.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Cài đè, hạ cấp |
| 02 | Bản tối thiểu, báo có bản mới |

## 01. Cài đè, hạ cấp

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CAV-0101 | Cài đè từ bản ngay trước | Bản N − 1 đã dùng, có dữ liệu, đã đăng nhập | 1. Cài bản N đè lên 2. Mở | Không crash; còn đăng nhập, dữ liệu, cài đặt | P0 | Android, iOS | Tay-máy thật | |
| CAV-0102 | Cài đè từ bản cũ hơn nhiều | Bản cũ nhất còn người dùng | 1. Cài bản mới đè 2. Mở | Chuyển dữ liệu qua nhiều đời đúng; không crash | P1 | Android, iOS | Tay-máy thật | |
| CAV-0103 | Cài đè từ bản store lên bản thử và ngược lại | Bản phát hành và bản thử cùng mã app | 1. Cài đè lẫn nhau | Đúng thiết kế (cài được / báo khác chữ ký) | P3 | Android | Tay-máy thật | |
| CAV-0104 | Hạ cấp (nếu cho phép) | Cài bản cũ hơn đè bản mới | 1. Mở | Không crash vì dữ liệu của bản mới; hoặc báo cần xoá dữ liệu | P3 | Android | Tay-máy thật | |
| CAV-0105 | Gỡ rồi cài lại | App đã cài, có dữ liệu | 1. Gỡ 2. Cài lại | Như cài mới; dữ liệu máy chủ tải lại được | P2 | Android, iOS | Tay-máy thật | |

## 02. Bản tối thiểu, báo có bản mới

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CAV-0201 | Bản dưới mức tối thiểu bị bắt cập nhật | Máy chủ đặt phiên bản tối thiểu cao hơn bản đang chạy | 1. Mở app | Màn bắt cập nhật, nút tới store; không dùng tiếp được | P1 | Android, iOS | Tay | |
| CAV-0202 | Có bản mới không bắt buộc | Có bản mới hơn, không bắt buộc | 1. Mở app | Báo một lần, bỏ qua được, không báo lại liên tục | P2 | Mọi | Tay | |
| CAV-0203 | Nút kiểm tra cập nhật | Màn cài đặt có mục phiên bản | 1. Bấm kiểm tra | Báo đúng đang mới nhất / có bản mới | P3 | Mọi | Tay | |
| CAV-0204 | Bản cũ còn hỗ trợ gọi máy chủ mới | Máy chủ đã cập nhật, app bản cũ còn trong mức hỗ trợ | 1. Chạy luồng chính bằng bản cũ | Chạy đúng, bỏ qua trường mới | P1 | Android, iOS | Tay | |
| CAV-0205 | Hiện số phiên bản đúng | Màn giới thiệu / cài đặt | 1. Xem | Đúng phiên bản và số bản dựng của gói đã cài | P3 | Mọi | Tay | |

## Chạy lại trên ma trận máy

Chạy lại sau mỗi lần cài đè (CAV-0101):
- RIN-0102 (mở lần đầu sau cập nhật), DST-0302 (dữ liệu còn)
- DCV-0303 (đọc dữ liệu của bản cũ)
- DCH-0201, DCH-0202 (bản web mới)
