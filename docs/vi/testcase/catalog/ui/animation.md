# Hiệu ứng chuyển động (Animation)

Khía cạnh: Giao diện (U) · Mã: UAN · Liên quan: UAC-06 (giảm chuyển động, nhấp nháy), PSM (mượt), PCP (CPU), ITA-0504 (chạm khi đang hiệu ứng)
Kiểm hiệu ứng chuyển màn, mở / đóng lớp, hiệu ứng trang trí: đúng hướng, mượt, không nhấp nháy, dừng khi rời màn, tôn trọng giảm chuyển động.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Chuyển màn, mở lớp |
| 02 | Hiệu ứng trang trí, lặp |
| 03 | Giảm chuyển động |

## 01. Chuyển màn, mở lớp

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UAN-0101 | Chuyển màn đúng hướng, đúng kiểu | Mở màn con / quay lại / mở modal | 1. Thực hiện | Đúng chuẩn nền tảng / thiết kế (trượt ngang, trượt lên) | P3 | Mọi | Tay | |
| UAN-0102 | Hiệu ứng mượt | Mở màn con / quay lại / mở modal | 1. Thực hiện trên máy tầm trung | Không giật rõ, không khựng lần đầu | P2 | Mọi | Tay-máy thật | Liên quan PSM |
| UAN-0103 | Hiệu ứng không làm chậm thao tác | Mở màn con / quay lại / mở modal | 1. Thao tác liên tục | Thời lượng hiệu ứng ngắn (thường dưới 400 ms), không chặn thao tác tiếp | P3 | Mọi | Tay | |

## 02. Hiệu ứng trang trí, lặp

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UAN-0201 | Không nhấp nháy, nháy nguy hiểm | Màn có ánh sáng, hiệu ứng đổi màu | 1. Quan sát lâu | Không nhấp nháy ngoài ý muốn; không quá 3 lần mỗi giây | P1 | Mọi | Tay | WCAG 2.3.1 |
| UAN-0202 | Hiệu ứng lặp dừng khi rời màn | Màn có hiệu ứng lặp (đang tải, lá bay, sóng nhạc) | 1. Rời màn / xuống nền | Hiệu ứng dừng (không tốn CPU, pin) | P2 | Mọi | Tay, Công cụ | Liên quan PCP, PBT |
| UAN-0203 | Hiệu ứng phản hồi hiện mỗi lần | Hiệu ứng khi thao tác (tim, lá bay) | 1. Thao tác liên tục | Mỗi lần đều có hiệu ứng, không mất, không chồng lỗi | P3 | Mọi | Tay | |
| UAN-0204 | Hiệu ứng không hiện trước khi bắt đầu | Hiệu ứng gắn với trạng thái (khoá ghi âm) | 1. Mở màn | Hiệu ứng chỉ hiện đúng lúc trạng thái bắt đầu | P2 | Mọi | Tay | |

## 03. Giảm chuyển động

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UAN-0302 | Tắt hiệu ứng không làm mất thông tin | Bật giảm chuyển động / tắt hiệu ứng (Android) | 1. Dùng chức năng có hiệu ứng mang nghĩa (đếm ngược, tiến trình) | Vẫn thấy thông tin (dạng tĩnh) | P3 | Mọi | Tay | |
