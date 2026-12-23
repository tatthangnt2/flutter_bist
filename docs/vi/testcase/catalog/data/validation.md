# Hợp lệ, không hợp lệ (Validation)

[English](../../../../testcase/catalog/data/validation.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DVL · Liên quan: DNL (rỗng), DBV (biên), DFM (định dạng), IIP (nhập liệu), UER (hiển thị lỗi), SIV (kiểm đầu vào bảo mật)
Kiểm app nhận giá trị hợp lệ, từ chối giá trị không hợp lệ, báo lỗi đúng lúc và đúng chỗ; kiểm ở cả app và máy chủ.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Cách chọn dữ liệu: chia giá trị thành vùng hợp lệ và các vùng không hợp lệ (sai loại, sai dạng, ngoài khoảng), mỗi vùng một đại diện (phân vùng tương đương, ISTQB).

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Giá trị hợp lệ |
| 02 | Giá trị không hợp lệ |
| 03 | Thời điểm và cách báo lỗi |
| 04 | Ràng buộc giữa nhiều trường |
| 05 | Kiểm ở máy chủ |

## 01. Giá trị hợp lệ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DVL-0101 | Giá trị hợp lệ điển hình được chấp nhận | Biểu mẫu trống | 1. Nhập giá trị hợp lệ điển hình cho mọi trường 2. Gửi | Không có lỗi; lưu đúng; đọc lại khớp | P0 | Mọi | Tay, BIST | |
| DVL-0102 | Chỉ nhập trường bắt buộc | Biểu mẫu trống | 1. Chỉ nhập trường bắt buộc 2. Gửi | Gửi được; trường không bắt buộc lưu trống đúng | P1 | Mọi | Tay, BIST | Liên quan DNL |
| DVL-0103 | Giá trị hợp lệ nhưng ít gặp | Trường có giá trị hợp lệ hiếm (tên một chữ, email có dấu +) | 1. Nhập 2. Gửi | Được chấp nhận | P2 | Mọi | Tay | Liên quan DFM |
| DVL-0104 | Khoảng trắng đầu cuối được cắt | Trường chữ | 1. Nhập "  abc  " 2. Gửi 3. Đọc lại | Lưu "abc" (đúng thiết kế) | P2 | Mọi | Tay, BIST | |

## 02. Giá trị không hợp lệ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DVL-0201 | Sai loại dữ liệu | Trường số, ngày | 1. Nhập chữ vào ô số / ngày (gõ hoặc dán) | Bị chặn hoặc báo lỗi rõ | P1 | Mọi | Tay, BIST | |
| DVL-0202 | Sai dạng | Trường email, số điện thoại, URL | 1. Nhập sai dạng 2. Gửi | Báo lỗi rõ, nói dạng đúng | P1 | Mọi | Tay, BIST | Liên quan DFM |
| DVL-0203 | Ngoài khoảng cho phép | Trường có khoảng (tuổi, số lượng) | 1. Nhập giá trị ngoài khoảng 2. Gửi | Báo lỗi nói khoảng cho phép | P1 | Mọi | Tay, BIST | Liên quan DBV |
| DVL-0204 | Ký tự đặc biệt | Một trường chữ không cho ký tự đặc biệt, một trường cho phép | 1. Nhập ký tự đặc biệt, emoji vào từng trường | Trường không cho: chặn hoặc báo lỗi, đúng thiết kế; trường cho phép: lưu đúng; dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm" | P2 | Mọi | Tay, BIST | Big List of Naughty Strings; liên quan DUC |
| DVL-0205 | Giá trị không có trong danh sách | Trường chọn từ danh sách nhưng gõ được | 1. Gõ giá trị lạ | Không nhận giá trị ngoài danh sách (đúng thiết kế) | P2 | Mọi | Tay | |
| DVL-0206 | Trùng giá trị phải duy nhất | Trường duy nhất (mã, email đăng ký) | 1. Nhập giá trị đã có 2. Gửi | Báo trùng rõ ràng, không thông báo khó hiểu | P1 | Mọi | Tay | Liên quan DDU |

## 03. Thời điểm và cách báo lỗi

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DVL-0301 | Không báo lỗi ngay ký tự đầu | Trường có kiểm dạng | 1. Gõ vài ký tự sai dạng 2. Rời ô, rồi bấm gửi | Lỗi không hiện khi đang gõ dở; hiện khi rời ô hoặc khi bấm gửi | P2 | Mọi | Tay, Widget | Liên quan IFC-0501 |
| DVL-0302 | Lỗi hiện cạnh trường, nói cách sửa | Trường sai | 1. Gửi | Lỗi ngay dưới / cạnh trường, câu chữ nói cần sửa gì | P1 | Mọi | Tay | Liên quan UER |
| DVL-0303 | Lỗi mất khi sửa đúng | Đang có lỗi | 1. Sửa đúng | Lỗi mất ngay khi giá trị đúng, không phải bấm gửi lại | P1 | Mọi | Tay, Widget | |
| DVL-0304 | Nhiều trường sai cùng lúc | Biểu mẫu nhiều trường sai | 1. Gửi | Báo đủ các lỗi; focus / cuộn tới trường sai đầu tiên | P1 | Mọi | Tay | Liên quan IFC |
| DVL-0305 | Dữ liệu đã nhập không mất khi có lỗi | Biểu mẫu có lỗi | 1. Gửi 2. Xem lại | Mọi giá trị đã nhập còn nguyên | P1 | Mọi | Tay | |
| DVL-0306 | Đang có lỗi vẫn huỷ, quay lại được | Biểu mẫu có trường sai | 1. Bấm Huỷ hoặc Back | Rời màn được; không bị bắt sửa hết lỗi trước | P2 | Mọi | Tay, Widget | Giáp ngoại lệ |

## 04. Ràng buộc giữa nhiều trường

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DVL-0401 | Xác nhận mật khẩu khớp | Biểu mẫu có ô xác nhận | 1. Nhập hai ô khác nhau 2. Gửi | Báo không khớp | P1 | Mọi | Tay, BIST | |
| DVL-0402 | Từ ngày không sau đến ngày | Khoảng ngày | 1. Chọn từ ngày sau đến ngày | Không nhận khoảng đó; người dùng biết phải chọn lại ngày nào | P1 | Mọi | Tay | Liên quan IIP-0404, DTZ |
| DVL-0403 | Trường bắt buộc theo điều kiện | Trường chỉ bắt buộc khi chọn một tuỳ chọn | 1. Chọn tuỳ chọn 2. Để trống trường 3. Bỏ tuỳ chọn | Bắt buộc khi đúng điều kiện; hết bắt buộc khi bỏ | P2 | Mọi | Tay | Liên quan FRU |
| DVL-0404 | Đổi trường phụ thuộc làm trường khác hết hợp lệ | Hai trường phụ thuộc (tỉnh → xã) | 1. Chọn tỉnh, xã 2. Đổi tỉnh | Xã cũ bị xoá / báo chọn lại | P2 | Mọi | Tay | |

## 05. Kiểm ở máy chủ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DVL-0501 | Máy chủ từ chối dữ liệu sai khi bỏ qua kiểm ở app | Máy chủ DEV, công cụ gửi yêu cầu | 1. Gửi thẳng dữ liệu sai lên API (bỏ qua app) | Máy chủ từ chối với lỗi rõ; không lưu | P1 | Mọi | Cần chuyên gia | Chỉ trên DEV; liên quan SIV |
| DVL-0502 | Lỗi từ máy chủ hiện đúng trường | Máy chủ trả lỗi kiểm dữ liệu | 1. Gửi dữ liệu app cho qua nhưng máy chủ từ chối | Lỗi hiện ở đúng trường hoặc thông báo rõ | P2 | Mọi | Tay | Liên quan UER |
| DVL-0503 | Quy tắc app và máy chủ khớp nhau | Có quy tắc ở cả hai phía | 1. Thử giá trị ở biên quy tắc | App và máy chủ cùng nhận / cùng từ chối | P2 | Mọi | Tay | Liên quan DBV |
