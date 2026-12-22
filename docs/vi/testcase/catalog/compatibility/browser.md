# Trình duyệt (Browser)

[English](../../../../testcase/catalog/compatibility/browser.md) · *Tiếng Việt*

Khía cạnh: Tương thích (C) · Mã: CBR · Liên quan: CPL (nền tảng), RIN-0204 (web tải lần đầu), DCH-02 (bản mới triển khai), RAU-0305 (chặn tự phát), IKB-1007 (bàn phím web di động)
Kiểm điều riêng của trình duyệt: Chrome, Safari, Firefox, Edge; Safari trên iOS / iPadOS; chế độ riêng tư; chặn cookie, quảng cáo; trình duyệt nhúng trong app khác.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Trình duyệt chính |
| 02 | Chế độ và cài đặt trình duyệt |
| 03 | Trình duyệt nhúng, web trên điện thoại |

## 01. Trình duyệt chính

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CBR-0101 | Chrome, Edge bản mới | Máy tính | 1. Tải trang, chạy luồng chính | Tải được, không lỗi console chặn chức năng | P0 | Web | Tay | MDN – Cross browser testing |
| CBR-0102 | Safari macOS | Mac | 1. Tải trang, chạy luồng chính | Tải được; phông, cuộn, tải tệp lên và xuống, âm thanh hoạt động | P1 | Web | Tay | |
| CBR-0103 | Safari iPad, iPhone | iPad / iPhone | 1. Tải trang | Qua được màn khởi động, không kẹt ở logo; chạy luồng chính | P0 | Web | Tay-máy thật | |
| CBR-0104 | Firefox | Máy tính | 1. Chạy luồng chính | Tải được, chạy đúng (đúng mức hỗ trợ đã chọn) | P2 | Web | Tay | |
| CBR-0105 | Trình duyệt cũ / không hỗ trợ | Bản trình duyệt dưới mức hỗ trợ | 1. Mở trang | Báo trình duyệt không hỗ trợ, gợi ý cập nhật; không trang trắng | P3 | Web | Tay | Can I use |

## 02. Chế độ và cài đặt trình duyệt

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CBR-0201 | Chế độ riêng tư / ẩn danh | Cửa sổ riêng tư | 1. Đăng nhập, dùng | Chạy được; đóng cửa sổ thì phiên mất (đúng thiết kế) | P2 | Web | Tay | |
| CBR-0202 | Chặn cookie bên thứ ba, chặn theo dõi | Bật chặn | 1. Đăng nhập (kể cả qua mạng xã hội), dùng | Chạy được, hoặc báo cần cho phép cookie để dùng | P2 | Web | Tay | |
| CBR-0203 | Trình chặn quảng cáo | Bật trình chặn | 1. Dùng | Chức năng chính không bị chặn nhầm | P3 | Web | Tay | |
| CBR-0204 | Quyền của trình duyệt (thông báo, camera, micro, vị trí) | Lần đầu xin quyền | 1. Cho phép / chặn | Đúng như quyền hệ điều hành; chặn thì báo cách mở lại trong cài đặt trình duyệt | P2 | Web | Tay | Liên quan SOP |
| CBR-0205 | Nhiều tab cùng mở app | Hai tab cùng tài khoản | 1. Thao tác ở tab A 2. Xem tab B | Không lỗi phiên; dữ liệu cập nhật đúng thiết kế | P2 | Web | Tay | |

## 03. Trình duyệt nhúng, web trên điện thoại

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CBR-0301 | Mở link trong trình duyệt của Zalo, Facebook | Gửi link qua Zalo / Facebook | 1. Mở link trong app đó | Trang chạy; đăng nhập, tải tệp xuống được, hoặc có nút mở bằng trình duyệt ngoài | P2 | Web | Tay-máy thật | |
| CBR-0302 | Chrome trên Android | Điện thoại Android | 1. Chạy luồng chính bằng cảm ứng | Chạy đúng; thanh địa chỉ ẩn / hiện không làm lệch bố cục | P1 | Web | Tay-máy thật | |
| CBR-0303 | Chạm ô nhập không phóng trang | Web trên điện thoại | 1. Chạm ô nhập | Trang không tự phóng to lệch (cỡ chữ ô đủ lớn) | P2 | Web | Tay-máy thật | |

## Chạy lại trên ma trận máy

Chạy lại các ca sau trên Chrome, Safari (macOS, iPad, iPhone), Firefox, Edge:
- INV-0501, INV-0502, INV-0503 (URL, lùi / tiến, tải lại)
- IPT-0101, IPT-0103 (con lăn, cuộn ngang)
- DCH-0201 (bản mới triển khai)
- IKB-1007 (bàn phím web di động), RAU-0305 (chặn tự phát)
