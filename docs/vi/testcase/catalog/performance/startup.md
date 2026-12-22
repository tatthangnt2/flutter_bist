# Thời gian khởi động (Startup)

[English](../../../../testcase/catalog/performance/startup.md) · *Tiếng Việt*

Khía cạnh: Hiệu năng (P) · Mã: PST · Liên quan: RIN (khởi động đúng), DLG-0301 (tài khoản nhiều dữ liệu), PSZ (dung lượng bản web)
Đo thời gian từ khi mở app tới khi dùng được: khởi động lạnh, ấm, nóng; web tải lần đầu và tải lại.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Đo trên bản phát hành / profile, máy thật tầm trung (ghi tên máy); không đo bản debug hay máy ảo. Ngưỡng là tham khảo, dự án đặt ngưỡng riêng ở bộ kiểm thử.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | App di động |
| 02 | Web |

## 01. App di động

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PST-0101 | Khởi động lạnh | Tắt hẳn app (hoặc khởi động lại máy) | 1. Mở app, đo tới khi màn đầu dùng được | Dưới ngưỡng (tham khảo: dưới 5 giây theo Android vitals) | P1 | Android, iOS | Tay-máy thật, Công cụ | Android vitals – launch time |
| PST-0102 | Khởi động ấm | App bị đóng gần đây, tiến trình còn | 1. Mở lại | Dưới ngưỡng (tham khảo: dưới 2 giây) | P2 | Android, iOS | Tay-máy thật, Công cụ | |
| PST-0103 | Khởi động nóng | App ở nền | 1. Quay lại | Gần như tức thì (tham khảo: dưới 1,5 giây) | P2 | Android, iOS | Tay-máy thật | |
| PST-0104 | Có nội dung sớm | Mạng chậm | 1. Mở app | Thấy nội dung hữu ích (dữ liệu đã lưu, khung giữ chỗ) trước khi dữ liệu mới về; màn khởi động không kéo dài | P2 | Android, iOS | Tay-máy thật | |
| PST-0105 | Máy yếu | Máy cấu hình thấp | 1. Khởi động lạnh | Không quá ngưỡng của máy yếu (dự án đặt) | P2 | Android | Tay-máy thật | Liên quan CDV-0101 |

## 02. Web

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PST-0201 | Tải lần đầu trên mạng chậm | Trình duyệt sạch, giới hạn mạng kiểu 4G chậm | 1. Mở trang, đo tới khi dùng được | Dưới ngưỡng; có màn chờ có tiến trình | P1 | Web | Công cụ | Web Vitals; Lighthouse |
| PST-0202 | Tải lại có cache | Đã mở trang trước đó | 1. Tải lại | Nhanh hơn rõ lần đầu | P2 | Web | Công cụ | |
| PST-0203 | Sau khi triển khai bản mới | Bản mới vừa triển khai | 1. Mở trang | Tải phần mới, thời gian gần lần đầu, không lỗi | P3 | Web | Công cụ | Liên quan DCH-0201 |
