# Crash, mở lại (Crash, restart)

[English](../../../../testcase/catalog/reliability/crash_restart.md) · *Tiếng Việt*

Khía cạnh: Ổn định và phục hồi (R) · Mã: RCR · Liên quan: RER (lỗi), RRS (khôi phục), DIT-0302 (tắt app giữa lúc lưu), RIN (khởi động)
Kiểm app sau khi crash hoặc bị dừng hẳn: mở lại được, không crash lặp, dữ liệu đã lưu còn; các thao tác từng gây crash không còn crash.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Mở lại sau crash / dừng hẳn |
| 02 | Kiểm lại thao tác từng gây crash |

## 01. Mở lại sau crash / dừng hẳn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RCR-0101 | Mở lại sau crash không crash lặp | App vừa crash (bản thử có nút gây crash, hoặc tái hiện lỗi đã biết) | 1. Mở lại | Mở bình thường, không crash ngay | P0 | Mọi | Tay-máy thật | |
| RCR-0102 | Dữ liệu đã lưu còn sau crash | Có dữ liệu đã lưu, nháp tự lưu | 1. Gây crash 2. Mở lại | Dữ liệu đã lưu còn; nháp còn (đúng thiết kế) | P1 | Mọi | Tay-máy thật | Liên quan DST |
| RCR-0103 | Buộc dừng app rồi mở lại | Đang dùng | 1. Buộc dừng (force stop) / vuốt tắt 2. Mở lại | Mở lại bình thường, không crash; dữ liệu đã lưu và nháp tự lưu còn | P1 | Android, iOS | Tay | |
| RCR-0104 | Khởi động lại máy | App đang có thông báo, tác vụ nền | 1. Khởi động lại máy | App nhận thông báo lại, tác vụ đặt lịch còn (đúng thiết kế) | P2 | Android, iOS | Tay-máy thật | Liên quan FPU |
| RCR-0105 | Web: tab bị trình duyệt giải phóng / sập | Web, tab ở nền lâu | 1. Quay lại tab bị tải lại | Trang tải lại về đúng màn theo URL; phiên đăng nhập còn | P3 | Web | Tay | |

## 02. Kiểm lại thao tác từng gây crash

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RCR-0201 | Chạy lại các bước của lỗi crash đã sửa | Danh sách lỗi crash đã sửa (hồ sơ lỗi, issue) | 1. Làm lại đúng các bước | Không còn crash | P0 | Mọi | Tay-máy thật | |
| RCR-0202 | Crash theo hệ thống theo dõi | Hệ thống theo dõi lỗi có crash mới | 1. Xem các crash nhiều nhất của bản trước | Bản mới đã xử lý hoặc có ca kiểm riêng | P1 | Mọi | Công cụ | Liên quan RER-0301 |
