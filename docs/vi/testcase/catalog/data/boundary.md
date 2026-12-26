# Biên, giới hạn (Boundary)

[English](../../../../testcase/catalog/data/boundary.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DBV · Liên quan: DVL (hợp lệ), IIP-02 (giới hạn khi nhập), DLG (dữ liệu lớn), DMD (tệp), FRU (quy tắc nghiệp vụ)
Kiểm giá trị ở biên: độ dài chuỗi, số, số lượng mục, dung lượng, thời lượng. Mỗi giới hạn kiểm ba điểm: ngay dưới biên, đúng biên, ngay trên biên (ISTQB).

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Độ dài chuỗi |
| 02 | Số |
| 03 | Số lượng mục |
| 04 | Dung lượng, thời lượng tệp |

## 01. Độ dài chuỗi

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DBV-0101 | Đúng độ dài tối đa | Trường có độ dài tối đa N | 1. Nhập đúng N ký tự 2. Gửi 3. Đọc lại | Được chấp nhận; lưu đủ N ký tự, không bị cắt | P1 | Mọi | Tay, BIST | |
| DBV-0103 | Đúng và dưới độ dài tối thiểu | Trường có độ dài tối thiểu M (mật khẩu) | 1. Nhập M − 1 ký tự 2. Nhập M ký tự | M − 1 bị từ chối; M được nhận | P1 | Mọi | Tay, BIST | |
| DBV-0104 | Độ dài tính theo ký tự người thấy | Chuỗi có emoji ghép, chữ có dấu tổ hợp | 1. Nhập tới giới hạn bằng emoji / chữ có dấu | Đếm và cắt không làm vỡ ký tự (không cắt nửa emoji); app và máy chủ đếm giống nhau | P2 | Mọi | Tay | Liên quan DUC |
| DBV-0105 | Máy chủ cùng giới hạn với app | Có giới hạn ở cả hai phía | 1. Nhập đúng giới hạn app cho 2. Gửi | Máy chủ nhận (không lỗi do máy chủ giới hạn thấp hơn) | P1 | Mọi | Tay | Liên quan DVL-0503 |

## 02. Số

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DBV-0201 | Đúng min, max | Trường số có khoảng [min, max] | 1. Nhập min 2. Nhập max | Cả hai được nhận | P1 | Mọi | Tay, BIST | |
| DBV-0202 | Ngay ngoài khoảng | Trường số có khoảng [min, max] | 1. Nhập min − 1 2. Nhập max + 1 | Cả hai bị từ chối với lỗi rõ | P1 | Mọi | Tay, BIST | |
| DBV-0203 | Số 0, số âm | Trường số | 1. Nhập 0 2. Nhập số âm | Đúng với thiết kế (cho / không cho) | P1 | Mọi | Tay, BIST | |
| DBV-0204 | Số thập phân | Trường số nguyên / số thập phân | 1. Nhập 1,5 / 1.5 2. Nhập nhiều chữ số sau dấu phẩy | Số nguyên: từ chối / làm tròn đúng thiết kế; thập phân: đúng số chữ số, đúng dấu phân cách theo ngôn ngữ | P2 | Mọi | Tay, BIST | Liên quan DFM, CLC |
| DBV-0205 | Số rất lớn | Trường số, tiền | 1. Nhập số rất lớn (vd. 15 chữ số) | Từ chối hoặc lưu đúng, không mất độ chính xác, không hiện dạng 1e+15 | P2 | Mọi | Tay | Liên quan DCV |

## 03. Số lượng mục

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DBV-0301 | Đúng số mục tối đa | Giới hạn số mục (ảnh đính kèm, người được gắn thẻ) | 1. Thêm đúng tối đa | Thêm được; nút thêm khoá hoặc báo đã đủ | P1 | Mọi | Tay | |
| DBV-0302 | Vượt số mục tối đa | Giới hạn số mục (ảnh đính kèm, người được gắn thẻ) | 1. Chọn nhiều hơn tối đa trong một lần (vd. chọn 12 ảnh khi tối đa 10) | Không chọn được quá số tối đa; có báo số tối đa; không lỗi | P1 | Mọi | Tay | |
| DBV-0303 | Không mục nào, một mục | Danh sách / lựa chọn | 1. Thử với 0 mục 2. Thử với 1 mục | Hiện đúng (số ít / số nhiều, trạng thái trống) | P2 | Mọi | Tay | Liên quan DNL-0301 |
| DBV-0304 | Giới hạn theo thời gian | Giới hạn số lần trong ngày (gửi OTP, đăng bài) | 1. Làm đúng số lần 2. Làm thêm một lần | Lần vượt bị chặn với thông báo khi nào làm lại được | P2 | Mọi | Tay | Liên quan SAB, FRU |

## 04. Dung lượng, thời lượng tệp

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DBV-0401 | Tệp đúng dung lượng tối đa | Giới hạn dung lượng tệp | 1. Chọn tệp đúng bằng giới hạn | Được nhận, tải lên được | P1 | Mọi | Tay | Liên quan DMD |
| DBV-0402 | Tệp vượt dung lượng | Giới hạn dung lượng tệp | 1. Chọn tệp lớn hơn giới hạn | Báo rõ giới hạn trước khi tải lên | P1 | Mọi | Tay | |
| DBV-0403 | Video / âm thanh đúng và vượt thời lượng | Giới hạn thời lượng | 1. Chọn video đúng bằng giới hạn 2. Chọn video dài hơn | Đúng giới hạn: nhận; vượt: báo / cắt, đúng thiết kế | P2 | Mọi | Tay | |
| DBV-0404 | Ghi âm / quay tới giới hạn | Ghi âm / quay có thời lượng tối đa | 1. Ghi tới giới hạn | Tự dừng, giữ bản đã ghi, báo đã tới giới hạn | P2 | Mọi | Tay | |
