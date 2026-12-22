# Chữ Unicode (Text, Unicode)

[English](../../../../testcase/catalog/data/text_unicode.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DUC · Liên quan: IKB-10 (bộ gõ), UTY-02 (hiển thị chữ có dấu), DBV-0104 (đếm độ dài), DDU-03 (so trùng), FSE (tìm kiếm)
Kiểm dữ liệu chữ đặc biệt: tiếng Việt có dấu (dựng sẵn / tổ hợp), emoji, ký tự vô hình, chữ viết phải sang trái, định dạng chữ.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Dữ liệu thử: Big List of Naughty Strings (phần Unicode).

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Tiếng Việt có dấu |
| 02 | Emoji |
| 03 | Ký tự lạ, định dạng |

## 01. Tiếng Việt có dấu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DUC-0101 | Lưu, hiện đúng chữ có dấu | Ô chữ | 1. Nhập câu có đủ dấu 2. Lưu 3. Xem trên mọi nền tảng | Giữ nguyên, hiện đúng | P0 | Mọi | Tay | |
| DUC-0102 | Dấu dựng sẵn và tổ hợp | Nhập cùng từ bằng hai kiểu mã hoá | 1. Lưu 2. Tìm kiếm 3. So trùng | Tìm thấy nhau, so trùng đúng (chuẩn hoá NFC) | P2 | Mọi | Tay | Unicode TR15; liên quan DDU-0301 |
| DUC-0103 | Tìm có / không dấu, hoa / thường | Dữ liệu có dấu | 1. Tìm bằng chữ không dấu, chữ hoa | Đúng thiết kế (thường tìm được) | P1 | Mọi | Tay | Liên quan FSE |
| DUC-0104 | Sắp xếp theo bảng chữ cái tiếng Việt | Danh sách tên tiếng Việt | 1. Sắp xếp A–Z | Đúng thứ tự tiếng Việt (Đ sau D…) | P2 | Mọi | Tay | Liên quan FSO |

## 02. Emoji

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DUC-0201 | Emoji đơn và ghép | Ô chữ cho phép emoji | 1. Nhập emoji đơn, emoji ghép (gia đình, màu da), cờ 2. Lưu, xem | Hiện đúng một ký tự nhìn thấy, không tách | P1 | Mọi | Tay | Liên quan UTY-0203 |
| DUC-0202 | Cắt chữ có emoji | Chữ dài có emoji ở chỗ bị cắt | 1. Xem chỗ cắt "…" | Không cắt nửa emoji (không ra ký tự lỗi) | P2 | Mọi | Tay | |
| DUC-0203 | Xoá emoji | Ô có emoji ghép | 1. Xoá lùi một lần | Xoá trọn emoji | P2 | Mọi | Tay | |
| DUC-0204 | Định dạng trên chữ có emoji | Trình soạn có đậm / nghiêng | 1. Chọn đoạn có emoji 2. Áp định dạng 3. Chọn lại, áp lại | Không sinh ký tự thừa | P2 | Mọi | Tay | |

## 03. Ký tự lạ, định dạng

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DUC-0301 | Ký tự vô hình | Chuỗi có khoảng trắng không ngắt, ký tự độ rộng 0 | 1. Nhập / dán 2. Lưu, so trùng | Không làm vỡ giao diện; không lách được kiểm trùng / bắt buộc (như DNL-0103) | P2 | Mọi | Tay | Big List of Naughty Strings |
| DUC-0302 | Chữ viết phải sang trái | Chuỗi tiếng Ả Rập / Do Thái lẫn tiếng Việt | 1. Nhập 2. Xem | Hiện đúng chiều, không đảo lộn phần tiếng Việt | P3 | Mọi | Tay | |
| DUC-0303 | Ký tự kết hợp chồng (Zalgo) | Chuỗi nhiều dấu chồng | 1. Nhập 2. Xem trong danh sách | Không tràn đè dòng khác (đúng thiết kế: cắt / giới hạn) | P3 | Mọi | Tay | |
| DUC-0304 | Ký tự đặc biệt của định dạng (Markdown, @, #) | Trình soạn hỗ trợ nhắc tên, thẻ, Markdown | 1. Nhập ký tự đặc biệt không có ý định định dạng | Hiện đúng như gõ; nhắc / thẻ chỉ khi đúng cú pháp | P2 | Mọi | Tay | |
