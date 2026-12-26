# Kéo thả (Drag)

[English](../../../../testcase/catalog/interaction/drag.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: IDR · Liên quan: ILP (nhấn giữ), ISC (cuộn), IIP-06 (thanh trượt), IPT (chuột), UAC (khả năng tiếp cận)
Kiểm kéo một phần tử tới chỗ khác: sắp xếp lại, kéo tay cầm (cắt đoạn, đổi cỡ), kéo tệp vào, kéo gần mép thì tự cuộn, thả sai chỗ, cách thay thế.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Kéo để sắp xếp |
| 02 | Kéo tay cầm |
| 03 | Kéo tệp, kéo bằng chuột |
| 04 | Cách thay thế |

## 01. Kéo để sắp xếp

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IDR-0101 | Kéo mục tới vị trí mới | Danh sách sắp xếp được bằng kéo | 1. Nhấn giữ / nắm tay cầm 2. Kéo 3. Thả | Mục ở vị trí mới; các mục khác dịch đúng; có bóng / nổi lên khi kéo | P1 | Mọi | Tay | |
| IDR-0102 | Thứ tự được lưu | Đã đổi thứ tự | 1. Rời màn 2. Quay lại / tải lại | Thứ tự mới còn | P1 | Mọi | Tay | Liên quan DST |
| IDR-0103 | Thả ngoài vùng cho phép | Đang kéo | 1. Kéo ra ngoài vùng thả 2. Thả | Mục về chỗ cũ, không mất | P2 | Mọi | Tay | |
| IDR-0104 | Kéo gần mép thì tự cuộn | Danh sách dài hơn màn | 1. Kéo mục tới gần mép trên / dưới | Danh sách tự cuộn để thả được ở vị trí ngoài màn | P2 | Mọi | Tay | Liên quan ISC |
| IDR-0105 | Kéo bị gián đoạn | Đang kéo | 1. Nhận cuộc gọi / xuống nền khi đang kéo | Mục về chỗ hợp lý, không kẹt ở trạng thái kéo | P3 | Android, iOS | Tay-máy thật | Liên quan RIR |

## 02. Kéo tay cầm

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IDR-0201 | Kéo đúng đầu được nắm | Thanh cắt đoạn có hai tay cầm | 1. Kéo tay cầm đầu 2. Kéo tay cầm cuối | Chỉ đầu đang kéo thay đổi; đầu kia giữ nguyên | P1 | Mọi | Tay | |
| IDR-0202 | Tay cầm không vượt nhau | Thanh cắt đoạn có hai tay cầm | 1. Kéo tay cầm đầu qua tay cầm cuối | Dừng ở khoảng tối thiểu, không đảo ngược | P2 | Mọi | Tay | |
| IDR-0203 | Kéo đổi cỡ, cắt ảnh | Khung cắt / đổi cỡ | 1. Kéo các góc, cạnh | Đổi cỡ đúng; giữ tỉ lệ nếu thiết kế khoá tỉ lệ; không ra ngoài ảnh | P2 | Mọi | Tay | |
| IDR-0204 | Kéo thanh tiến trình phát | Trình phát âm thanh / video | 1. Kéo núm tiến trình | Tua tới vị trí thả; hiện thời gian khi kéo | P2 | Mọi | Tay | |

## 03. Kéo tệp, kéo bằng chuột

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IDR-0301 | Kéo tệp từ máy vào vùng thả | Web / máy tính, vùng nhận tệp | 1. Kéo tệp từ thư mục vào | Vùng thả sáng lên khi kéo qua; thả thì nhận tệp như chọn tệp | P2 | Web | Tay | Liên quan DMD |
| IDR-0302 | Kéo nhiều tệp, tệp không cho phép | Web / máy tính, vùng nhận tệp | 1. Kéo nhiều tệp, có tệp sai loại | Nhận tệp hợp lệ, báo tệp không hợp lệ | P2 | Web | Tay | |
| IDR-0303 | Kéo danh sách / ảnh bằng chuột | Web, danh sách ngang / dải ảnh | 1. Nhấn giữ chuột và kéo 2. Lăn con lăn 3. Bấm nút mũi tên nếu có | Có ít nhất một cách cuộn bằng chuột: kéo, con lăn hoặc nút mũi tên | P2 | Web | Tay | Liên quan IPT |
| IDR-0304 | Kéo thả giữa các app (iPad, Android) | Máy tính bảng hỗ trợ kéo giữa app | 1. Kéo ảnh / chữ từ app khác vào | Nhận đúng (nếu hỗ trợ), hoặc không làm gì; không lỗi | P3 | Android, iOS | Tay-máy thật | |

## 04. Cách thay thế

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IDR-0401 | Có cách làm không cần kéo | Chức năng dùng kéo thả | 1. Tìm nút lên / xuống, menu "Di chuyển" | Có cách bằng chạm một lần | P2 | Mọi | Tay | WCAG 2.5.7 |
| IDR-0402 | Trình đọc màn hình sắp xếp được | Bật VoiceOver / TalkBack | 1. Dùng hành động di chuyển | Di chuyển được, đọc vị trí mới | P3 | Android, iOS | Tay-máy thật | Liên quan UAC |
