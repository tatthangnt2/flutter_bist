# Quyền của hệ điều hành (OS permission)

[English](../../../../testcase/catalog/security/os_permission.md) · *Tiếng Việt*

Khía cạnh: Bảo mật (S) · Mã: SOP · Liên quan: INU-0105 (quyền ảnh một phần), INU-0204 (camera bị từ chối), INU-0404 (mở Cài đặt), RIN-0104 (từ chối quyền ở lần đầu), FPU-0303 (tắt quyền thông báo), COV-0201 (quyền thông báo Android 13+), CBR-0204 (quyền trình duyệt)
Kiểm xin và dùng quyền camera, micro, ảnh, vị trí, thông báo, danh bạ, Bluetooth: xin đúng lúc, giải thích trước, đủ các trạng thái cho / từ chối / một phần / một lần, thu hồi khi đang dùng.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Xin quyền |
| 02 | Các trạng thái quyền |
| 03 | Thu hồi, đổi quyền |

## 01. Xin quyền

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SOP-0101 | Xin quyền đúng lúc cần | Cài mới | 1. Dùng app tới khi cần quyền | Vừa mở app chưa bị hỏi gì; bấm chụp ảnh mới hỏi quyền camera, bấm định vị mới hỏi quyền vị trí | P1 | Android, iOS | Tay-máy thật | Apple HIG – Privacy |
| SOP-0102 | Giải thích trước khi hỏi | Tính năng cần quyền | 1. Kích hoạt | Có màn / câu giải thích vì sao cần (đúng thiết kế); chuỗi mô tả quyền iOS rõ nghĩa, đúng ngôn ngữ | P2 | Android, iOS | Tay-máy thật | |
| SOP-0103 | Không xin quyền không cần | Danh sách tính năng | 1. Dùng hết các tính năng chính | Không có hộp hỏi quyền nào không liên quan | P2 | Android, iOS | Tay-máy thật | Liên quan SCF-0105 |

## 02. Các trạng thái quyền

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SOP-0201 | Cho phép | Hộp hỏi quyền | 1. Cho phép | Tính năng chạy ngay, không cần thao tác lại | P1 | Android, iOS | Tay-máy thật | |
| SOP-0202 | Từ chối | Hộp hỏi quyền | 1. Từ chối | Tính năng báo rõ cần quyền, có nút mở Cài đặt; phần còn lại vẫn dùng được | P0 | Android, iOS | Tay-máy thật | |
| SOP-0203 | Từ chối và không hỏi lại (Android) | Đã từ chối hai lần | 1. Dùng lại tính năng | Không lặp hộp hỏi vô ích; hướng dẫn mở Cài đặt | P1 | Android | Tay-máy thật | |
| SOP-0204 | Quyền một lần, chỉ khi dùng app | Chọn "Chỉ lần này" / "Khi dùng app" | 1. Dùng 2. Thoát, mở lại | Chọn "Chỉ lần này": lần mở sau hỏi lại; chọn "Khi dùng app": không hỏi lại, nhưng không lấy được vị trí khi app ở nền | P2 | Android, iOS | Tay-máy thật | |
| SOP-0205 | Vị trí gần đúng | Cấp vị trí gần đúng | 1. Dùng tính năng vị trí | Tính năng chạy với vị trí gần đúng; chỉ hỏi vị trí chính xác khi tính năng thật sự cần | P3 | Android, iOS | Tay-máy thật | |

## 03. Thu hồi, đổi quyền

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SOP-0301 | Thu hồi quyền khi app ở nền | Đã cấp quyền | 1. Vào Cài đặt thu hồi 2. Quay lại app | Không crash (Android có thể khởi động lại app); tính năng báo cần quyền | P1 | Android, iOS | Tay-máy thật | |
| SOP-0302 | Cấp quyền trong Cài đặt rồi quay lại | Đã từ chối | 1. Mở Cài đặt, cấp 2. Quay lại | App nhận quyền mới, tính năng chạy | P1 | Android, iOS | Tay-máy thật | |
| SOP-0303 | Hệ thống tự thu hồi quyền app lâu không dùng | Android tự thu hồi quyền app không dùng | 1. Mở lại app sau thời gian dài | Xin lại quyền đúng lúc cần, không lỗi | P3 | Android | Tay-máy thật | |
