# Khởi động, khởi tạo (Init)

[English](../../../../testcase/catalog/reliability/init.md) · *Tiếng Việt*

Khía cạnh: Ổn định và phục hồi (R) · Mã: RIN · Liên quan: PST (thời gian khởi động), CAV (cập nhật app), INV-04 (deep link), SSS (phiên), RNW (mạng)
Kiểm app khởi động đúng trong mọi hoàn cảnh: lần đầu cài, sau khi cập nhật, mất mạng, máy chủ lỗi, phiên hết hạn, mở từ link / thông báo.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Lần đầu, sau cập nhật |
| 02 | Điều kiện mạng, máy chủ |
| 03 | Trạng thái tài khoản, lối mở app |

## 01. Lần đầu, sau cập nhật

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RIN-0101 | Mở lần đầu sau khi cài | Cài mới | 1. Mở app | Màn chào, xin quyền, đăng nhập đúng thứ tự thiết kế; không crash | P0 | Mọi | Tay-máy thật | |
| RIN-0102 | Mở lần đầu sau khi cập nhật | Cài đè bản mới lên bản cũ có dữ liệu | 1. Mở app | Không crash; dữ liệu, đăng nhập còn | P0 | Android, iOS | Tay-máy thật | Liên quan CAV |
| RIN-0103 | Hướng dẫn lần đầu không hiện lại | Đã qua màn chào / hướng dẫn | 1. Tắt, mở lại | Không hiện lại (trừ khi thiết kế) | P2 | Mọi | Tay | |
| RIN-0104 | Từ chối quyền ở lần đầu | Lần đầu, hộp hỏi quyền hiện | 1. Từ chối mọi quyền | App vẫn vào được, tính năng cần quyền báo rõ | P1 | Android, iOS | Tay-máy thật | Liên quan SOP |

## 02. Điều kiện mạng, máy chủ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RIN-0201 | Mở khi mất mạng | Tắt mạng, đã đăng nhập trước đó | 1. Mở app | Hiện dữ liệu đã lưu hoặc màn lỗi có thử lại; không kẹt ở màn khởi động | P1 | Mọi | Tay | Liên quan RNW |
| RIN-0202 | Mở khi máy chủ lỗi / bảo trì | Máy chủ DEV trả lỗi / chế độ bảo trì | 1. Mở app | Thông báo rõ (bảo trì, thử lại sau); không kẹt | P1 | Mọi | Tay | |
| RIN-0203 | Mở khi mạng rất chậm | Mạng giới hạn băng thông | 1. Mở app | Có dấu hiệu đang tải, có giới hạn chờ, không kẹt vô hạn | P2 | Mọi | Tay | Liên quan ULD-0401 |
| RIN-0204 | Web: lần đầu tải trang | Web, trình duyệt sạch | 1. Mở trang | Màn khởi động không kẹt ở logo; tải xong vào đúng màn | P1 | Web | Tay | |

## 03. Trạng thái tài khoản, lối mở app

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RIN-0301 | Phiên hết hạn khi mở app | Token đã hết hạn | 1. Mở app | Tự làm mới phiên, hoặc về màn đăng nhập rõ ràng (không lỗi lặp) | P1 | Mọi | Tay | Liên quan SSS |
| RIN-0302 | Tài khoản bị khoá / xoá | Tài khoản bị khoá hoặc bị xoá khi app đang tắt | 1. Mở app | Báo rõ, về màn đăng nhập | P2 | Mọi | Tay | |
| RIN-0303 | Mở từ thông báo khi app tắt | App tắt hẳn, có thông báo | 1. Chạm thông báo | Mở đúng màn của thông báo, không crash | P1 | Android, iOS | Tay-máy thật | Liên quan FPU |
| RIN-0305 | Mở lại nhanh liên tục | App | 1. Mở, tắt hẳn, mở lại 5 lần nhanh | Không crash, không treo | P3 | Android, iOS | Tay | Liên quan RRP |
