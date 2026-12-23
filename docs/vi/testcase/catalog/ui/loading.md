# Đang tải, tiến trình (Loading)

[English](../../../../testcase/catalog/ui/loading.md) · *Tiếng Việt*

Khía cạnh: Giao diện (U) · Mã: ULD · Liên quan: UST (trạng thái), UEM (trống), UER (lỗi), IRP (thao tác lặp), PLD (tốc độ tải), RNW (mạng)
Kiểm cách app cho người dùng biết đang tải, đang xử lý: dấu hiệu tải, khung giữ chỗ, tiến trình, chặn thao tác lặp, tải lâu, tải xong.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

Mẹo: dùng mạng chậm (giới hạn băng thông trong tuỳ chọn nhà phát triển, công cụ của trình duyệt) để thấy rõ trạng thái đang tải.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Dấu hiệu đang tải |
| 02 | Khung giữ chỗ, tải từng phần |
| 03 | Tiến trình có phần trăm |
| 04 | Tải lâu, tải lỗi, huỷ |
| 05 | Tải xong |

## 01. Dấu hiệu đang tải

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ULD-0101 | Có dấu hiệu khi tải lâu hơn khoảng 1 giây | Mạng chậm | 1. Mở màn / bấm thao tác gọi máy chủ | Hiện dấu hiệu đang tải (vòng quay, thanh, khung giữ chỗ) | P1 | Mọi | Tay | |
| ULD-0102 | Không nhấp nháy dấu hiệu khi tải nhanh | Mạng nhanh | 1. Mở màn | Việc xong dưới khoảng 1 giây thì không hiện vòng quay | P3 | Mọi | Tay | |
| ULD-0103 | Dấu hiệu đúng chỗ | Chỉ một phần màn đang tải | 1. Tải lại một phần (vd. bình luận) | Dấu hiệu ở đúng phần đang tải, phần còn lại dùng được | P2 | Mọi | Tay | |
| ULD-0104 | Trình đọc màn hình báo đang tải | Bật VoiceOver / TalkBack | 1. Kích hoạt thao tác tải | Trình đọc đọc trạng thái đang tải / đã tải xong | P2 | Android, iOS | Tay-máy thật | WCAG 4.1.3; liên quan UAC |

## 02. Khung giữ chỗ, tải từng phần

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ULD-0201 | Khung giữ chỗ đúng bố cục thật | Màn dùng khung giữ chỗ (skeleton) | 1. Mở màn khi mạng chậm 2. Chờ tải xong | Bố cục không nhảy khi dữ liệu thật thay khung | P2 | Mọi | Tay | Web Vitals CLS; liên quan ULY |
| ULD-0202 | Ảnh tải dần có chỗ giữ chỗ | Ảnh tải từ mạng | 1. Mở màn có nhiều ảnh khi mạng chậm | Mỗi ảnh có nền / ảnh mờ giữ chỗ đúng tỉ lệ, không làm nhảy bố cục | P2 | Mọi | Tay | Liên quan UIC |
| ULD-0203 | Hiện dữ liệu đã lưu trước khi làm mới | Đã mở màn trước đó (có dữ liệu lưu) | 1. Mở lại màn khi mạng chậm | Thấy ngay dữ liệu cũ, kèm dấu hiệu đang làm mới (đúng thiết kế) | P2 | Mọi | Tay | Liên quan DCH |
| ULD-0204 | Tải thêm hiện ở cuối danh sách | Danh sách nhiều trang | 1. Cuộn tới cuối | Dấu hiệu tải ở cuối, không che nội dung, không chặn cuộn | P2 | Mọi | Tay | Liên quan ISC-0503 |

## 03. Tiến trình có phần trăm

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ULD-0301 | Tiến trình tải tệp lên | Tải lên tệp lớn | 1. Chọn tệp, gửi | Hiện phần trăm / thanh tiến trình tăng dần đúng thực tế; không đứng ở 99 % quá lâu | P1 | Mọi | Tay | Liên quan RCN |
| ULD-0302 | Tiến trình tải xuống | Tải xuống tệp lớn | 1. Bấm tải | Hiện tiến trình; xong thì báo, mở được tệp | P2 | Mọi | Tay | |
| ULD-0303 | Nhiều tiến trình cùng lúc | Tải lên nhiều tệp, trong đó một tệp sẽ lỗi khi tải (vd. quá dung lượng máy chủ nhận) | 1. Chọn nhiều tệp 2. Chờ tải xong | Biết việc nào còn chạy, việc nào lỗi | P2 | Mọi | Tay | |
| ULD-0304 | Tiến trình nhiều bước | Thao tác nhiều bước (nén, tải lên, xử lý) | 1. Gửi | Hiện bước đang làm (đúng thiết kế); người dùng biết còn chờ gì | P3 | Mọi | Tay | |

## 04. Tải lâu, tải lỗi, huỷ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ULD-0401 | Tải quá lâu có thông báo, thử lại | Mạng rất chậm / máy chủ không trả lời | 1. Mở màn, chờ | Sau một khoảng (thiết kế) hiện thông báo quá lâu và nút thử lại; không quay mãi | P1 | Mọi | Tay | Liên quan RER |
| ULD-0402 | Tải lỗi thì dấu hiệu tắt | Mất mạng giữa lúc tải | 1. Tắt mạng khi đang tải | Dấu hiệu tải tắt, hiện lỗi có thử lại (liên quan UER) | P1 | Mọi | Tay | Liên quan RNW |
| ULD-0403 | Thoát được khi đang tải | Đang tải toàn màn | 1. Bấm Back / đóng | Thoát được, không bị khoá màn | P1 | Mọi | Tay | |
| ULD-0404 | Huỷ tác vụ dài | Tác vụ dài có nút huỷ | 1. Bấm huỷ | Dừng tác vụ, dấu hiệu tắt, báo đã huỷ | P2 | Mọi | Tay | Liên quan RCN |

## 05. Tải xong

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| ULD-0501 | Không còn dấu hiệu sau khi xong | Thao tác có dấu hiệu tải | 1. Chạy thao tác, chờ tải xong | Mọi dấu hiệu tải biến mất, kể cả lớp phủ mờ | P1 | Mọi | Tay | |
| ULD-0502 | Thông báo xong không hiện lại | Đã có thông báo "đang đăng / đã đăng" | 1. Rời màn 2. Quay lại | Thông báo đang xử lý không còn, không hiện lại | P2 | Mọi | Tay | Liên quan UFB |
| ULD-0503 | Trạng thái trống / lỗi sau khi xong đúng | Tải xong không có dữ liệu / bị lỗi | 1. Tải | Hiện đúng trạng thái trống (UEM) hoặc lỗi (UER), không để màn trắng | P1 | Mọi | Tay | |
