# Phản hồi thao tác (Response)

[English](../../../../testcase/catalog/performance/response.md) · *Tiếng Việt*

Khía cạnh: Hiệu năng (P) · Mã: PRS · Liên quan: ITA-0103 (phản hồi chạm), IIP-0101 (gõ chữ), RER-0203 (không treo khi xử lý nặng), IDB-0202 (độ trễ chạm một lần)
Đo độ trễ từ thao tác tới phản hồi: chạm, gõ, kéo, phát / dừng; luồng giao diện không bị chặn.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Ngưỡng tham khảo: phản hồi thị giác trong khoảng 100 ms (Apple); web INP dưới 200 ms; treo từ 250 ms là người dùng thấy, Android ANR khi treo 5 giây.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Độ trễ thao tác |
| 02 | Luồng giao diện không bị chặn |

## 01. Độ trễ thao tác

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PRS-0101 | Đo độ trễ chạm trên máy yếu | Máy cấu hình thấp | 1. Chạm các nút chính, quay video chậm để đo | Phản hồi thị giác trong ngưỡng | P2 | Android | Tay-máy thật, Công cụ | |
| PRS-0102 | Gõ trong ô có nội dung dài, định dạng, gợi ý không trễ | Ô có nội dung dài / có định dạng / có gợi ý tức thì | 1. Gõ nhanh | Chữ hiện kịp, không dồn cục | P1 | Mọi | Tay-máy thật | |
| PRS-0103 | Phát / dừng, bật / tắt phản hồi ngay | Trình phát, công tắc | 1. Bấm | Trạng thái đổi ngay | P1 | Mọi | Tay-máy thật | |
| PRS-0104 | Web: chỉ số INP | Web | 1. Đo INP trên luồng chính | Dưới 200 ms | P2 | Web | Công cụ | Web Vitals |

## 02. Luồng giao diện không bị chặn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PRS-0201 | Xử lý nặng chạy nền | Nén ảnh, giải mã tin nhắn hoặc tệp, đọc tệp lớn | 1. Thực hiện 2. Thử cuộn, bấm trong lúc chờ | Giao diện vẫn mượt, bấm được | P1 | Mọi | Tay-máy thật | |
| PRS-0202 | Không có cảnh báo ANR / treo | Android vitals / Xcode Organizer | 1. Xem báo cáo treo của bản trước | Không có treo mới ở các màn của luồng chính | P2 | Android, iOS | Công cụ | Android vitals |
| PRS-0203 | Hiệu ứng nhấn không trễ khi danh sách nặng | Danh sách nhiều ảnh | 1. Chạm mục | Hiệu ứng nhấn hiện ngay | P3 | Mọi | Tay-máy thật | |
