# Vòng đời app (Lifecycle)

[English](../../../../testcase/catalog/reliability/lifecycle.md) · *Tiếng Việt*

Khía cạnh: Ổn định và phục hồi (R) · Mã: RLC · Liên quan: IKB-07 (bàn phím khi xuống nền), RRS (khôi phục khi bị thu hồi), RIR (gián đoạn), RAU (âm thanh), FPU (thông báo)
Kiểm app khi xuống nền, quay lại, khoá máy, chuyển app; thao tác dở khi xuống nền; nhận sự kiện khi app ở nền hoặc đã tắt.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Xuống nền, quay lại |
| 02 | Khoá máy |
| 03 | Thao tác dở khi xuống nền |
| 04 | Sự kiện khi app ở nền / đã tắt |

## 01. Xuống nền, quay lại

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RLC-0101 | Quay lại ngay giữ nguyên | Đang ở màn bất kỳ, có dữ liệu nhập | 1. Xuống nền 2. Quay lại ngay | Đúng màn, đúng dữ liệu nhập, đúng vị trí cuộn | P0 | Android, iOS | Tay | |
| RLC-0102 | Quay lại sau vài giờ | App ở nền lâu | 1. Quay lại | Về đúng màn đang xem; app tự khoá sau một thời gian thì về màn khoá; dữ liệu làm mới | P1 | Android, iOS | Tay-máy thật | Liên quan SSS |
| RLC-0103 | Chuyển app nhanh nhiều lần | App đang mở | 1. Chuyển qua lại nhanh 5 lần | Không crash, không kẹt bàn phím / lớp phủ | P2 | Android, iOS | Tay-máy thật | Liên quan IKB-0704 |
| RLC-0104 | Dữ liệu làm mới khi quay lại | Dữ liệu đổi trong lúc app ở nền | 1. Quay lại | Cập nhật (tự động / kéo làm mới, đúng thiết kế) | P2 | Mọi | Tay | |
| RLC-0105 | Web: chuyển tab, thu nhỏ cửa sổ | Web | 1. Sang tab khác lâu rồi quay lại 2. Thu nhỏ cửa sổ lâu rồi mở lại | Kết nối thời gian thực nối lại, dữ liệu cập nhật, không lỗi | P2 | Web | Tay | |

## 02. Khoá máy

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RLC-0201 | Khoá rồi mở khoá | App đang mở | 1. Khoá máy 2. Mở khoá | Mở khoá về đúng màn; dữ liệu đang nhập, vị trí cuộn còn; không bị đăng xuất | P1 | Android, iOS | Tay-máy thật | |
| RLC-0202 | Khoá máy khi đang phát / đếm giờ | Đang phát âm thanh / đếm ngược | 1. Khoá máy | Đúng thiết kế (tiếp tục / dừng); mở khoá thấy đúng trạng thái | P1 | Android, iOS | Tay-máy thật | Liên quan RAU |
| RLC-0203 | Màn không tự tắt khi cần | Màn cần sáng liên tục (xem video, gọi, thiền) | 1. Để yên quá thời gian tự tắt màn | Màn giữ sáng (đúng thiết kế); rời màn thì về bình thường | P2 | Android, iOS | Tay-máy thật | |

## 03. Thao tác dở khi xuống nền

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RLC-0301 | Đang gửi thì xuống nền | Bấm gửi, ngay lập tức xuống nền | 1. Quay lại sau vài giây | Gửi xong / tiếp tục / báo lỗi rõ; không mất, không trùng | P1 | Android, iOS | Tay-máy thật | Liên quan RCN |
| RLC-0302 | Đang tải lên tệp lớn thì xuống nền | Đang tải lên | 1. Xuống nền 2. Quay lại | Đúng thiết kế (tiếp tục ở nền / tạm dừng / báo) | P1 | Android, iOS | Tay-máy thật | Liên quan RCN |
| RLC-0303 | Đang ghi âm / quay thì xuống nền | Đang ghi | 1. Xuống nền | Đúng thiết kế (dừng và giữ bản ghi / tiếp tục); không mất dữ liệu | P1 | Android, iOS | Tay-máy thật | Liên quan RAU |
| RLC-0304 | Có dialog / bàn phím / sheet khi xuống nền | Lớp đang mở | 1. Xuống nền 2. Quay lại | Dialog, sheet vẫn mở, nội dung đã nhập còn; bàn phím và lớp phủ không kẹt | P1 | Android, iOS | Tay-máy thật | |

## 04. Sự kiện khi app ở nền / đã tắt

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RLC-0402 | Cuộc gọi đến khi app tắt, máy khoá | App bị tắt, máy khoá | 1. Nhờ người khác gọi tới tài khoản này trong app | Hiện màn cuộc gọi đến / đổ chuông đúng chuẩn hệ điều hành | P0 | Android, iOS | Tay-máy thật | |
| RLC-0403 | Tác vụ nền định kỳ | App có đồng bộ nền | 1. Để app ở nền lâu, bật Doze / tiết kiệm pin | Tác vụ chạy đúng giới hạn hệ điều hành; không hao pin bất thường | P3 | Android, iOS | Tay-máy thật | Liên quan PBT |
