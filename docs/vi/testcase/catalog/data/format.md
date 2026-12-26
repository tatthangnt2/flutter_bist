# Định dạng (Format)

[English](../../../../testcase/catalog/data/format.md) · *Tiếng Việt*

Khía cạnh: Dữ liệu (D) · Mã: DFM · Liên quan: DVL (hợp lệ), IIP-0205 (ô tự định dạng), UTX-05 (số, ngày trong chữ), CLC (khu vực)
Kiểm dữ liệu có dạng riêng: email, số điện thoại, mật khẩu, tiền, số, URL, mã (OTP, mã số thuế, CCCD). Nhận dạng đúng, từ chối dạng sai, hiện và lưu đúng định dạng.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Email |
| 02 | Số điện thoại |
| 03 | Mật khẩu |
| 04 | Tiền, số |
| 05 | URL, mã định danh |

## 01. Email

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DFM-0101 | Email hợp lệ thường | Ô email | 1. Nhập `ten@mien.vn` | Được nhận | P1 | Mọi | Tay, BIST | |
| DFM-0102 | Email hợp lệ ít gặp | Ô email | 1. Nhập email có dấu +, dấu chấm, tên miền dài / mới (`a.b+c@x.studio`) | Được nhận | P2 | Mọi | Tay, BIST | |
| DFM-0103 | Email sai dạng | Ô email | 1. Nhập thiếu @, hai @, có khoảng trắng, thiếu tên miền | Báo sai dạng | P1 | Mọi | Tay, BIST | |
| DFM-0104 | Email hoa thường, khoảng trắng | Ô email | 1. Nhập có chữ hoa, khoảng trắng đầu cuối | Cắt khoảng trắng; so trùng / đăng nhập không phân biệt hoa thường (đúng thiết kế) | P2 | Mọi | Tay | Liên quan DDU |

## 02. Số điện thoại

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DFM-0201 | Số Việt Nam các dạng | Ô số điện thoại | 1. Nhập `0912345678`, `+84912345678`, `84912345678` | Nhận và chuẩn hoá về một dạng (đúng thiết kế) | P1 | Mọi | Tay, BIST | |
| DFM-0202 | Có khoảng trắng, gạch, chấm | Ô số điện thoại | 1. Nhập `091 234 5678`, `091-234-5678`, `091.234.5678` | Nhận và bỏ ký tự phân cách (đúng thiết kế) | P2 | Mọi | Tay | |
| DFM-0203 | Sai độ dài, sai đầu số | Ô số điện thoại | 1. Nhập quá ngắn / dài / đầu số không có | Báo sai | P1 | Mọi | Tay, BIST | |
| DFM-0204 | Số nước ngoài (nếu hỗ trợ) | Ô có chọn mã nước | 1. Chọn mã nước 2. Nhập số | Nhận theo quy tắc nước đó | P3 | Mọi | Tay | |

## 03. Mật khẩu

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DFM-0301 | Mật khẩu đủ điều kiện | Quy tắc mật khẩu mạnh | 1. Nhập mật khẩu đủ mọi điều kiện | Được nhận | P1 | Mọi | Tay, BIST | |
| DFM-0302 | Thiếu từng điều kiện | Quy tắc mật khẩu mạnh | 1. Thử thiếu lần lượt: độ dài, chữ hoa, số, ký tự đặc biệt | Báo đúng điều kiện còn thiếu | P1 | Mọi | Tay, BIST | |
| DFM-0303 | Mật khẩu có khoảng trắng, ký tự Unicode | Quy tắc mật khẩu mạnh | 1. Nhập có khoảng trắng, chữ có dấu, emoji | Đúng thiết kế (nhận / từ chối rõ); đã nhận thì đăng nhập lại được | P2 | Mọi | Tay | |
| DFM-0304 | Chỉ báo độ mạnh | Ô có chỉ báo độ mạnh | 1. Gõ dần | Chỉ báo đổi đúng theo độ mạnh | P3 | Mọi | Tay | |

## 04. Tiền, số

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DFM-0401 | Tiền hiện đúng định dạng | Màn có số tiền | 1. Xem số tiền lớn, nhỏ, 0 | Phân cách nghìn, đơn vị, số lẻ đúng thiết kế và ngôn ngữ | P1 | Mọi | Tay | Liên quan UTX-0501 |
| DFM-0402 | Nhập tiền có dấu phân cách | Ô tiền chỉ nhận số nguyên (vd. VND) | 1. Gõ / dán `1.000.000`, `1,000,000`, `1000000` | Cả ba đều hiểu là một triệu; ô hiện lại với dấu phân cách của ngôn ngữ đang dùng | P1 | Mọi | Tay | Liên quan CLC |
| DFM-0403 | Làm tròn tiền | Phép tính ra số lẻ (chia, phần trăm) | 1. Tạo phép tính | Làm tròn đúng quy tắc nghiệp vụ, tổng khớp | P1 | Mọi | Tay | Liên quan DCV |
| DFM-0404 | Phần trăm, số thập phân | Ô phần trăm / thập phân | 1. Nhập | Đúng dấu thập phân theo ngôn ngữ, đúng số chữ số | P2 | Mọi | Tay | |

## 05. URL, mã định danh

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| DFM-0501 | URL có / không giao thức | Ô URL / nội dung có link | 1. Nhập `vd.vn`, `https://vd.vn/a?b=1` | Nhận dạng đúng, link mở được | P2 | Mọi | Tay | |
| DFM-0502 | URL có tiếng Việt, ký tự lạ | Ô URL / nội dung có link | 1. Nhập URL có dấu, khoảng trắng | Mã hoá đúng, mở đúng trang | P3 | Mọi | Tay | |
| DFM-0503 | Mã OTP, PIN | Ô OTP / PIN | 1. Nhập đúng số chữ số 2. Nhập thiếu / có chữ | Đủ thì nhận (tự gửi nếu thiết kế); thiếu / sai thì chặn | P1 | Mọi | Tay | Liên quan SAU |
| DFM-0504 | Mã định danh (CCCD, mã số thuế, biển số) | Ô mã có quy tắc | 1. Nhập đúng dạng 2. Sai độ dài / sai ký tự | Đúng thì nhận; sai thì báo; số 0 đầu không bị mất | P2 | Mọi | Tay | Liên quan DCV |
