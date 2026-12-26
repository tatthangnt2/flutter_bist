# Huỷ, tiếp tục tác vụ dài (Task cancel)

[English](../../../../testcase/catalog/reliability/task_cancel.md) · *Tiếng Việt*

Khía cạnh: Ổn định và phục hồi (R) · Mã: RCN · Liên quan: ULD-03 (tiến trình), ULD-0404 (huỷ), RLC-03 (thao tác dở khi xuống nền), FCA (huỷ thao tác nghiệp vụ)
Kiểm tác vụ chạy lâu (tải lên, tải xuống, xuất tệp, xử lý video): huỷ giữa chừng, tiếp tục sau gián đoạn, rời màn khi đang chạy, báo kết quả.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Huỷ giữa chừng |
| 02 | Tiếp tục sau gián đoạn |
| 03 | Rời màn khi đang chạy |

## 01. Huỷ giữa chừng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RCN-0101 | Huỷ tải lên | Đang tải lên tệp lớn | 1. Bấm huỷ | Dừng hẳn; không để tệp dở trên máy chủ; báo đã huỷ | P1 | Mọi | Tay | |
| RCN-0102 | Huỷ tải xuống | Đang tải xuống | 1. Bấm huỷ | Dừng; không để tệp hỏng trên máy | P2 | Mọi | Tay | |
| RCN-0103 | Huỷ xử lý (nén, xuất) | Đang xử lý | 1. Bấm huỷ | Dừng, giao diện về trạng thái trước | P2 | Mọi | Tay | |
| RCN-0104 | Huỷ rồi làm lại | Đã huỷ một tác vụ | 1. Làm lại cùng tác vụ | Chạy bình thường, không lẫn phần cũ | P2 | Mọi | Tay | |

## 02. Tiếp tục sau gián đoạn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RCN-0201 | Mất mạng giữa lúc tải lên | Đang tải lên | 1. Tắt mạng 2. Bật lại | Tiếp tục / thử lại được (đúng thiết kế), không phải chọn lại tệp | P1 | Mọi | Tay | Liên quan RNW |
| RCN-0202 | Xuống nền giữa lúc tải | Đang tải | 1. Xuống nền vài phút 2. Quay lại | Đúng thiết kế (tiếp ở nền / tạm dừng), kết quả rõ | P1 | Android, iOS | Tay-máy thật | Liên quan RLC-0302 |
| RCN-0203 | Tắt app giữa lúc tải | Đang tải | 1. Tắt hẳn app 2. Mở lại | Tác vụ tiếp / báo thất bại; không treo "đang tải" mãi | P2 | Android, iOS | Tay | |

## 03. Rời màn khi đang chạy

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RCN-0301 | Rời màn, tác vụ chạy tiếp | Tác vụ thiết kế chạy nền (đăng bài khi ảnh chưa tải xong) | 1. Rời màn | Tác vụ tiếp; có chỉ báo tiến trình chung; xong thì báo | P1 | Mọi | Tay | |
| RCN-0302 | Rời màn, tác vụ bị huỷ có hỏi | Tác vụ không chạy nền | 1. Rời màn | Hỏi trước khi huỷ (đúng thiết kế) | P2 | Mọi | Tay | |
| RCN-0303 | Kết quả về khi đã ở màn khác | Tác vụ xong khi người dùng ở màn khác | 1. Chờ | Thông báo hiện đúng, không làm hỏng màn hiện tại | P2 | Mọi | Tay | Liên quan UFB-0105 |
