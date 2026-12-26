# Mất mạng, có lại mạng, máy chủ lỗi (Network recovery)

[English](../../../../testcase/catalog/reliability/network_recovery.md) · *Tiếng Việt*

Khía cạnh: Ổn định và phục hồi (R) · Mã: RNW · Liên quan: DSY (đồng bộ offline), UER-02 (màn lỗi), CNW (loại mạng), ULD-04 (tải lâu)
Kiểm app khi mạng mất, chập chờn, có lại; máy chủ trả lỗi, chậm, đứt kết nối giữa chừng.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Cách gây lỗi: chế độ máy bay, tắt Wi-Fi, giới hạn băng thông (Network Link Conditioner, công cụ nhà phát triển của trình duyệt); máy chủ lỗi chỉ gây trên DEV.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Mất mạng |
| 02 | Có lại mạng |
| 03 | Mạng chập chờn, chậm |
| 04 | Máy chủ lỗi |

## 01. Mất mạng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RNW-0101 | Mất mạng khi đang tải danh sách | Đang tải | 1. Tắt mạng | Dừng tải, báo lỗi có thử lại; dữ liệu đã có còn | P1 | Mọi | Tay | Liên quan ULD-0402 |
| RNW-0102 | Mất mạng khi đang gửi | Bấm gửi | 1. Tắt mạng ngay | Báo không gửi được / xếp hàng (đúng thiết kế); dữ liệu không mất | P0 | Mọi | Tay | Liên quan DSY |
| RNW-0103 | Có dấu hiệu đang offline | Mất mạng | 1. Quan sát app | Có dấu hiệu offline (đúng thiết kế); thao tác cần mạng báo rõ | P2 | Mọi | Tay | |

## 02. Có lại mạng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RNW-0201 | Có mạng lại thì tải lại được | Đang ở màn lỗi mạng | 1. Bật mạng | Tự tải lại, hoặc nút thử lại hoạt động | P1 | Mọi | Tay | |
| RNW-0202 | Thời gian thực nối lại | Màn chat / trực tiếp | 1. Tắt mạng 2. Bật lại | Nối lại, nhận đủ dữ liệu bỏ lỡ (như DSY-0304) | P1 | Mọi | Tay | |
| RNW-0203 | Phiên vẫn còn sau khi có mạng | Mất mạng lâu | 1. Bật mạng | Không bị đăng xuất vô lý | P2 | Mọi | Tay | Liên quan SSS |

## 03. Mạng chập chờn, chậm

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RNW-0301 | Bật tắt mạng liên tục | Đang dùng | 1. Bật / tắt mạng nhiều lần trong 30 giây | Không crash, không trùng dữ liệu, không thông báo lỗi dồn dập | P2 | Mọi | Tay | Liên quan UER-0205 |
| RNW-0302 | Mạng rất chậm | Băng thông thấp, độ trễ cao | 1. Dùng luồng chính | Có dấu hiệu tải, hết thời gian chờ thì báo, không treo | P1 | Mọi | Tay | |
| RNW-0303 | Đổi Wi-Fi sang di động giữa chừng | Đang tải / gửi | 1. Ra khỏi vùng Wi-Fi | Tải / gửi không phải làm lại từ đầu; không mất dữ liệu | P2 | Android, iOS | Tay-máy thật | Liên quan CNW-0103 |

## 04. Máy chủ lỗi

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RNW-0402 | Máy chủ không trả lời (quá thời gian) | Máy chủ treo | 1. Thao tác | Hết thời gian chờ thì báo, không quay mãi | P1 | Mọi | Tay | |
