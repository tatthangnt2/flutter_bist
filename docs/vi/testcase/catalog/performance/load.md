# Chịu tải, tải cao (Load)

[English](../../../../testcase/catalog/performance/load.md) · *Tiếng Việt*

Khía cạnh: Hiệu năng (P) · Mã: PLT · Liên quan: SAB (giới hạn tần suất), DDU-0103 (tạo trùng cùng lúc), SAP-0203 (giới hạn cỡ trang)
Kiểm máy chủ khi nhiều người dùng cùng lúc: tải thường, tăng đột ngột, quá tải; app xử lý đúng khi máy chủ chậm hoặc từ chối vì quá tải.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Chỉ chạy trên máy chủ DEV / staging, do dev / ops dùng công cụ kiểm tải (vd. k6); không chạy trên Production.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Kiểu tải |
| 02 | App khi máy chủ quá tải |

## 01. Kiểu tải

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PLT-0101 | Tải thường theo số người dự kiến | Kịch bản luồng chính, số người dùng đồng thời dự kiến | 1. Chạy 15 phút | Thời gian phản hồi p95 dưới ngưỡng, không lỗi | P2 | Mọi | Cần chuyên gia | |
| PLT-0102 | Tăng đột ngột | Tải tăng gấp nhiều lần trong vài giây (sự kiện, gửi thông báo hàng loạt) | 1. Chạy | Không sập; trở lại bình thường sau đợt tăng | P2 | Mọi | Cần chuyên gia | |
| PLT-0103 | Tìm giới hạn (quá tải) | Tăng tải dần | 1. Chạy tới khi lỗi | Biết ngưỡng; khi quá tải thì từ chối có kiểm soát (429 / 503), không hỏng dữ liệu | P3 | Mọi | Cần chuyên gia | |
| PLT-0104 | Nhiều người cùng ghi một dữ liệu | Nhiều người cùng thích / bình luận / đăng ký một mục | 1. Chạy đồng thời | Bộ đếm, dữ liệu đúng, không trùng, không mất | P2 | Mọi | Cần chuyên gia | Liên quan DIT, DDU |

## 02. App khi máy chủ quá tải

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| PLT-0201 | Máy chủ trả 429 / 503 | Máy chủ DEV giả lập quá tải | 1. Thao tác trên app | Báo bận, thử lại sau (tôn trọng Retry-After nếu có); không gửi lại dồn dập | P2 | Mọi | Tay | Liên quan PNW-0105 |
| PLT-0202 | Kết nối thời gian thực khi nhiều người | Phòng chat / trực tiếp đông người (DEV) | 1. Tham gia, gửi tin | Tin tới đủ, độ trễ chấp nhận được | P3 | Mọi | Cần chuyên gia | |
