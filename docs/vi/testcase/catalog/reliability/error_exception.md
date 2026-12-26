# Lỗi, ngoại lệ, trạng thái treo (Error, exception)

[English](../../../../testcase/catalog/reliability/error_exception.md) · *Tiếng Việt*

Khía cạnh: Ổn định và phục hồi (R) · Mã: RER · Liên quan: UER (hiển thị lỗi), RCR (crash), RNW (mạng), DNL-02 (dữ liệu thiếu), ULD-0401 (tải lâu)
Kiểm app chịu được lỗi bất ngờ: không sập cả app, không treo ở trạng thái đang xử lý, dữ liệu lạ không làm hỏng màn, lỗi được ghi lại để theo dõi.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Lỗi không làm sập app |
| 02 | Không treo ở trạng thái đang xử lý |
| 03 | Theo dõi lỗi |

## 01. Lỗi không làm sập app

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RER-0101 | Lỗi một màn không làm sập app | Màn gặp lỗi bất ngờ | 1. Mở màn | Màn hiện lỗi thân thiện, các màn khác vẫn dùng được | P0 | Mọi | Tay | Android Core app quality |
| RER-0102 | Dữ liệu lạ từ máy chủ | Trường thiếu, kiểu sai, giá trị ngoài dự kiến (trên DEV) | 1. Mở màn hiện dữ liệu đó | Không crash; hiện mặc định / ẩn (như DNL-0201) | P1 | Mọi | Tay | |
| RER-0103 | Lỗi khi đang dùng tính năng gốc | Camera, micro, cảm biến bị app khác chiếm / lỗi | 1. Dùng tính năng | Báo rõ, không crash | P2 | Android, iOS | Tay-máy thật | |
| RER-0104 | Dịch vụ phụ lỗi | Dịch vụ bên thứ ba (bản đồ, thanh toán, đăng nhập mạng xã hội) lỗi | 1. Dùng app | Phần còn lại vẫn chạy | P2 | Mọi | Tay | |

## 02. Không treo ở trạng thái đang xử lý

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RER-0201 | Trạng thái đang xử lý luôn kết thúc | Thao tác gặp lỗi giữa chừng | 1. Gây lỗi | Kết thúc bằng thành công / lỗi / huỷ; không quay mãi | P1 | Mọi | Tay | |
| RER-0202 | Lớp phủ chặn chạm được gỡ khi lỗi | Thao tác có lớp phủ toàn màn | 1. Gây lỗi | Lớp phủ biến mất, dùng tiếp được | P1 | Mọi | Tay | Liên quan ULD-0501 |
| RER-0203 | Không treo giao diện khi xử lý nặng | Thao tác nặng (nén ảnh, mã hoá) | 1. Thực hiện | Giao diện vẫn phản hồi (không ANR / treo quá 5 giây) | P1 | Mọi | Tay-máy thật | Android vitals; liên quan PRS |

## 03. Theo dõi lỗi

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| RER-0301 | Lỗi được gửi về hệ thống theo dõi | Bản có công cụ theo dõi lỗi | 1. Gây lỗi / crash có chủ ý (bản thử) | Lỗi xuất hiện trên hệ thống theo dõi, đủ thông tin (phiên bản, máy) | P2 | Mọi | Công cụ | |
| RER-0302 | Log không chứa dữ liệu nhạy cảm | Bản có công cụ theo dõi lỗi | 1. Xem lỗi đã gửi | Không có mật khẩu, token, dữ liệu cá nhân | P1 | Mọi | Cần chuyên gia | Liên quan SSD |
