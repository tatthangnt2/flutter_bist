# Ngày giờ, múi giờ, lịch (Datetime)

[English](../../../../testcase/catalog/data/datetime.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DTZ · Liên quan: IIP-04 (bộ chọn ngày), DVL-0402 (từ ngày / đến ngày), UTX-0503 (hiện ngày giờ), CSY (giờ máy), CLC (định dạng)
Kiểm dữ liệu ngày giờ: ngày hợp lệ / không hợp lệ, các mốc đặc biệt, múi giờ, giờ máy sai, thời gian tương đối, hẹn giờ và hết hạn.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Ngày hợp lệ, không hợp lệ |
| 02 | Mốc đặc biệt |
| 03 | Múi giờ, giờ máy |
| 04 | Hẹn giờ, hết hạn, thời gian tương đối |

## 01. Ngày hợp lệ, không hợp lệ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DTZ-0101 | Ngày không tồn tại | Ô ngày gõ tay | 1. Nhập 30/02, 31/04 | Báo sai | P2 | Mọi | Tay, BIST | |
| DTZ-0102 | Năm nhuận | Ô ngày gõ tay | 1. Nhập 29/02 năm nhuận và năm không nhuận | Năm nhuận nhận, năm thường báo sai | P2 | Mọi | Tay | |
| DTZ-0103 | Ngày quá khứ / tương lai theo quy tắc | Ngày sinh, ngày hẹn | 1. Nhập ngày tương lai cho ngày sinh 2. Ngày quá khứ cho lịch hẹn | Bị chặn theo quy tắc nghiệp vụ | P1 | Mọi | Tay | Liên quan FRU |
| DTZ-0104 | Ngày lưu và đọc lại đúng | Bản ghi có ngày | 1. Lưu 2. Đọc lại ở máy khác / web | Cùng ngày, không lệch một ngày | P0 | Mọi | Tay | Liên quan DTZ-03 |

## 02. Mốc đặc biệt

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DTZ-0201 | Nửa đêm, cuối ngày | Dữ liệu tạo lúc 23:59 và 00:00 | 1. Tạo / xem | Thuộc đúng ngày; thống kê theo ngày đúng | P1 | Mọi | Tay | |
| DTZ-0202 | Cuối tháng, cuối năm | Dữ liệu ngày 31/12, lặp hằng tháng ngày 31 | 1. Tạo / xem / lặp | Chuyển tháng, năm đúng; lặp ngày 31 sang tháng 30 ngày đúng quy tắc | P2 | Mọi | Tay | |
| DTZ-0203 | Đầu tuần theo khu vực | Lịch tuần | 1. Xem lịch | Ngày đầu tuần đúng thiết kế / khu vực | P3 | Mọi | Tay | Liên quan CLC |
| DTZ-0204 | Lịch âm (nếu có) | Tính năng lịch âm | 1. Đổi một số ngày dương sang âm, có tháng nhuận | Kết quả đúng với lịch âm chuẩn | P2 | Mọi | Tay | |

## 03. Múi giờ, giờ máy

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DTZ-0301 | Giờ hiện theo múi giờ máy | Dữ liệu từ máy chủ | 1. Xem giờ ở máy múi giờ +7 và múi giờ khác | Hiện đúng giờ địa phương của máy | P1 | Mọi | Tay | ISO 8601 |
| DTZ-0302 | Đổi múi giờ khi app đang mở | App đang mở | 1. Đổi múi giờ máy 2. Quay lại | Giờ cập nhật đúng | P2 | Android, iOS | Tay | |
| DTZ-0303 | Giờ mùa hè | Múi giờ có giờ mùa hè | 1. Xem / hẹn giờ quanh ngày chuyển giờ | Không lệch / lặp giờ | P3 | Mọi | Tay | IANA tz |
| DTZ-0304 | Giờ máy sai | Tắt tự động chỉnh giờ, đặt sai vài giờ / ngày | 1. Tạo bản ghi, xem danh sách, đăng nhập | Thời gian tạo lấy theo máy chủ; sắp xếp đúng; đăng nhập / OTP không lỗi khó hiểu | P2 | Mọi | Tay | Liên quan CSY |
| DTZ-0305 | Định dạng 12 / 24 giờ | Máy đặt 12 giờ / 24 giờ | 1. Xem giờ trong app | Theo cài đặt máy (đúng thiết kế) | P3 | Mọi | Tay | |

## 04. Hẹn giờ, hết hạn, thời gian tương đối

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DTZ-0401 | Hẹn giờ chạy đúng giờ | Tính năng hẹn giờ (đăng bài, nhắc) | 1. Hẹn sau vài phút | Chạy đúng giờ (sai số chấp nhận được) | P1 | Mọi | Tay | |
| DTZ-0402 | Hẹn giờ quá gần, quá xa | Tính năng hẹn giờ (đăng bài, nhắc) | 1. Hẹn quá gần 2. Quá xa giới hạn | Báo đúng giới hạn | P2 | Mọi | Tay | Liên quan DBV |
| DTZ-0403 | Hết hạn đúng lúc | Dữ liệu có hạn (mã, phiên, ưu đãi) | 1. Dùng trước, đúng, sau hạn | Trước hạn: dùng được; đúng lúc hết hạn và sau đó: báo hết hạn | P1 | Mọi | Tay | Liên quan FRU |
| DTZ-0404 | Thời gian tương đối cập nhật | Hiện "vừa xong", "5 phút trước" | 1. Để màn mở vài phút | Cập nhật đúng; quá mốc chuyển sang ngày giờ cụ thể (đúng thiết kế) | P3 | Mọi | Tay | |
| DTZ-0405 | Đếm ngược đúng sau khi xuống nền | Đang đếm ngược (gửi lại mã, hẹn giờ) | 1. Xuống nền hoặc khoá máy 30 giây 2. Quay lại | Số còn lại đúng theo giờ thật, đã trừ 30 giây | P1 | Android, iOS | Tay-máy thật | Lặp, chậm, lỗi; liên quan RLC-0202 |
