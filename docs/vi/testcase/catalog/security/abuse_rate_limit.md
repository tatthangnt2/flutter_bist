# Chống lạm dụng, giới hạn tần suất (Abuse, rate limit)

[English](../../../../testcase/catalog/security/abuse_rate_limit.md) · *Tiếng Việt*

Khía cạnh: Bảo mật (S) · Mã: SAB · Liên quan: SAU-0103 (sai mật khẩu nhiều lần), SAU-0304, SAU-0305 (OTP), DBV-0304 (giới hạn theo thời gian), SAZ-0103 (chức năng ẩn danh), PLT (chịu tải)
Kiểm chức năng có thể bị lạm dụng: gửi SMS / email / OTP, đăng ký, đăng bài, gửi tin hàng loạt, báo cáo, chặn; chức năng tốn chi phí chỉ gọi được khi đã xác thực và có giới hạn.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Chỉ thử trên máy chủ DEV, dùng số điện thoại / email thử; không gửi hàng loạt tới người thật.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Chức năng tốn chi phí |
| 02 | Spam, nội dung xấu |

## 01. Chức năng tốn chi phí

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SAB-0101 | Gửi SMS / email cần xác thực | API gửi SMS, email (DEV) | 1. Gọi không đăng nhập 2. Gọi với số / nội dung tuỳ ý | Bị từ chối; không gửi được tới số bất kỳ với nội dung bất kỳ | P0 | Mọi | Cần chuyên gia | |
| SAB-0102 | Giới hạn tần suất theo người / thiết bị / IP | Chức năng gửi mã, đăng ký | 1. Gọi liên tục vượt ngưỡng | Bị chặn tạm, thông báo khi nào thử lại; giới hạn không mất khi khởi động lại máy chủ | P1 | Mọi | Cần chuyên gia | |
| SAB-0103 | Không lách giới hạn bằng tiêu đề giả | Giới hạn theo IP | 1. Đổi tiêu đề X-Forwarded-For (DEV) | Giới hạn vẫn đúng | P2 | Mọi | Cần chuyên gia | |
| SAB-0104 | Captcha khi có dấu hiệu tự động | Đăng ký, đăng nhập, gửi mã | 1. Thao tác nhanh nhiều lần | Hiện captcha / bước xác minh (đúng thiết kế) | P2 | Mọi | Tay | |
| SAB-0105 | Hết thời gian chặn thì dùng lại được | Vừa bị chặn tạm vì thao tác quá nhiều | 1. Chờ đúng thời gian đã báo 2. Làm lại | Thực hiện được, bộ đếm tính lại từ đầu | P2 | Mọi | Tay | Giáp ngoại lệ; liên quan SAB-0102 |

## 02. Spam, nội dung xấu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SAB-0201 | Đăng bài, gửi tin hàng loạt | Tài khoản thử | 1. Đăng / gửi liên tục | Bị giới hạn sau ngưỡng | P2 | Mọi | Tay | |
| SAB-0202 | Tạo nhiều tài khoản | Đăng ký liên tục cùng thiết bị | 1. Đăng ký nhiều lần | Bị giới hạn / xác minh (đúng thiết kế) | P3 | Mọi | Tay | |
| SAB-0203 | Báo cáo nội dung | Chức năng báo cáo | 1. Báo cáo một nội dung 2. Báo cáo lại | Ghi nhận một lần, có phản hồi; không báo cáo lặp được | P2 | Mọi | Tay | |
| SAB-0204 | Chặn người dùng có hiệu lực ngay | Chức năng chặn | 1. Chặn 2. Người bị chặn thử liên hệ | Không liên hệ được (như SAZ-0205); bỏ chặn khôi phục đúng | P1 | Mọi | Tay | |
| SAB-0205 | Nội dung bị lọc / chờ duyệt | Từ cấm, nội dung nhạy cảm (nếu có lọc) | 1. Đăng nội dung có từ cấm | Bị chặn / chờ duyệt / cảnh báo đúng thiết kế | P2 | Mọi | Tay | |
