# Thao tác nhanh, lặp, chồng nhau (Rapid repeat)

[English](../../../../testcase/catalog/interaction/rapid_repeat.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: IRP · Liên quan: ITA (chạm), IDB (chạm hai lần), DDU (trùng lặp), INV (điều hướng), ULD (đang tải), RRP (lặp nhiều lần)
Kiểm thao tác lặp hoặc chồng nhau trong vài giây: bấm nhiều lần, bấm hai nút gần như cùng lúc, bấm khi việc trước chưa xong. Lặp nhiều lần để tìm lỗi tích luỹ để ở RRP.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Bấm một nút nhiều lần nhanh |
| 02 | Bấm nhiều nút gần như cùng lúc |
| 03 | Thao tác khi việc trước chưa xong |
| 04 | Bật / tắt nhanh |

## 01. Bấm một nút nhiều lần nhanh

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IRP-0101 | Bấm Lưu / Gửi nhiều lần nhanh | Biểu mẫu hợp lệ | 1. Bấm Lưu / Gửi 3–5 lần liên tiếp thật nhanh | Chỉ một yêu cầu, một bản ghi được tạo; một thông báo kết quả | P0 | Mọi | Tay, Widget | Liên quan DDU |
| IRP-0102 | Bấm nút mở màn hai lần | Nút / mục mở màn khác | 1. Chạm nhanh hai lần | Chỉ mở một màn; Back một lần về màn cũ | P1 | Mọi | Tay, Widget | Liên quan INV |
| IRP-0103 | Bấm nút mở dialog hai lần | Nút mở dialog / sheet | 1. Chạm nhanh hai lần | Chỉ một dialog / sheet | P1 | Mọi | Tay | Liên quan UDG |
| IRP-0104 | Bấm nút thích / theo dõi liên tục | Nút đổi trạng thái gọi máy chủ | 1. Bấm nhanh 5 lần | Trạng thái cuối trên màn khớp với máy chủ sau khi tải lại; bộ đếm không sai | P1 | Mọi | Tay | Liên quan DIT |
| IRP-0105 | Bấm thanh toán / thao tác tốn tiền nhiều lần | Nút thanh toán, gửi SMS, mua | 1. Bấm nhanh nhiều lần | Chỉ một giao dịch | P0 | Mọi | Tay | Liên quan SAB |
| IRP-0106 | Nút cần bấm lặp nhận đủ mọi lần | Nút tăng giảm số lượng, bộ đếm, tua 10 giây, xoá lùi | 1. Bấm 10 lần thật nhanh | Giá trị đổi đúng 10 bước; không lần nào bị bỏ vì chống bấm lặp | P1 | Mọi | Tay, Widget | Ngoại lệ; liên quan ILP-0205 |
| IRP-0107 | Nút dùng lại được sau khi lỗi | Nút bị khoá trong lúc xử lý; máy chủ lỗi hoặc mất mạng | 1. Bấm, chờ báo lỗi 2. Có mạng, bấm lại | Nút mở khoá sau khi lỗi; lần sau chạy và thành công | P1 | Mọi | Tay, Widget | Lặp, chậm, lỗi; liên quan IRP-0301, RER-0201 |
| IRP-0108 | Bấm nút quay lại nhanh nhiều lần | Đang ở màn con ngay trên màn gốc | 1. Bấm nút quay lại trên màn 3 lần thật nhanh | Dừng ở màn gốc; không ra màn đen, màn trắng | P1 | Android, iOS | Tay, Widget | Lặp, chậm, lỗi; liên quan INV-0103 |

## 02. Bấm nhiều nút gần như cùng lúc

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IRP-0201 | Bấm hai nút điều hướng khác nhau liền nhau | Màn có hai nút mở hai màn khác nhau | 1. Bấm nút A rồi nút B thật nhanh | Chỉ một màn mở (thường là màn đầu), không chồng hai màn | P2 | Mọi | Tay | |
| IRP-0202 | Bấm Lưu rồi Back ngay | Biểu mẫu đang sửa | 1. Bấm Lưu 2. Bấm Back ngay | Lưu xong một lần, dữ liệu mới còn khi mở lại; lưu lỗi thì có báo | P1 | Mọi | Tay | |
| IRP-0203 | Bấm Lưu và Xoá gần như cùng lúc | Bản ghi có cả Lưu và Xoá | 1. Bấm Lưu 2. Bấm Xoá ngay | Chỉ một thao tác được thực hiện, kết quả nhất quán | P3 | Mọi | Tay | Liên quan DIT |
| IRP-0204 | Cùng một việc gọi bằng hai cách gần như cùng lúc | Biểu mẫu gửi được bằng cả nút và phím Enter | 1. Nhấn Enter rồi bấm nút Gửi ngay | Chỉ gửi một lần | P2 | Mọi | Tay | Mọi biến thể; liên quan IRP-0101 |

## 03. Thao tác khi việc trước chưa xong

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IRP-0301 | Nút bị chặn khi đang xử lý | Hành động gọi máy chủ mất vài giây | 1. Bấm 2. Quan sát nút trong lúc chờ | Nút chuyển trạng thái đang xử lý / vô hiệu; bấm thêm không có tác dụng | P1 | Mọi | Tay, Widget | Liên quan ULD, UST |
| IRP-0302 | Đổi bộ lọc liên tục khi đang tải | Danh sách có bộ lọc | 1. Đổi bộ lọc A, B, C thật nhanh | Kết quả cuối là của bộ lọc C; không hiện kết quả lẫn | P1 | Mọi | Tay | Liên quan FFL |
| IRP-0303 | Gõ tìm kiếm nhanh | Ô tìm kiếm tìm theo từng chữ | 1. Gõ nhanh một từ dài | Kết quả cuối khớp với từ cuối; không nhảy về kết quả cũ | P1 | Mọi | Tay | Liên quan FSE |
| IRP-0304 | Chuyển tab liên tục khi tab đang tải | Các tab tải dữ liệu riêng | 1. Chạm qua lại các tab thật nhanh | Mỗi tab hiện đúng dữ liệu của nó; không lỗi | P2 | Mọi | Tay | |
| IRP-0305 | Đóng màn khi việc gọi máy chủ chưa xong | Đã bấm một thao tác đang chờ | 1. Back ngay | Không lỗi khi kết quả về sau; thông báo kết quả (nếu có) không hiện ở màn sai | P1 | Mọi | Tay, Widget | |

## 04. Bật / tắt nhanh

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| IRP-0401 | Bật / tắt công tắc liên tục | Công tắc lưu lên máy chủ | 1. Chạm nhanh 5 lần | Trạng thái lưu trên máy chủ đúng như trạng thái hiện sau lần chạm cuối | P2 | Mọi | Tay | Liên quan IIP-0601 |
| IRP-0402 | Phát / tạm dừng liên tục | Trình phát âm thanh / video | 1. Bấm phát / tạm dừng nhanh nhiều lần | Trạng thái cuối đúng; không phát hai luồng chồng nhau | P1 | Mọi | Tay | Liên quan RAU |
| IRP-0403 | Mở / đóng menu, sheet liên tục | Nút mở menu / sheet | 1. Mở rồi đóng nhanh nhiều lần | Không kẹt lớp phủ, không còn sheet mờ trên màn | P2 | Mọi | Tay | |
