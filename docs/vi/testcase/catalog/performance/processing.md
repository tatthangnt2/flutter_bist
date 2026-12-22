# Tốc độ xử lý (Processing)

[English](../../../../testcase/catalog/performance/processing.md) · *Tiếng Việt*

Khía cạnh: Hiệu năng (P) · Mã: PPR · Liên quan: PRS-0201 (xử lý chạy nền), ULD-03 (tiến trình), DIE-0205 (xuất nhiều dữ liệu), DCV-0301 (nén ảnh)
Đo thời gian các xử lý nặng trên máy và máy chủ: nén, đổi cỡ ảnh / video, mã hoá, nhập / xuất tệp, tính toán lớn.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Xử lý trên máy |
| 02 | Xử lý trên máy chủ |

## 01. Xử lý trên máy

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PPR-0101 | Nén / đổi cỡ nhiều ảnh trước khi gửi | Chọn tối đa số ảnh, ảnh độ phân giải cao | 1. Gửi, đo thời gian xử lý | Dưới ngưỡng dự án; có tiến trình | P2 | Mọi | Tay-máy thật | |
| PPR-0102 | Xử lý video trước khi gửi | Video dài gần giới hạn | 1. Gửi | Dưới ngưỡng; có tiến trình; huỷ được | P2 | Android, iOS | Tay-máy thật | |
| PPR-0103 | Mã hoá / giải mã tin, tệp | Tin / tệp mã hoá đầu cuối | 1. Mở hội thoại dài, tệp lớn | Giải mã không làm khựng giao diện, thời gian chấp nhận được | P2 | Mọi | Tay-máy thật | |
| PPR-0104 | Web: xử lý trên trình duyệt | Web, máy tính tầm thấp | 1. Thực hiện xử lý nặng | Không treo tab | P3 | Web | Tay | |

## 02. Xử lý trên máy chủ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PPR-0201 | Xuất báo cáo / tệp lớn | Dữ liệu nhiều (DEV) | 1. Xuất, đo thời gian | Dưới ngưỡng; quá lâu thì chạy nền và báo khi xong | P2 | Mọi | Tay | |
| PPR-0202 | Nhập tệp lớn | Tệp nhiều dòng | 1. Nhập, đo thời gian | Dưới ngưỡng; có tiến trình | P2 | Mọi | Tay | |
| PPR-0203 | Tác vụ máy chủ chạy lâu có thời gian chờ đúng | Tác vụ xử lý lâu (tạo nhạc, chuyển định dạng) | 1. Gửi yêu cầu | Có trạng thái đang xử lý, thời gian dự kiến; app không hết thời gian chờ sớm | P2 | Mọi | Tay | |
