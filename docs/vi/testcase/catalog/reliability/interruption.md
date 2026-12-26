# Gián đoạn (Interruption)

[English](../../../../testcase/catalog/reliability/interruption.md) · *Tiếng Việt*

Khía cạnh: Ổn định và phục hồi (R) · Mã: RIR · Liên quan: RLC (vòng đời), RAU (âm thanh), ISG-03 (trung tâm thông báo), CPH (ngoại vi)
Kiểm app khi bị sự kiện bên ngoài chen vào: cuộc gọi, thông báo, hộp thoại hệ thống, báo thức, cắm / rút sạc, tai nghe.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Cuộc gọi |
| 02 | Thông báo, hộp thoại hệ thống |
| 03 | Phần cứng thay đổi |

## 01. Cuộc gọi

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RIR-0101 | Cuộc gọi điện thoại khi đang dùng | Đang nhập / xem / phát | 1. Nhận cuộc gọi, nghe 2. Kết thúc, quay lại | Dữ liệu còn; phát tạm dừng rồi tiếp đúng thiết kế | P1 | Android, iOS | Tay-máy thật | |
| RIR-0102 | Từ chối cuộc gọi | Đang nhập / xem / phát, có cuộc gọi tới | 1. Từ chối cuộc gọi | App không đổi trạng thái lạ | P2 | Android, iOS | Tay-máy thật | |
| RIR-0103 | Cuộc gọi của app khác khi đang gọi trong app | Đang gọi thoại / video trong app | 1. Có cuộc gọi khác tới | Xử lý đúng chuẩn (giữ / kết thúc / chuyển), không mất âm thanh khi quay lại | P1 | Android, iOS | Tay-máy thật | |
| RIR-0104 | Cuộc gọi khi đang ghi âm / quay | Đang ghi | 1. Có cuộc gọi tới | Dừng ghi, giữ phần đã ghi (đúng thiết kế) | P1 | Android, iOS | Tay-máy thật | Liên quan RAU |

## 02. Thông báo, hộp thoại hệ thống

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RIR-0201 | Thông báo app khác hiện đè | App đang mở | 1. Nhận thông báo app khác 2. Bỏ qua | App không đổi trạng thái | P3 | Android, iOS | Tay-máy thật | |
| RIR-0202 | Chạm thông báo app khác rồi quay lại | Đang nhập dở | 1. Chạm thông báo app khác 2. Quay lại | Quay lại về đúng màn; chữ đang nhập và vị trí cuộn còn | P2 | Android, iOS | Tay-máy thật | |
| RIR-0203 | Hộp thoại hệ thống (pin yếu, cập nhật) | App đang mở | 1. Hộp thoại hệ thống hiện 2. Đóng | App tiếp tục bình thường | P3 | Android, iOS | Tay-máy thật | |
| RIR-0204 | Báo thức, hẹn giờ của máy kêu | Đang phát âm thanh | 1. Báo thức kêu 2. Tắt | Âm thanh app tạm dừng rồi tiếp đúng thiết kế | P3 | Android, iOS | Tay-máy thật | Liên quan RAU |
| RIR-0205 | Siri / trợ lý giọng nói | App đang mở | 1. Gọi trợ lý 2. Thoát | Thoát trợ lý về đúng màn; dữ liệu đang nhập còn | P3 | Android, iOS | Tay-máy thật | |

## 03. Phần cứng thay đổi

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RIR-0301 | Cắm / rút sạc | App đang mở | 1. Cắm / rút sạc | Không ảnh hưởng (trừ chế độ tiết kiệm pin) | P3 | Android, iOS | Tay-máy thật | |
| RIR-0302 | Rút tai nghe khi đang phát | Đang phát qua tai nghe | 1. Rút tai nghe | Dừng phát (chuẩn hệ điều hành) | P2 | Android, iOS | Tay-máy thật | Liên quan RAU |
| RIR-0303 | Kết nối / ngắt Bluetooth | Đang phát / đang gọi | 1. Kết nối / ngắt tai nghe Bluetooth | Âm thanh chuyển đúng thiết bị | P2 | Android, iOS | Tay-máy thật | Liên quan CPH |
| RIR-0304 | Bật / tắt chế độ máy bay, đổi mạng | Đang dùng | 1. Bật chế độ máy bay 2. Tắt 3. Chuyển từ Wi-Fi sang dữ liệu di động | Báo mất mạng rõ; có mạng lại thì tự tải lại hoặc thử lại được; dữ liệu đang nhập còn | P1 | Android, iOS | Tay-máy thật | Liên quan RNW |
