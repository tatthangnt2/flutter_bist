# Huỷ thao tác (Cancel)

[English](../../../../testcase/catalog/function/cancel.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FCA · Liên quan: FCR-03 (thoát khi tạo), FUP-0202 (huỷ sửa), FDL-0102 (huỷ xoá), RCN (huỷ tác vụ dài), UDG-02 (đóng dialog)
Kiểm huỷ ở mọi bước của một thao tác nghiệp vụ: trước khi gửi, ở hộp xác nhận, khi đang gửi; không để dữ liệu dở; làm lại sau khi huỷ.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Huỷ ở các bước |

## 01. Huỷ ở các bước

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FCA-0101 | Huỷ trước khi gửi | Thao tác nhiều bước, đang ở bước giữa | 1. Bấm Huỷ | Thoát luồng, không lưu gì; đã nhập dữ liệu thì hỏi trước khi bỏ | P1 | Mọi | Tay | |
| FCA-0102 | Huỷ ở hộp xác nhận | Hộp xác nhận thao tác | 1. Chọn Huỷ | Không thực hiện; về đúng màn, dữ liệu đã nhập còn | P1 | Mọi | Tay, BIST | |
| FCA-0103 | Huỷ khi đang gửi (nếu cho phép) | Thao tác gửi lâu có nút huỷ | 1. Huỷ khi đang gửi | Không tạo bản ghi dở; báo rõ đã huỷ / đã kịp gửi | P2 | Mọi | Tay | Liên quan RCN |
| FCA-0104 | Không để dữ liệu dở sau khi huỷ | Thao tác đã tải tệp lên một phần | 1. Huỷ | Không còn tệp / bản ghi mồ côi (đúng thiết kế) | P2 | Mọi | Tay | Liên quan DIT-0301 |
| FCA-0105 | Làm lại sau khi huỷ | Vừa huỷ | 1. Mở lại thao tác | Đã chọn bỏ thì bắt đầu sạch; đã chọn giữ nháp thì còn đủ nháp; không lẫn dữ liệu cũ | P2 | Mọi | Tay | |
| FCA-0106 | Huỷ bằng Back / đóng | Thao tác đang dở | 1. Back / ✕ | Giống hệt nút Huỷ: thoát luồng, không lưu gì; đã nhập dữ liệu thì hỏi trước khi bỏ | P2 | Mọi | Tay | Liên quan INV-0105 |
| FCA-0107 | Huỷ không ảnh hưởng thao tác khác | Đang có thao tác nền khác chạy | 1. Huỷ thao tác hiện tại | Thao tác nền khác vẫn chạy | P3 | Mọi | Tay | |
