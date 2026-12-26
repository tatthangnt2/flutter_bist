# Tìm kiếm (Search)

[English](../../../../testcase/catalog/function/search.md) · *Tiếng Việt*

Khía cạnh: Chức năng (F) · Mã: FSE · Liên quan: DUC-0103 (có / không dấu), IRP-0303 (gõ nhanh), UEM-0201 (không thấy), FFL (lọc), SAZ (kết quả theo quyền)
Kiểm tìm kiếm: đúng kết quả, không thấy, chữ có dấu / hoa thường / ký tự đặc biệt, tìm một phần, nhiều tiêu chí, lịch sử tìm. Gợi ý khi gõ ở IIP-0704.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Kết quả tìm |
| 02 | Từ khoá đặc biệt |
| 03 | Lịch sử, xoá từ khoá, quay lại kết quả |

## 01. Kết quả tìm

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FSE-0101 | Tìm đúng từ khoá có kết quả | Dữ liệu có bản ghi khớp | 1. Tìm | Đủ bản ghi khớp, không có bản ghi không khớp | P0 | Mọi | Tay, BIST | |
| FSE-0103 | Tìm một phần từ | Dữ liệu "Nguyễn Văn An" | 1. Tìm "Văn", "an" | Đúng thiết kế (thường tìm được) | P2 | Mọi | Tay, BIST | |
| FSE-0104 | Tìm theo nhiều trường / tiêu chí | Màn tìm có nhiều ô | 1. Kết hợp tiêu chí | Kết quả thoả mọi tiêu chí | P1 | Mọi | Tay, BIST | |
| FSE-0105 | Kết quả theo quyền | Dữ liệu riêng tư / bị chặn khớp từ khoá | 1. Tìm | Không hiện mục không được thấy | P0 | Mọi | Tay | Liên quan SAZ |
| FSE-0106 | Hành động trong kết quả đúng | Kết quả có nút (theo dõi, thêm) | 1. Tìm chính mình | Không có hành động với chính mình (như FDT-0103) | P2 | Mọi | Tay | |

## 02. Từ khoá đặc biệt

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FSE-0202 | Khoảng trắng thừa | Từ khoá có khoảng trắng đầu, cuối, giữa | 1. Tìm | Kết quả như không có khoảng trắng thừa | P2 | Mọi | Tay, BIST | |
| FSE-0203 | Ký tự đặc biệt | Từ khoá có %, _, ', ", <, emoji | 1. Tìm | Không lỗi; tìm theo nghĩa chữ (không bị hiểu là ký tự đại diện) | P1 | Mọi | Tay | Liên quan SIV |
| FSE-0204 | Từ khoá rất dài / chỉ khoảng trắng | Ô tìm | 1. Tìm chuỗi rất dài 2. Chỉ khoảng trắng | Không lỗi; chỉ khoảng trắng thì không tìm / báo nhập từ khoá | P2 | Mọi | Tay | |

## 03. Lịch sử, xoá từ khoá, quay lại kết quả

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| FSE-0301 | Lưu từ khoá gần đây | Chức năng có lịch sử tìm | 1. Tìm vài từ khoá (theo mọi kiểu tìm) | Từ khoá được lưu, mới nhất ở trên, không trùng | P2 | Mọi | Tay | |
| FSE-0302 | Xoá lịch sử tìm | Có lịch sử | 1. Xoá từng mục / xoá hết | Xoá đúng | P3 | Mọi | Tay | |
| FSE-0303 | Xoá từ khoá về danh sách ban đầu | Đang có kết quả | 1. Xoá từ khoá (✕) | Về danh sách ban đầu / lịch sử, không hiện kết quả cũ | P2 | Mọi | Tay | |
| FSE-0305 | Bàn phím ô tìm | Ô tìm | 1. Nhấn phím Tìm 2. Cuộn kết quả | Phím Return là "Tìm"; bàn phím hạ khi cuộn kết quả (đúng thiết kế) | P2 | Android, iOS | Tay | Liên quan IKB |
| FSE-0306 | Mở một kết quả rồi quay lại | Đã tìm ra nhiều kết quả | 1. Mở một kết quả 2. Quay lại | Từ khoá, kết quả, chỗ đang xem còn nguyên | P1 | Mọi | Tay, Widget | Liên quan ISC-0401, FFL-0202 |
