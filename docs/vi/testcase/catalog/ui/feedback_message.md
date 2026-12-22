# Thông báo ngắn: snackbar, toast, banner (Feedback message)

[English](../../../../testcase/catalog/ui/feedback_message.md) · *Tiếng Việt*

Khía cạnh: Giao diện (U) · Mã: UFB · Liên quan: FNT (nội dung thông báo kết quả), UER (lỗi), UAC-0203 (trình đọc đọc thông báo), IKB (bàn phím che)
Kiểm cách hiện thông báo ngắn: vị trí, thời gian hiện, nút hành động (Hoàn tác), nhiều thông báo liên tiếp, không lặp lại. Nội dung đúng nghiệp vụ để ở `function/result_message.md`.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Vị trí, thời gian hiện |
| 02 | Nút hành động trong thông báo |
| 03 | Nhiều thông báo, lặp lại |

## 01. Vị trí, thời gian hiện

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UFB-0101 | Hiện đúng chỗ thiết kế | Thao tác tạo thông báo | 1. Gây thông báo | Đúng vị trí (trên thanh dưới, trên bàn phím…), không lệch | P2 | Mọi | Tay | |
| UFB-0102 | Không bị bàn phím, thanh dưới che | Bàn phím đang mở / màn có thanh dưới | 1. Gây thông báo | Thông báo thấy được trọn | P1 | Mọi | Tay | |
| UFB-0103 | Không che nút cần bấm | Thông báo hiện trên vùng có nút | 1. Gây thông báo 2. Bấm nút phía dưới | Thông báo hiện phía trên nút nổi và thanh dưới; nút vẫn bấm được | P2 | Mọi | Tay | |
| UFB-0104 | Thời gian hiện đủ đọc | Thông báo tự ẩn | 1. Gây thông báo, đo thời gian | Đủ đọc (thường 4–10 giây tuỳ độ dài); vuốt bỏ được | P3 | Mọi | Tay | Liên quan UAC-0603 |
| UFB-0105 | Thông báo theo màn hiện tại | Thông báo do màn trước gây ra | 1. Gây thông báo rồi rời màn ngay | Đúng thiết kế: vẫn hiện ở màn mới nếu liên quan, không hiện sai ngữ cảnh | P3 | Mọi | Tay | Liên quan IRP-0305 |

## 02. Nút hành động trong thông báo

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UFB-0201 | Hoàn tác chạy đúng | Thông báo có nút "Hoàn tác" (sau xoá / bỏ chặn) | 1. Bấm Hoàn tác | Khôi phục đúng trạng thái trước | P1 | Mọi | Tay | Liên quan FDL |
| UFB-0202 | Nút trong thông báo đủ lớn, đủ thời gian | Thông báo có nút "Hoàn tác" (sau xoá / bỏ chặn) | 1. Bấm nút khi thông báo sắp ẩn | Bấm được; vùng chạm đủ lớn | P2 | Mọi | Tay | |
| UFB-0203 | Rời màn khi nút Hoàn tác còn hiện | Vừa xoá một mục, còn nút Hoàn tác | 1. Rời màn hoặc tắt app, không bấm Hoàn tác 2. Mở lại | Mục đã xoá thật, không hiện lại | P2 | Mọi | Tay | Lặp, chậm, lỗi; liên quan FDL-0202 |

## 03. Nhiều thông báo, lặp lại

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UFB-0301 | Nhiều thông báo liên tiếp | Thao tác nhanh nhiều lần | 1. Gây 3 thông báo liền | Xếp hàng / thay thế, không chồng lên nhau | P2 | Mọi | Tay | |
| UFB-0302 | Không hiện lại khi quay lại màn | Đã có thông báo | 1. Rời màn 2. Quay lại | Thông báo không hiện lại | P2 | Mọi | Tay | |
| UFB-0303 | Thông báo không kẹt | Thông báo đang xử lý ("đang đăng…") | 1. Chờ xong | Thông báo tự tắt khi xong (liên quan ULD-0501) | P1 | Mọi | Tay | |
