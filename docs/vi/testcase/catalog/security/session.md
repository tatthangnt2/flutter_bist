# Phiên đăng nhập (Session)

[English](../../../../testcase/catalog/security/session.md) · *Tiếng Việt*

Khía cạnh: Bảo mật (S) · Mã: SSS · Liên quan: STK (token), SAU-0204 (đổi mật khẩu huỷ phiên), INV-0106 (Back sau khi đăng xuất), RIN-0301 (phiên hết hạn khi mở app), FPU-0304 (không nhận thông báo sau khi đăng xuất)
Kiểm vòng đời phiên: đăng xuất, hết hạn, làm mới, nhiều máy, tài khoản bị khoá / xoá khi đang đăng nhập.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Đăng xuất |
| 02 | Hết hạn, làm mới phiên |
| 03 | Nhiều máy, tài khoản đổi trạng thái |

## 01. Đăng xuất

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SSS-0101 | Đăng xuất huỷ phiên trên máy chủ | Đã đăng nhập, lưu token cũ (DEV) | 1. Đăng xuất 2. Gọi API bằng token cũ | Token cũ bị từ chối | P0 | Mọi | Cần chuyên gia | OWASP ASVS 4.0 V3 |
| SSS-0102 | Đăng xuất xoá dữ liệu trên máy | Có dữ liệu cache, nháp | 1. Đăng xuất 2. Mở app | Về màn đăng nhập; không còn dữ liệu tài khoản cũ | P0 | Mọi | Tay | Liên quan DST-0303 |
| SSS-0103 | Đăng xuất khi mất mạng | Tắt mạng | 1. Đăng xuất | Trên máy vẫn đăng xuất; máy chủ huỷ phiên khi có mạng / phiên hết hạn (đúng thiết kế) | P2 | Mọi | Tay | |
| SSS-0104 | Web: đăng xuất ở một tab | Hai tab cùng phiên | 1. Đăng xuất ở tab A 2. Thao tác ở tab B | Tab B bị đăng xuất / báo phiên hết | P2 | Web | Tay | |
| SSS-0105 | Đăng xuất khi còn việc chưa gửi | Còn bản nháp hoặc thao tác chờ gửi | 1. Bấm Đăng xuất | Báo trước là sẽ mất, cho quay lại; không xoá lặng lẽ | P1 | Mọi | Tay | Ngoại lệ; liên quan DSY-0102 |
| SSS-0106 | Đăng xuất dừng mọi việc đang chạy | Đang phát nhạc, tải tệp lên, giữ kết nối thời gian thực | 1. Đăng xuất | Mọi việc dừng; không còn tiếng, không còn tải tệp lên, không nhận tin của tài khoản cũ | P1 | Mọi | Tay | Lặp, chậm, lỗi; liên quan FPU-0304 |

## 02. Hết hạn, làm mới phiên

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SSS-0201 | Token truy cập hết hạn khi đang dùng | Token sắp hết hạn (DEV đặt hạn ngắn) | 1. Dùng tới khi hết hạn | Tự làm mới, người dùng không thấy gián đoạn; dữ liệu đang nhập còn | P1 | Mọi | Tay | |
| SSS-0202 | Nhiều yêu cầu cùng lúc khi token hết hạn | Màn gọi nhiều API | 1. Để token hết hạn 2. Mở màn | Chỉ làm mới một lần; các yêu cầu chạy lại đúng | P2 | Mọi | Cần chuyên gia | |
| SSS-0203 | Token làm mới hết hạn | Không dùng app quá thời hạn làm mới | 1. Mở app | Về màn đăng nhập rõ ràng | P1 | Mọi | Tay | |
| SSS-0204 | Hạn phiên hợp lý | Cấu hình phiên | 1. Xem / đo thời hạn token | Phù hợp mức nhạy cảm của app (không sống nhiều ngày với app nhạy cảm) | P2 | Mọi | Cần chuyên gia | |

## 03. Nhiều máy, tài khoản đổi trạng thái

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SSS-0301 | Đăng nhập nhiều máy | Tài khoản trên hai máy | 1. Dùng song song | Đúng thiết kế (cho phép / máy cũ bị đăng xuất) | P2 | Mọi | Tay | |
| SSS-0302 | Xem và đăng xuất các máy khác | Có màn quản lý phiên | 1. Đăng xuất máy B từ máy A | Máy B bị đăng xuất ở lần gọi kế | P2 | Mọi | Tay | |
| SSS-0303 | Tài khoản bị khoá / xoá khi đang đăng nhập | Quản trị khoá tài khoản | 1. Người dùng thao tác tiếp | Bị đăng xuất, báo rõ | P1 | Mọi | Tay | |
| SSS-0304 | Kết quả về sau khi đã đổi tài khoản | Mạng chậm, tài khoản A vừa gọi tải dữ liệu | 1. Đăng xuất, đăng nhập tài khoản B ngay | Dữ liệu của A không hiện, không được lưu vào tài khoản B | P1 | Mọi | Tay | Lặp, chậm, lỗi; liên quan DCH-0103 |
