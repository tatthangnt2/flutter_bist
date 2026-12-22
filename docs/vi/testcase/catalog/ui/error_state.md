# Hiển thị lỗi (Error state)

[English](../../../../testcase/catalog/ui/error_state.md) · *Tiếng Việt*

Khía cạnh: Giao diện (U) · Mã: UER · Liên quan: DVL-03 (báo lỗi nhập), UEM (trống), ULD-04 (tải lỗi), RNW (mất mạng), RER (ngoại lệ), SSD (lộ thông tin)
Kiểm cách app hiện lỗi: lỗi ô nhập, lỗi toàn màn, lỗi một phần, lỗi từ máy chủ; câu chữ dễ hiểu, có cách khắc phục, không lộ chi tiết kỹ thuật.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Lỗi ô nhập |
| 02 | Lỗi toàn màn, lỗi một phần |
| 03 | Nội dung thông báo lỗi |

## 01. Lỗi ô nhập

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UER-0101 | Lỗi hiện cạnh ô | Ô có giá trị sai | 1. Gửi / rời ô | Chữ lỗi ngay dưới ô, viền đổi màu kèm biểu tượng / chữ (chi tiết DVL-0302) | P1 | Mọi | Tay, Widget | |
| UER-0102 | Lỗi không bị bàn phím, nút che | Ô ở nửa dưới màn | 1. Gây lỗi khi bàn phím mở | Chữ lỗi thấy được | P1 | Mọi | Tay | Liên quan IKB-0401 |
| UER-0103 | Chữ lỗi dài không vỡ bố cục | Lỗi có câu dài / ngôn ngữ dài | 1. Gây lỗi | Xuống dòng, không chồng ô dưới | P2 | Mọi | Tay | Liên quan UTX-0201 |

## 02. Lỗi toàn màn, lỗi một phần

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UER-0201 | Mất mạng khi mở màn | Tắt mạng | 1. Mở màn chưa có dữ liệu lưu | Màn lỗi nói rõ mất mạng, có nút thử lại; thử lại khi có mạng thì tải được | P1 | Mọi | Tay | Liên quan RNW |
| UER-0202 | Máy chủ lỗi | Máy chủ DEV trả 500 / 503 / quá thời gian | 1. Mở màn | Thông báo thân thiện, có thử lại; không màn trắng, không quay mãi | P1 | Mọi | Tay | Liên quan RER |
| UER-0203 | Lỗi một phần không làm hỏng cả màn | Một khối của màn tải lỗi | 1. Mở màn | Khối lỗi hiện lỗi riêng / ẩn; phần còn lại dùng được | P2 | Mọi | Tay | |
| UER-0204 | Lỗi thao tác hiện thông báo ngắn | Thao tác (thích, lưu) bị lỗi | 1. Thao tác khi máy chủ lỗi | Thông báo ngắn rõ; trạng thái quay về như cũ | P1 | Mọi | Tay | Liên quan UST-0401, UFB |
| UER-0205 | Lỗi không hiện chồng nhiều lần | Nhiều yêu cầu cùng lỗi | 1. Mở màn có nhiều yêu cầu khi mất mạng | Một thông báo, không hàng loạt thông báo chồng nhau | P2 | Mọi | Tay | |

## 03. Nội dung thông báo lỗi

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UER-0301 | Lỗi nói rõ chuyện gì và cách sửa | Các loại lỗi | 1. Gây lỗi, đọc thông báo | Ngôn ngữ người dùng, nói nguyên nhân (khi biết) và việc cần làm | P1 | Mọi | Tay | |
| UER-0302 | Không lộ chi tiết kỹ thuật | Lỗi máy chủ, ngoại lệ | 1. Gây lỗi | Không hiện stack, mã lỗi thô, câu báo lỗi gốc của máy chủ, đường dẫn API | P1 | Mọi | Tay | Liên quan SSD, UTX-0105 |
| UER-0303 | Lỗi đúng ngôn ngữ người dùng | App nhiều ngôn ngữ | 1. Đổi ngôn ngữ 2. Gây lỗi | Thông báo đúng ngôn ngữ | P2 | Mọi | Tay | Liên quan CLC |
| UER-0304 | Lỗi không đổ lỗi cho người dùng | Các thông báo lỗi | 1. Đọc | Câu chữ lịch sự, không đổ lỗi | P3 | Mọi | Tay | |
