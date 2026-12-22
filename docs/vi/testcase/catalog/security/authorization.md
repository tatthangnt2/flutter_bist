# Phân quyền (Authorization)

[English](../../../../testcase/catalog/security/authorization.md) · *Tiếng Việt*

Khía cạnh: Bảo mật (S) · Mã: SAZ · Liên quan: FIN-0104 (không đủ quyền), FUP-0204, FDL-0204 (sửa, xoá của người khác), FDT-0202 (xem bản ghi không có quyền), FRU-0301 (quy tắc theo vai trò), SAP (API)
Kiểm người dùng chỉ làm được việc mình có quyền: theo vai trò, theo chủ sở hữu, theo trạng thái chặn / riêng tư; kiểm ở máy chủ, không chỉ ẩn nút.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Ca gọi thẳng API chỉ làm trên máy chủ DEV với tài khoản thử.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Quyền theo vai trò |
| 02 | Truy cập dữ liệu của người khác |
| 03 | Quyền đổi khi đang dùng |

## 01. Quyền theo vai trò

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SAZ-0101 | Mỗi chức năng kiểm quyền ở máy chủ | Danh sách chức năng cần quyền | 1. Gọi API của chức năng bằng tài khoản không đủ quyền (DEV) | Bị từ chối (403), không chỉ dựa vào việc ẩn nút ở app | P0 | Mọi | Cần chuyên gia | |
| SAZ-0102 | Ma trận vai trò × chức năng | Nhiều vai trò | 1. Đăng nhập từng vai trò 2. Thử từng chức năng | Đúng ma trận quyền trong tài liệu | P1 | Mọi | Tay | |
| SAZ-0103 | Chức năng ẩn danh chỉ là chức năng công khai | Danh sách API không cần đăng nhập | 1. Rà danh sách 2. Gọi từng API không token (DEV) | Chỉ API công khai theo thiết kế trả dữ liệu; không lộ dữ liệu cá nhân, không có thao tác ghi / tốn chi phí | P0 | Mọi | Cần chuyên gia | |
| SAZ-0104 | Mặc định là chặn | Endpoint mới chưa gắn quyền | 1. Gọi không token | Bị từ chối (máy chủ có chính sách mặc định yêu cầu đăng nhập) | P1 | Mọi | Cần chuyên gia | OWASP ASVS 4.0 V4 |

## 02. Truy cập dữ liệu của người khác

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SAZ-0201 | Đổi mã bản ghi để xem của người khác (IDOR) | Biết mã bản ghi của tài khoản B | 1. Đăng nhập A 2. Mở URL / deep link / gọi API với mã của B | Bị từ chối | P0 | Mọi | Tay, Cần chuyên gia | OWASP WSTG – IDOR |
| SAZ-0202 | Đổi mã người dùng trong yêu cầu ghi | Yêu cầu sửa có mã người dùng | 1. Gửi yêu cầu sửa với mã người dùng khác (DEV) | Máy chủ dùng người đang đăng nhập, không theo mã gửi lên | P0 | Mọi | Cần chuyên gia | |
| SAZ-0203 | Tra dữ liệu cá nhân theo mã định danh | Chức năng tra theo CCCD / số điện thoại / email | 1. Tra mã của người khác | Cần xác thực và chỉ trả dữ liệu của chính mình | P0 | Mọi | Tay, Cần chuyên gia | |
| SAZ-0204 | Tệp đính kèm riêng tư | Link tệp của bản ghi riêng tư | 1. Mở link tệp khi chưa đăng nhập / bằng tài khoản khác | Bị từ chối, hoặc link có hạn và không đoán được | P1 | Mọi | Tay | |
| SAZ-0205 | Người bị chặn không xem, không liên hệ được | A chặn B | 1. B tìm, xem hồ sơ, nhắn tin, bình luận A | Đúng thiết kế chặn | P1 | Mọi | Tay | Liên quan SPV |

## 03. Quyền đổi khi đang dùng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SAZ-0301 | Bị gỡ quyền khi đang mở chức năng | Quản trị gỡ quyền của người đang dùng | 1. Người đó thao tác tiếp | Bị từ chối ở lần gọi kế; giao diện cập nhật | P1 | Mọi | Tay | Liên quan DCF-0203 |
| SAZ-0302 | Được cấp quyền mới | Quản trị cấp thêm quyền | 1. Người đó làm mới / mở lại | Thấy chức năng mới (đúng thiết kế, không cần đăng nhập lại nếu thiết kế vậy) | P2 | Mọi | Tay | |
| SAZ-0303 | Rời nhóm / bị xoá khỏi nhóm | Thành viên nhóm kín | 1. Bị xoá khỏi nhóm 2. Mở nội dung nhóm | Không xem được nội dung mới; link cũ bị từ chối | P1 | Mọi | Tay | |
