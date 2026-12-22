# Quyền riêng tư (Privacy)

[English](../../../../testcase/catalog/security/privacy.md) · *Tiếng Việt*

Khía cạnh: Bảo mật (S) · Mã: SPV · Liên quan: SSD (dữ liệu nhạy cảm), SAZ-0205 (chặn người dùng), FIN-0202 (mặc định an toàn), SIV-0204 (siêu dữ liệu vị trí), SOP (quyền hệ điều hành)
Kiểm quyền riêng tư của người dùng: mặc định riêng tư, đồng ý trước khi thu thập / công khai, rút đồng ý, xoá tài khoản, chính sách riêng tư, chặn.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Mặc định, đồng ý |
| 02 | Xoá tài khoản, dữ liệu |
| 03 | Hiển thị cho người khác |

## 01. Mặc định, đồng ý

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SPV-0101 | Tuỳ chọn công khai mặc định tắt / hỏi trước | Tính năng công khai tên, vị trí, hoạt động | 1. Dùng lần đầu | Mặc định riêng tư, hoặc hỏi và người dùng đồng ý trước khi gửi bất cứ gì | P0 | Mọi | Tay | |
| SPV-0102 | Đồng ý trước khi thu thập, theo dõi | Có thống kê, quảng cáo, theo dõi | 1. Mở app lần đầu | Hỏi đồng ý (iOS: App Tracking Transparency nếu theo dõi); từ chối thì không thu thập | P1 | Mọi | Tay | Luật Bảo vệ dữ liệu cá nhân 91/2025/QH15, Nghị định 356/2025/NĐ-CP |
| SPV-0103 | Rút đồng ý | Đã đồng ý | 1. Rút trong cài đặt | Ngừng thu thập; áp dụng ngay | P2 | Mọi | Tay | |
| SPV-0104 | Chính sách riêng tư, điều khoản mở được | Màn đăng ký / cài đặt | 1. Mở link | Mở đúng, đúng ngôn ngữ, bản mới nhất | P2 | Mọi | Tay | |
| SPV-0105 | Dữ liệu khai báo trên store khớp thực tế | Bản khai App Privacy / Data safety | 1. So với dữ liệu app thực sự gửi | Khớp | P2 | Android, iOS | Cần chuyên gia | Apple App Privacy, Google Data safety |

## 02. Xoá tài khoản, dữ liệu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SPV-0201 | Xoá tài khoản trong app | Tài khoản thử trên DEV | 1. Tìm, thực hiện xoá tài khoản | Có trong app (Apple bắt buộc); có xác nhận; sau đó không đăng nhập được | P1 | Mọi | Tay | |
| SPV-0202 | Dữ liệu sau khi xoá tài khoản | Tài khoản thử trên DEV | 1. Xem bài, bình luận, tin nhắn đã có | Bị xoá / ẩn danh đúng chính sách và thời hạn | P2 | Mọi | Tay | |
| SPV-0203 | Tải về dữ liệu của mình (nếu có) | Chức năng xuất dữ liệu cá nhân | 1. Yêu cầu xuất | Nhận được đủ dữ liệu của mình, không có dữ liệu người khác | P3 | Mọi | Tay | |

## 03. Hiển thị cho người khác

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| SPV-0301 | Cài đặt ai thấy gì được tôn trọng | Đặt hồ sơ / bài chỉ bạn bè / chỉ mình | 1. Xem bằng tài khoản khác nhiều loại | Đúng phạm vi đã đặt (kể cả qua tìm kiếm, chia sẻ, thông báo) | P1 | Mọi | Tay | |
| SPV-0302 | Trạng thái trực tuyến, đã xem | Tuỳ chọn ẩn trạng thái | 1. Bật ẩn 2. Xem từ tài khoản khác | Không lộ trạng thái | P2 | Mọi | Tay | |
| SPV-0303 | Vị trí chỉ chia sẻ khi người dùng chọn | Tính năng có vị trí | 1. Dùng tính năng | Chỉ gửi vị trí khi người dùng chủ động; ảnh công khai không mang vị trí | P1 | Mọi | Tay | |
