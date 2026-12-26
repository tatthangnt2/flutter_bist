# Cài đặt hệ thống (System settings)

[English](../../../../testcase/catalog/compatibility/system_settings.md) · *Tiếng Việt*

Khía cạnh: Tương thích (C) · Mã: CSY · Liên quan: UAC-03 (cỡ chữ lớn), UCO-03 (đổi chế độ tối), UAC-0601 (giảm chuyển động), RRL-03 (tiết kiệm pin), DTZ-0304 (giờ máy sai)
Kiểm app với cài đặt hệ thống khác mặc định. Ca chạy lại của khía cạnh khác liệt kê ở cuối tệp; tệp chỉ giữ tình huống riêng của cài đặt hệ thống.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Hiển thị, khả năng tiếp cận |
| 02 | Hệ thống khác |

## 01. Hiển thị, khả năng tiếp cận

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CSY-0101 | Chữ đậm, tăng tương phản | Bật Chữ đậm / Tăng tương phản / Chữ tương phản cao | 1. Duyệt các màn chính | Chữ, viền rõ hơn; không vỡ bố cục, không cắt chữ đậm | P3 | Android, iOS | Tay | |
| CSY-0102 | Giảm độ trong suốt | Bật Giảm độ trong suốt (iOS) | 1. Xem thanh trên / dưới, sheet mờ | Nền đặc thay hiệu ứng mờ, chữ vẫn đọc được | P3 | iOS | Tay | |
| CSY-0103 | Hình dạng nút / gạch chân link | Bật Hình dạng nút (iOS) | 1. Xem nút, link | Đúng thiết kế, không vỡ bố cục | P3 | iOS | Tay | |
| CSY-0104 | Tắt hiệu ứng (Android: tỉ lệ hiệu ứng = 0) | Tuỳ chọn nhà phát triển tắt hiệu ứng | 1. Dùng luồng chính | Không kẹt ở trạng thái giữa hiệu ứng; mọi thứ vẫn hiện đúng | P2 | Android | Tay | |

## 02. Hệ thống khác

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CSY-0201 | Tắt tự động chỉnh giờ, đổi múi giờ thủ công | Giờ máy đặt tay | 1. Dùng tính năng có giờ, hẹn giờ, OTP | Không lỗi khó hiểu; giờ máy chủ được dùng khi cần | P2 | Android, iOS | Tay | |
| CSY-0202 | Giới hạn dữ liệu nền, làm mới ứng dụng nền tắt | Tắt Làm mới ứng dụng nền (iOS) / hạn chế dữ liệu nền (Android) | 1. Để app ở nền 2. Quay lại | Dữ liệu làm mới khi mở lại; thông báo đẩy vẫn tới | P2 | Android, iOS | Tay-máy thật | |
| CSY-0203 | Chế độ tập trung / Không làm phiền | Bật Không làm phiền / Focus | 1. Gây thông báo, cuộc gọi | Theo cài đặt hệ thống; cuộc gọi khẩn đúng thiết kế | P3 | Android, iOS | Tay-máy thật | |
| CSY-0204 | Thời gian sử dụng / giới hạn app | Bật giới hạn app (Screen Time / Digital Wellbeing) | 1. Hết giới hạn khi đang dùng | App bị hệ thống chặn; mở lại tiếp tục đúng trạng thái | P3 | Android, iOS | Tay-máy thật | |
| CSY-0205 | Bàn phím bên thứ ba mặc định | Đặt Gboard / Laban Key / SwiftKey làm mặc định | 1. Gõ ở các ô | Gõ đúng; ô mật khẩu dùng bàn phím an toàn của hệ thống (iOS) | P2 | Android, iOS | Tay-máy thật | |

## Chạy lại trên ma trận máy

Chạy lại khi bật từng cài đặt sau: cỡ chữ lớn nhất, chế độ tối, giảm chuyển động, tiết kiệm pin, tiết kiệm dữ liệu:
- UAC-0301, UTY-0104, USZ-0302, ISC-0703 (cỡ chữ lớn nhất)
- UCO-0201, UCO-0301, UIC-0501 (chế độ tối)
- UAC-0601 (giảm chuyển động)
- RRL-0301, RRL-0302 (tiết kiệm pin, dữ liệu)
