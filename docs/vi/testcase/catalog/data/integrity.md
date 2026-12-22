# Toàn vẹn, nhất quán (Integrity)

[English](../../../../testcase/catalog/data/integrity.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DIT · Liên quan: FUP (sửa), FDL (xoá), DSY (đồng bộ), UST-0404 (trạng thái giữa các màn), RER (lỗi giữa chừng)
Kiểm cùng một dữ liệu hiện ở nhiều chỗ thì khớp nhau; bản ghi liên quan được xử lý đúng khi bản ghi chính đổi; thao tác lỗi giữa chừng không để dữ liệu nửa vời.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Cùng dữ liệu ở nhiều chỗ |
| 02 | Bản ghi liên quan |
| 03 | Thao tác lỗi giữa chừng |

## 01. Cùng dữ liệu ở nhiều chỗ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DIT-0101 | Đổi một chỗ, các chỗ khác cập nhật | Dữ liệu hiện ở danh sách, chi tiết, tab khác, ô tìm kiếm | 1. Sửa ở chi tiết 2. Xem các chỗ khác | Mọi chỗ hiện giá trị mới | P1 | Mọi | Tay | |
| DIT-0102 | Bộ đếm khớp với danh sách | Bộ đếm (số bình luận, số chưa đọc, huy hiệu) | 1. Thêm / xoá mục 2. So bộ đếm với danh sách | Khớp, cập nhật ngay | P1 | Mọi | Tay | |
| DIT-0103 | Tổng khớp chi tiết | Màn có tổng (tiền, điểm) | 1. Cộng các dòng chi tiết | Bằng tổng hiển thị | P1 | Mọi | Tay | |
| DIT-0104 | Xem trước khớp nội dung | Danh sách có xem trước (tin cuối, tóm tắt) | 1. Sửa / xoá / thu hồi nội dung gốc | Xem trước cập nhật đúng | P2 | Mọi | Tay | |
| DIT-0105 | Tên hiển thị đổi thì mọi nơi đổi | Người dùng đổi tên / ảnh | 1. Đổi 2. Xem bài, bình luận, danh sách cũ | Đúng thiết kế (mọi nơi cập nhật) | P2 | Mọi | Tay | |
| DIT-0106 | Dữ liệu chốt tại thời điểm không đổi theo | Đơn hàng, hoá đơn, lịch sử đã ghi giá, tên lúc đó | 1. Sửa giá hoặc tên ở bản gốc 2. Xem lại đơn cũ | Đơn cũ giữ giá trị lúc chốt | P1 | Mọi | Tay | Ngoại lệ; liên quan DIT-0101 |

## 02. Bản ghi liên quan

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DIT-0201 | Xoá bản ghi cha | Bản ghi có con (bình luận, tệp) | 1. Xoá cha | Con bị xoá / ẩn / giữ đúng thiết kế; không còn mục mồ côi gây lỗi | P1 | Mọi | Tay | Liên quan FDL |
| DIT-0203 | Đổi quan hệ cập nhật hai phía | Theo dõi / bỏ theo dõi, kết bạn | 1. Đổi ở phía A 2. Xem phía B | Hai phía khớp | P2 | Mọi | Tay | |

## 03. Thao tác lỗi giữa chừng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DIT-0301 | Lỗi giữa thao tác nhiều bước | Thao tác nhiều bước (tạo bài + tải ảnh) | 1. Làm mất mạng ở giữa | Không để bài thiếu ảnh / ảnh mồ côi lặng lẽ; báo rõ, có thể thử lại | P1 | Mọi | Tay | Liên quan RCN |
| DIT-0302 | Tắt app giữa lúc lưu | Đang lưu | 1. Tắt hẳn app ngay | Lần mở sau: hoặc đã lưu đủ, hoặc chưa lưu gì, không hỏng | P2 | Android, iOS | Tay-máy thật | Liên quan RCR |
