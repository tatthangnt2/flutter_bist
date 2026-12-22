# Trùng lặp (Duplicate)

[English](../../../../testcase/catalog/data/duplicate.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DDU · Liên quan: IRP-01 (bấm nhiều lần), DSY-0202 (gửi lại), DVL-0206 (giá trị duy nhất), FPG (phân trang)
Kiểm không tạo bản ghi trùng và không hiện mục trùng: khoá duy nhất, gửi lặp, danh sách tải thêm / làm mới, so sánh chữ có dấu.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Tạo bản ghi trùng |
| 02 | Hiện mục trùng |
| 03 | So trùng chữ |

## 01. Tạo bản ghi trùng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DDU-0101 | Trùng khoá duy nhất bị từ chối | Trường duy nhất đã có giá trị | 1. Tạo bản ghi cùng giá trị | Báo trùng rõ (như DVL-0206), không tạo bản thứ hai | P1 | Mọi | Tay, BIST | |
| DDU-0103 | Hai người tạo trùng cùng lúc | Hai tài khoản, cùng giá trị duy nhất | 1. Cùng gửi gần như cùng lúc | Chỉ một thành công, người kia nhận báo trùng | P2 | Mọi | Tay | Liên quan DCF |

## 02. Hiện mục trùng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DDU-0201 | Tải thêm không lặp mục | Danh sách nhiều trang, có mục mới thêm vào đầu khi đang xem | 1. Cuộn tải thêm | Không có mục xuất hiện hai lần | P1 | Mọi | Tay | Liên quan FPG |
| DDU-0202 | Làm mới không nhân đôi | Danh sách | 1. Kéo làm mới nhiều lần | Không nhân đôi mục | P1 | Mọi | Tay | |
| DDU-0203 | Thời gian thực không hiện trùng | Chat / bình luận thời gian thực | 1. Gửi tin 2. Mất mạng rồi có lại | Tin của mình không hiện hai lần | P1 | Mọi | Tay | Liên quan DSY-0304 |
| DDU-0204 | Không hiện trùng đối tượng trên màn | Màn có nhân vật, người tham gia | 1. Vào / ra / vào lại | Mỗi đối tượng hiện một lần | P2 | Mọi | Tay | |

## 03. So trùng chữ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DDU-0301 | Chữ có dấu dựng sẵn và tổ hợp | Cùng tên nhập bằng hai bộ gõ (dấu dựng sẵn / tổ hợp) | 1. Tạo bản ghi thứ hai | Được coi là trùng (đúng thiết kế) | P2 | Mọi | Tay | Unicode NFC / NFD; liên quan DUC |
| DDU-0302 | Hoa thường, khoảng trắng | Giá trị chỉ khác hoa thường / khoảng trắng thừa | 1. Tạo bản ghi | Đúng thiết kế (thường coi là trùng với email, tên đăng nhập) | P2 | Mọi | Tay | Liên quan DFM-0104 |
