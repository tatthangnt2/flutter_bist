# Thiếu tài nguyên (Low resource)

[English](../../../../testcase/catalog/reliability/low_resource.md) · *Tiếng Việt*

Khía cạnh: Ổn định và phục hồi (R) · Mã: RRL · Liên quan: PME (bộ nhớ), PBT (pin), CSY (tiết kiệm pin), CDV (máy yếu), DMD (tệp)
Kiểm app khi máy thiếu tài nguyên: bộ nhớ thấp, đĩa gần đầy, pin yếu, chế độ tiết kiệm pin / dữ liệu.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Đĩa gần đầy |
| 02 | Bộ nhớ thấp |
| 03 | Pin yếu, chế độ tiết kiệm |

## 01. Đĩa gần đầy

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RRL-0101 | Lưu dữ liệu khi đĩa gần đầy | Bộ nhớ máy gần đầy | 1. Lưu nháp, tải tệp về | Báo không đủ chỗ rõ ràng; không hỏng dữ liệu đã có | P2 | Android, iOS | Tay-máy thật | |
| RRL-0102 | Chụp ảnh, ghi âm khi đĩa gần đầy | Bộ nhớ máy gần đầy | 1. Chụp / ghi | Báo rõ, không crash | P2 | Android, iOS | Tay-máy thật | |
| RRL-0103 | Cập nhật app khi đĩa gần đầy | Bộ nhớ máy gần đầy | 1. Cập nhật từ store, mở app | Nếu cập nhật thất bại, bản cũ vẫn chạy | P3 | Android, iOS | Tay-máy thật | |

## 02. Bộ nhớ thấp

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RRL-0201 | Máy ít RAM dùng luồng chính | Máy cấu hình thấp (2–3 GB RAM) | 1. Dùng luồng chính, xem nhiều ảnh, video | Không crash; hệ điều hành không tắt app khi đang dùng | P1 | Android | Tay-máy thật | Liên quan CDV, PME |
| RRL-0202 | Nhiều app khác đang chạy | Đang ở màn con, đang nhập dở; mở nhiều app nặng song song | 1. Quay lại app | Không crash; về đúng màn và dữ liệu đang nhập | P2 | Android, iOS | Tay-máy thật | |

## 03. Pin yếu, chế độ tiết kiệm

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RRL-0301 | Chế độ tiết kiệm pin | Bật tiết kiệm pin / Low Power Mode | 1. Dùng app, để ở nền | Chạy đúng; hiệu ứng, tác vụ nền giảm theo hệ điều hành; thông báo vẫn tới (đúng thiết kế) | P2 | Android, iOS | Tay-máy thật | Liên quan CSY |
| RRL-0302 | Tiết kiệm dữ liệu | Bật tiết kiệm dữ liệu / Low Data Mode | 1. Dùng app | Không tự phát video, ảnh nhẹ hơn (đúng thiết kế) | P3 | Android, iOS | Tay | Liên quan PNW |
| RRL-0303 | Pin yếu khi đang tác vụ dài | Pin dưới 5 %, đang tải lên / gọi | 1. Để tới khi hệ thống cảnh báo pin yếu | Tác vụ chạy tiếp, hoặc dừng có báo và làm tiếp được sau khi cắm sạc; không mất dữ liệu | P3 | Android, iOS | Tay-máy thật | |
