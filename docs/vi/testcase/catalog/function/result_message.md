# Thông báo kết quả (Result message)

[English](../../../../testcase/catalog/function/result_message.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FNT · Liên quan: UFB (cách hiện thông báo ngắn), UER (hiển thị lỗi), UTX (chữ), CLC (ngôn ngữ)
Kiểm nội dung thông báo sau mỗi thao tác: đúng kết quả thật, đúng hành động, rõ việc gì đã xảy ra. Vị trí, thời gian hiện để ở `ui/feedback_message.md`.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Đúng kết quả, đúng hành động |

## 01. Đúng kết quả, đúng hành động

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FNT-0101 | Thành công báo thành công | Thao tác thành công | 1. Thực hiện | Thông báo thành công đúng hành động (đã lưu / đã xoá / đã gửi) | P1 | Mọi | Tay, BIST | |
| FNT-0102 | Thất bại không báo thành công | Thao tác thất bại (máy chủ từ chối) | 1. Thực hiện | Báo lỗi, không hiện "thành công" trước rồi lỗi sau | P0 | Mọi | Tay | |
| FNT-0103 | Kết quả trung gian nói rõ | Thao tác chờ duyệt / đang xử lý nền | 1. Thực hiện | Báo đúng trạng thái (đang chờ duyệt, đang đăng…), không báo "đã đăng" | P1 | Mọi | Tay | |
| FNT-0104 | Thông báo có đối tượng cụ thể | Thao tác trên một đối tượng | 1. Thực hiện | Nói rõ đối tượng (vd. "Đã bỏ chặn \<tên>") khi thiết kế có | P3 | Mọi | Tay | |
| FNT-0105 | Không có thông báo thừa | Thao tác thường xuyên, hiển nhiên | 1. Thực hiện nhiều lần | Không bật thông báo cho mỗi thao tác nhỏ (đúng thiết kế) | P3 | Mọi | Tay | |
| FNT-0106 | Thông báo đúng ngôn ngữ, không chữ kỹ thuật | Các thông báo | 1. Đổi ngôn ngữ, thực hiện | Đúng ngôn ngữ; không mã lỗi thô (như UER-0302) | P2 | Mọi | Tay | |
