# Cuộn, hiệu ứng mượt (Smoothness)

[English](../../../../testcase/catalog/performance/smoothness.md) · *Tiếng Việt*

Khía cạnh: Hiệu năng (P) · Mã: PSM · Liên quan: ISC-02 (cuộn quán tính), UAN (hiệu ứng), DLG-0101 (danh sách rất dài), UIC-0304 (danh sách nhiều ảnh)
Đo độ mượt khi cuộn và chạy hiệu ứng: khung hình rớt, giật, màn tần số quét cao, máy yếu.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Đo bằng bản profile (Flutter DevTools, Android GPU rendering, Xcode Instruments); khung hình chậm khi quá 16 ms ở 60 Hz, 8 ms ở 120 Hz.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Cuộn |
| 02 | Hiệu ứng, màn đồ hoạ |

## 01. Cuộn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PSM-0101 | Cuộn danh sách có ảnh, video | Danh sách bảng tin / thư viện | 1. Cuộn nhanh, đo khung hình | Tỉ lệ khung hình chậm thấp, không giật thấy rõ | P1 | Mọi | Tay-máy thật, Công cụ | Android vitals – rendering |
| PSM-0102 | Cuộn trên máy yếu | Máy cấu hình thấp | 1. Cuộn danh sách chính | Dùng được, giật ít | P2 | Android | Tay-máy thật | Liên quan CDV-0101 |
| PSM-0103 | Màn 120 Hz | Máy ProMotion / 120 Hz | 1. Cuộn | Chạy đúng tần số cao, không khoá ở 60 Hz ngoài ý muốn | P3 | Android, iOS | Tay-máy thật, Công cụ | |
| PSM-0104 | Cuộn web | Web, máy tính tầm trung | 1. Cuộn trang dài | Mượt, không khựng khi tải ảnh | P2 | Web | Tay | |

## 02. Hiệu ứng, màn đồ hoạ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PSM-0201 | Chuyển màn, mở dialog mượt | Bản profile | 1. Đo khung hình khi chuyển màn và khi mở dialog | Không có khung hình đứng (quá 700 ms) | P2 | Mọi | Công cụ | |
| PSM-0202 | Cảnh 3D, bản đồ, video | Màn đồ hoạ nặng | 1. Dùng 2 phút, đo khung hình | Đạt mức khung hình mục tiêu của thiết kế (vd. 30 / 60) | P2 | Mọi | Tay-máy thật, Công cụ | |
| PSM-0203 | Hiệu ứng lần đầu không giật | Lần đầu sau khi cài | 1. Chạy các hiệu ứng | Không khựng (giật do biên dịch shader) | P3 | Android, iOS | Tay-máy thật | Flutter – UI performance |
