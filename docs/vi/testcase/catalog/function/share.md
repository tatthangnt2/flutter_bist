# Chia sẻ (Share)

[English](../../../../testcase/catalog/function/share.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FSH · Liên quan: INU-0401 (bảng chia sẻ hệ thống), INV-04 (mở link chia sẻ), SAZ (nội dung riêng tư), ICP-0204 (sao chép link)
Kiểm chia sẻ nội dung ra ngoài và mở link chia sẻ: nội dung, link đúng; tuỳ chọn đúng loại nội dung; mở link trên máy tính; nội dung riêng tư. Mở link trong app, khi chưa cài app ở INV-04.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Chia sẻ ra ngoài |
| 02 | Mở link chia sẻ |

## 01. Chia sẻ ra ngoài

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FSH-0101 | Chia sẻ nội dung, link đúng | Nút chia sẻ | 1. Chia sẻ qua một app (tin nhắn, mạng xã hội) | Nội dung, link đúng; xem trước link (tiêu đề, ảnh) đúng | P1 | Mọi | Tay-máy thật | |
| FSH-0102 | Tuỳ chọn đúng loại nội dung | Chia sẻ ảnh, video, bài chữ | 1. Mở menu chia sẻ của từng loại | Chỉ có tuỳ chọn áp dụng (không "Lưu ảnh" cho video) | P2 | Mọi | Tay | |
| FSH-0104 | Chia sẻ nội dung riêng tư | Nội dung riêng tư / nhóm kín mà app cho chia sẻ; có một tài khoản không có quyền xem | 1. Chia sẻ nội dung 2. Mở phần được chia sẻ bằng tài khoản không có quyền | Người không có quyền không xem được nội dung | P1 | Mọi | Tay | Liên quan SAZ |
| FSH-0106 | Nhận nội dung chia sẻ từ app khác vào app | App nhận chia sẻ (ảnh, link) | 1. Từ app khác chia sẻ vào app | Mở đúng màn soạn với nội dung đã nhận | P2 | Android, iOS | Tay-máy thật | |

## 02. Mở link chia sẻ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FSH-0203 | Mở link trên máy tính | Trình duyệt máy tính | 1. Mở link | Trang web đúng nội dung | P1 | Web | Tay | |
