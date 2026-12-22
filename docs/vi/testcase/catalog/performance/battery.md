# Pin (Battery)

[English](../../../../testcase/catalog/performance/battery.md) · *Tiếng Việt*

Khía cạnh: Hiệu năng (P) · Mã: PBT · Liên quan: PCP (CPU), RLC-0403 (tác vụ nền), RAU-0103 (phát lâu), RRL-03 (tiết kiệm pin)
Đo mức hao pin: app ở nền, dùng tính năng chính, dùng GPS / camera / màn sáng; không giữ phần cứng khi không cần.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Đo trên máy thật, pin đầy, độ sáng cố định; ghi phần trăm pin trước và sau.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Hao pin |
| 02 | Giữ phần cứng |

## 01. Hao pin

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PBT-0101 | App ở nền 1 giờ | Đã đăng nhập, app ở nền | 1. Để 1 giờ 2. Xem mức pin của app trong cài đặt | Hao rất ít; app không đứng đầu danh sách dùng pin | P1 | Android, iOS | Tay-máy thật | Android vitals – excessive wakeups |
| PBT-0102 | Dùng tính năng chính 30 phút | Pin đầy | 1. Dùng luồng chính 30 phút | Mức hao chấp nhận được, ngang app cùng loại | P2 | Android, iOS | Tay-máy thật | |
| PBT-0103 | Tính năng nặng (gọi video, 3D) | Pin đầy | 1. Dùng 15 phút | Mức hao chấp nhận được; không nóng quá (liên quan PCP-0201) | P3 | Android, iOS | Tay-máy thật | |

## 02. Giữ phần cứng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PBT-0201 | Không giữ màn sáng khi không cần | Rời màn cần giữ sáng | 1. Để yên | Màn tự tắt theo cài đặt máy | P2 | Android, iOS | Tay-máy thật | Liên quan RLC-0203 |
| PBT-0202 | GPS, camera, micro tắt khi rời | Đã dùng vị trí / camera / micro | 1. Rời tính năng 2. Xem biểu tượng hệ thống | Đèn / biểu tượng đang dùng tắt | P1 | Android, iOS | Tay-máy thật | |
| PBT-0203 | Không đánh thức máy liên tục | App có đồng bộ nền | 1. Xem số lần đánh thức / tác vụ nền | Trong giới hạn hệ điều hành | P3 | Android | Công cụ | |
