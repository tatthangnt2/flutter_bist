# Loại mạng (Network type)

[English](../../../../testcase/catalog/compatibility/network_type.md) · *Tiếng Việt*

Khía cạnh: Tương thích (C) · Mã: CNW · Liên quan: RNW (mất mạng, chập chờn, máy chủ lỗi), PNW (dùng dữ liệu), PLD (tốc độ tải)
Kiểm điều riêng của loại mạng: Wi-Fi, 4G / 5G, 3G chậm, Wi-Fi cần đăng nhập, VPN / proxy, mạng chặn tên miền, IPv6. Mất mạng, chập chờn ở `reliability/network_recovery.md`.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Loại kết nối |
| 02 | Mạng có điều kiện đặc biệt |

## 01. Loại kết nối

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CNW-0101 | Mạng di động 4G / 5G | Tắt Wi-Fi | 1. Chạy luồng chính, tải ảnh, video | Chạy đúng; ảnh, video theo chất lượng thiết kế cho mạng di động | P1 | Android, iOS | Tay-máy thật | |
| CNW-0102 | Mạng chậm kiểu 3G | Giới hạn băng thông kiểu 3G | 1. Chạy luồng chính | Dùng được; có dấu hiệu tải; hết thời gian chờ thì báo | P2 | Mọi | Tay | Network Link Conditioner, công cụ trình duyệt |
| CNW-0103 | Chuyển Wi-Fi ↔ di động khi đang tải, đang gọi | Đang tải tệp lên hoặc xuống / đang gọi video | 1. Ra khỏi vùng Wi-Fi | Tải / gọi không phải làm lại từ đầu; không mất dữ liệu | P2 | Android, iOS | Tay-máy thật | |
| CNW-0104 | Hạn chế dùng dữ liệu di động cho app | Tắt dữ liệu di động cho riêng app | 1. Mở app khi chỉ có mạng di động | Báo không có mạng rõ ràng, không treo | P3 | Android, iOS | Tay-máy thật | |

## 02. Mạng có điều kiện đặc biệt

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| CNW-0201 | Wi-Fi cần đăng nhập (captive portal) | Wi-Fi quán / khách sạn chưa đăng nhập | 1. Mở app | Báo không có mạng / lỗi rõ, không hiểu nhầm trang đăng nhập Wi-Fi là dữ liệu | P3 | Android, iOS | Tay-máy thật | |
| CNW-0202 | VPN, proxy | Bật VPN / proxy công ty | 1. Chạy luồng chính | Chạy đúng; nếu bị chặn thì báo lỗi rõ | P2 | Mọi | Tay | |
| CNW-0203 | Mạng chặn tên miền bên thứ ba | Mạng chặn dịch vụ phụ (phông, bản đồ, thống kê) | 1. Mở app | Chức năng chính vẫn chạy | P3 | Mọi | Tay | |
| CNW-0204 | Mạng chỉ IPv6 | Mạng chỉ IPv6 (yêu cầu của App Store) | 1. Chạy luồng chính | Kết nối được máy chủ | P2 | iOS | Cần chuyên gia | Apple – IPv6 |

## Chạy lại trên ma trận máy

Chạy lại trên Wi-Fi, 4G, mạng chậm kiểu 3G:
- RNW-0101, RNW-0102, RNW-0201 (mất / có lại mạng)
- PLD (tốc độ tải dữ liệu)
