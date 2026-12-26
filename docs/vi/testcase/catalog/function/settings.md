# Cài đặt của người dùng (Settings)

[English](../../../../testcase/catalog/function/settings.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FST · Liên quan: DST-0103 (lưu cài đặt), UCO-0205 (chế độ sáng / tối của app), FPU-0302 (tắt thông báo), CLC (ngôn ngữ), SPV (quyền riêng tư)
Kiểm cài đặt người dùng tự chỉnh: áp dụng ngay ở mọi nơi liên quan, lưu lại qua tắt app / đăng nhập lại / đổi máy, khôi phục mặc định, đúng nền tảng.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Áp dụng cài đặt |
| 02 | Lưu, khôi phục, nền tảng |

## 01. Áp dụng cài đặt

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FST-0101 | Áp dụng ngay ở mọi nơi | Màn cài đặt không có nút Lưu (công tắc, kiểu huy hiệu, ngôn ngữ, cỡ chữ của app) | 1. Đổi một cài đặt 2. Xem các màn liên quan | Áp dụng ngay ở mọi màn liên quan, không cần bấm Lưu | P1 | Mọi | Tay | |
| FST-0102 | Cài đặt áp dụng cho thông báo, máy chủ | Cài đặt ảnh hưởng phía máy chủ (nhận thông báo, quyền riêng tư) | 1. Đổi 2. Kiểm từ tài khoản khác / thông báo | Áp dụng đúng phía máy chủ | P1 | Mọi | Tay | Liên quan FPU, SPV |
| FST-0103 | Cài đặt phụ thuộc nhau | Cài đặt con chỉ có tác dụng khi bật cài đặt cha | 1. Tắt cha | Cài đặt con vô hiệu / ẩn, đúng thiết kế | P2 | Mọi | Tay | |
| FST-0104 | Lỗi khi lưu cài đặt | Máy chủ lỗi | 1. Đổi cài đặt | Báo lỗi, trạng thái về như cũ (như UST-0401) | P2 | Mọi | Tay | |
| FST-0105 | Áp dụng khi bấm Lưu | Màn cài đặt có nút Lưu | 1. Đổi một cài đặt, rời màn và chọn bỏ thay đổi, xem các màn liên quan 2. Đổi lại, bấm Lưu, xem các màn liên quan | Chưa bấm Lưu thì không áp dụng; bấm Lưu thì áp dụng ngay ở mọi màn liên quan | P1 | Mọi | Tay | Liên quan FST-0101 |

## 02. Lưu, khôi phục, nền tảng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FST-0201 | Còn sau khi tắt app | Đã đổi | 1. Tắt hẳn, mở lại | Còn | P1 | Mọi | Tay | Liên quan DST-0103 |
| FST-0202 | Còn sau khi đăng nhập lại / đổi máy | Cài đặt lưu trên máy chủ | 1. Đăng xuất, đăng nhập lại 2. Đăng nhập trên máy khác | Cài đặt còn nguyên ở cả hai lần | P2 | Mọi | Tay | |
| FST-0203 | Khôi phục mặc định | Có nút khôi phục | 1. Bấm | Về đúng giá trị mặc định tài liệu | P3 | Mọi | Tay | Liên quan FIN-0201 |
| FST-0204 | Chỉ hiện cài đặt áp dụng cho nền tảng | Cài đặt chỉ có ý nghĩa trên app (lưu trên máy, rung) | 1. Mở cài đặt trên web | Không hiện / vô hiệu tuỳ chọn không áp dụng | P3 | Web | Tay | |
| FST-0205 | Tìm được mục cài đặt | Mục cài đặt cần dùng | 1. Tìm trong màn cài đặt | Có ở chỗ hợp lý; không thiếu mục tài liệu nói có | P2 | Mọi | Tay | |
| FST-0206 | Cài đặt của tài khoản này không áp sang tài khoản khác | Hai tài khoản dùng chung một máy | 1. Tài khoản A đổi cài đặt cá nhân 2. Đăng nhập tài khoản B | B giữ cài đặt của B | P1 | Mọi | Tay | Giáp ngoại lệ |
| FST-0207 | Cài đặt của máy còn sau khi đăng xuất | Đã chọn ngôn ngữ, chế độ sáng tối | 1. Đăng xuất | Màn đăng nhập vẫn dùng ngôn ngữ, chế độ đã chọn | P2 | Mọi | Tay | Ngoại lệ; liên quan SSS-0102 |
