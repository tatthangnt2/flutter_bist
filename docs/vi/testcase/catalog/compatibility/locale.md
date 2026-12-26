# Ngôn ngữ, khu vực (Locale)

[English](../../../../testcase/catalog/compatibility/locale.md) · *Tiếng Việt*

Khía cạnh: Tương thích (C) · Mã: CLC · Liên quan: UTX-04 (chữ theo ngôn ngữ), UTY-0204 (chữ ngôn ngữ khác), DFM-04 (tiền, số), DTZ-0305 (12 / 24 giờ), FPU-0202 (thông báo đúng ngôn ngữ)
Kiểm điều riêng của ngôn ngữ và khu vực: đổi ngôn ngữ trong app và trong máy, ngôn ngữ chưa hỗ trợ, định dạng theo khu vực, viết phải sang trái.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Chọn ngôn ngữ |
| 02 | Định dạng theo khu vực |

## 01. Chọn ngôn ngữ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CLC-0101 | Đổi ngôn ngữ trong app | App nhiều ngôn ngữ | 1. Đổi ngôn ngữ trong cài đặt app 2. Xem các màn 3. Tắt hẳn app, mở lại | Mọi chữ đổi ngay, không phải mở lại app; mở lại app vẫn là ngôn ngữ đã chọn | P1 | Mọi | Tay, Widget | |
| CLC-0102 | Ngôn ngữ mặc định theo máy | Cài mới, máy đặt ngôn ngữ app hỗ trợ | 1. Mở app | App dùng ngôn ngữ của máy (đúng thiết kế) | P2 | Mọi | Tay | |
| CLC-0103 | Máy đặt ngôn ngữ app chưa hỗ trợ | Máy đặt tiếng Pháp, app không có | 1. Mở app | Dùng ngôn ngữ dự phòng (đúng thiết kế), không lẫn hai ngôn ngữ | P2 | Mọi | Tay | |
| CLC-0104 | Mỗi ngôn ngữ đủ bản dịch | App có danh sách ngôn ngữ | 1. Kiểm tệp dịch đủ khoá cho từng ngôn ngữ | Không thiếu khoá; không khoá thừa | P1 | Mọi | Widget, Công cụ | |
| CLC-0105 | Viết phải sang trái (nếu hỗ trợ) | Ngôn ngữ Ả Rập / Do Thái | 1. Đổi ngôn ngữ 2. Duyệt | Bố cục lật đúng; biểu tượng có hướng lật; chữ số, chữ Latin trong câu không đảo | P3 | Mọi | Tay | W3C Internationalization |
| CLC-0106 | Nội dung người dùng nhập không đổi theo ngôn ngữ | App nhiều ngôn ngữ, đã có tên, bài viết | 1. Đổi ngôn ngữ app | Nhãn của app đổi; tên riêng, nội dung người dùng nhập giữ nguyên | P2 | Mọi | Tay | Ngoại lệ |

## 02. Định dạng theo khu vực

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CLC-0201 | Số, tiền theo khu vực | Đổi khu vực máy (Việt Nam, Mỹ, Đức); app hiện số theo khu vực máy | 1. Xem số lớn, số thập phân, tiền | Dấu phân cách đúng khu vực của máy | P2 | Mọi | Tay | Unicode CLDR |
| CLC-0202 | Ngày theo khu vực | Đổi khu vực máy (Việt Nam, Mỹ, Đức); app hiện ngày theo khu vực máy | 1. Xem ngày | Thứ tự ngày / tháng / năm đúng khu vực của máy | P2 | Mọi | Tay | |
| CLC-0203 | Số nhiều theo ngôn ngữ | Ngôn ngữ có quy tắc số nhiều (tiếng Anh, tiếng Nga) | 1. Xem bộ đếm 0, 1, 2, 5 | Đúng dạng số ít / số nhiều | P3 | Mọi | Tay | Unicode CLDR – plural rules |
| CLC-0204 | Khu vực ảnh hưởng nội dung | Tính năng theo vùng (giá, nội dung, pháp lý) | 1. Đổi vùng tài khoản / máy | Nội dung theo vùng đúng thiết kế | P3 | Mọi | Tay | |
| CLC-0205 | Số, tiền khi app chỉ dùng một định dạng | Đổi khu vực máy (Việt Nam, Mỹ, Đức); app chỉ dùng một định dạng số, tiền | 1. Xem số lớn, số thập phân, tiền | Dấu phân cách theo định dạng của app, không đổi theo khu vực của máy | P2 | Mọi | Tay | Liên quan CLC-0201 |
| CLC-0206 | Ngày khi app chỉ dùng một định dạng | Đổi khu vực máy (Việt Nam, Mỹ, Đức); app chỉ dùng một định dạng ngày | 1. Xem ngày | Thứ tự ngày / tháng / năm theo định dạng của app, không đổi theo khu vực của máy | P2 | Mọi | Tay | Liên quan CLC-0202 |

## Chạy lại trên ma trận máy

Chạy lại ở từng ngôn ngữ app hỗ trợ (và ít nhất một ngôn ngữ chữ dài như tiếng Đức nếu có):
- UTX-0401, UTX-0403 (không còn chữ chưa dịch, chữ dài không vỡ)
- UTY-0204 (phông chữ ngôn ngữ khác)
- UER-0303, FPU-0202 (lỗi, thông báo đúng ngôn ngữ)
