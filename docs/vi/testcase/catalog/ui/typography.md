# Kiểu chữ (Typography)

[English](../../../../testcase/catalog/ui/typography.md) · *Tiếng Việt*

Khía cạnh: Giao diện (U) · Mã: UTY · Liên quan: UTX (nội dung chữ), UAC-03 (cỡ chữ lớn), DUC (Unicode), CLC (ngôn ngữ)
Kiểm phông, cỡ, độ đậm, chiều cao dòng; chữ tiếng Việt có dấu không bị cắt; phông dự phòng; phông web tải xong không làm nhảy bố cục.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Phông, cỡ, độ đậm |
| 02 | Chữ có dấu, ký tự đặc biệt |
| 03 | Phông trên web |

## 01. Phông, cỡ, độ đậm

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UTY-0101 | Đúng thang chữ thiết kế | Có thang chữ (tiêu đề, nội dung, chú thích) | 1. So phông, cỡ, độ đậm, chiều cao dòng | Đúng thiết kế | P2 | Mọi | Tay, Công cụ | |
| UTY-0102 | Cùng loại chữ nhất quán giữa các màn | Nhiều màn | 1. So tiêu đề, nhãn, nội dung | Cùng kiểu cho cùng vai trò | P2 | Mọi | Tay | |
| UTY-0103 | Chữ đọc được ở cỡ nhỏ nhất | Chú thích, nhãn nhỏ | 1. Xem trên máy thật | Đọc được, không quá nhỏ (đúng thiết kế, thường ≥ 11 pt / 12 sp) | P2 | Mọi | Tay-máy thật | |
| UTY-0104 | Chữ theo cỡ chữ hệ thống | Đổi cỡ chữ hệ thống | 1. Xem các màn | Chữ đổi theo (trừ chỗ thiết kế cố định có lý do) | P1 | Android, iOS | Tay | Liên quan UAC-0301 |

## 02. Chữ có dấu, ký tự đặc biệt

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UTY-0201 | Dấu tiếng Việt không bị cắt | Chữ in hoa có dấu (Ở, Ữ, Ỵ), dấu nặng | 1. Xem nút, nhãn, tiêu đề có chiều cao dòng thấp | Dấu trên và dưới hiện đủ | P1 | Mọi | Tay | Liên quan UTX-0205 |
| UTY-0202 | Phông có đủ ký tự tiếng Việt | Phông riêng của app | 1. Xem câu có đủ dấu | Không có ký tự rơi sang phông khác lệch nét | P1 | Mọi | Tay | |
| UTY-0203 | Emoji, ký tự lạ có phông dự phòng | Nội dung có emoji, chữ Hán, ký hiệu | 1. Xem | Hiện đúng, không thành ô vuông | P2 | Mọi | Tay | Liên quan DUC |
| UTY-0204 | Chữ ngôn ngữ khác hiện đúng | Nội dung tiếng Nhật, Hàn, Thái, Khmer, Lào | 1. Xem | Đúng phông, không cắt dấu (tiếng Thái, Khmer có dấu cao) | P3 | Mọi | Tay | Liên quan CLC |

## 03. Phông trên web

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UTY-0301 | Phông web tải xong không nhảy bố cục | Web, mạng chậm, lần đầu | 1. Mở trang | Chữ hiện bằng phông dự phòng rồi đổi, bố cục không nhảy mạnh (đúng thiết kế) | P3 | Web | Tay | Liên quan ULY-0104 |
| UTY-0302 | Không thiếu chữ khi phông chưa tải | Web, chặn tải phông | 1. Mở trang | Chữ vẫn hiện (phông dự phòng), không ô vuông | P2 | Web | Tay | |
| UTY-0303 | Phông giống bản app | Web và app | 1. So cùng màn | Cùng phông, cỡ tương đương | P3 | Web | Tay | Liên quan CPL |
