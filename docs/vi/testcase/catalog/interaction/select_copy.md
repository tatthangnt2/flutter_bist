# Chọn chữ, sao chép, dán (Select, copy)

[English](../../../../testcase/catalog/interaction/select_copy.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: ICP · Liên quan: ILP-0104 (nhấn giữ trên chữ), IIP-0202 (dán quá dài), DUC (Unicode), SSD (dữ liệu nhạy cảm)
Kiểm chọn chữ, sao chép, cắt, dán, chia sẻ chữ: trong ô nhập và trong nội dung chỉ đọc; dán nội dung đặc biệt; chặn sao chép dữ liệu nhạy cảm.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Chọn chữ |
| 02 | Sao chép, cắt, dán |
| 03 | Dán nội dung đặc biệt |
| 04 | Chặn sao chép |

## 01. Chọn chữ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ICP-0101 | Chọn chữ trong ô nhập | Ô có chữ | 1. Nhấn giữ / chạm hai lần một từ 2. Kéo tay cầm | Vùng chọn đúng, tay cầm kéo được; menu chọn chữ hiện | P1 | Mọi | Tay | |
| ICP-0102 | Chọn tất cả | Ô có chữ dài | 1. Chọn "Chọn tất cả" / Ctrl+A | Chọn hết chữ trong ô (không chọn cả trang) | P2 | Mọi | Tay | |
| ICP-0103 | Chọn chữ trong nội dung chỉ đọc | Nội dung bài, tin nhắn cho phép chọn | 1. Nhấn giữ | Chọn được (đúng thiết kế); nội dung không cho chọn thì không bôi đen | P2 | Mọi | Tay | |
| ICP-0104 | Menu chọn chữ không bị che, đúng chỗ | Đang chọn chữ gần mép / gần bàn phím | 1. Chọn chữ ở đầu màn, ở cuối màn, ở sát mép trái và phải | Menu hiện trọn, không bị che, không che chữ đang chọn | P2 | Mọi | Tay | |
| ICP-0105 | Chạm ra ngoài thì bỏ vùng chọn | Đang bôi đen chữ, menu chép đang hiện | 1. Chạm chỗ khác | Vùng chọn và menu mất; chữ không đổi | P3 | Mọi | Tay | |

## 02. Sao chép, cắt, dán

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ICP-0201 | Sao chép rồi dán | Có chữ để chép, ô khác để dán | 1. Chép 2. Dán vào ô khác / app khác | Chữ dán đúng, đủ, đúng dấu tiếng Việt | P1 | Mọi | Tay | Liên quan DUC |
| ICP-0202 | Cắt | Ô có chữ | 1. Chọn 2. Cắt 3. Dán chỗ khác | Chữ mất khỏi ô cũ, hiện ở chỗ mới | P2 | Mọi | Tay | |
| ICP-0203 | Dán thay vùng đang chọn | Ô có chữ, đang chọn một phần | 1. Dán | Vùng chọn được thay bằng chữ dán | P2 | Mọi | Tay | |
| ICP-0204 | Nút "Sao chép" của app | Nút sao chép (mã, link, số tài khoản) | 1. Bấm 2. Dán ra chỗ khác | Chép đúng giá trị; có thông báo "Đã sao chép" | P1 | Mọi | Tay | Liên quan UFB |
| ICP-0205 | iOS hỏi quyền dán | iOS 16+, app đọc bộ nhớ tạm | 1. Dán bằng nút của app | Hộp hỏi cho phép dán của hệ thống; từ chối thì không lỗi | P3 | iOS | Tay-máy thật | |

## 03. Dán nội dung đặc biệt

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ICP-0301 | Dán chữ có định dạng | Ô soạn có định dạng; chép đoạn có đậm, nghiêng, link, màu từ web / Word | 1. Dán vào ô | Giữ định dạng ô hỗ trợ (đậm, nghiêng, link), bỏ phần không hỗ trợ; không sinh ký tự lạ | P2 | Mọi | Tay | |
| ICP-0303 | Dán nhiều dòng vào ô một dòng | Chép chữ nhiều dòng | 1. Dán vào ô một dòng | Xuống dòng bị bỏ / thay bằng khoảng trắng, đúng thiết kế | P2 | Mọi | Tay | |
| ICP-0304 | Dán ảnh, tệp | Bộ nhớ tạm có ảnh | 1. Dán vào ô soạn tin / bài | Nhận ảnh như đính kèm (nếu hỗ trợ), hoặc không làm gì; không lỗi | P2 | Mọi | Tay | Liên quan DMD |
| ICP-0305 | Dán mã OTP | Đã chép mã OTP | 1. Dán vào ô OTP nhiều ô | Mã điền đủ các ô | P2 | Mọi | Tay | Liên quan IIP-0703 |
| ICP-0306 | Dán chữ có định dạng vào ô chữ thường | Ô chữ thường, không hỗ trợ định dạng; chép đoạn có đậm, nghiêng, link, màu từ web / Word | 1. Dán vào ô | Chỉ nhận chữ, không kèm định dạng; không sinh ký tự lạ | P2 | Mọi | Tay | Liên quan ICP-0301 |

## 04. Chặn sao chép

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ICP-0401 | Ô mật khẩu không sao chép được | Ô mật khẩu có chữ | 1. Thử chọn, chép | Không chép được | P1 | Mọi | Tay | Liên quan SSD |
| ICP-0402 | Nội dung nhạy cảm chặn chép theo thiết kế | Màn khoá khôi phục, mã bí mật | 1. Thử chép | Đúng thiết kế (chặn, hoặc cho chép kèm cảnh báo, xoá bộ nhớ tạm sau một lúc); dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm" | P2 | Mọi | Tay | Liên quan SSD |
