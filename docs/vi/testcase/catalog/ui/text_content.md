# Nội dung chữ (Text content)

[English](../../../../testcase/catalog/ui/text_content.md) · *Tiếng Việt*

Khía cạnh: Giao diện (U) · Mã: UTX · Liên quan: UTY (kiểu chữ), DUC (Unicode), DFM (định dạng), CLC (ngôn ngữ), UAC (khả năng tiếp cận)
Kiểm chữ hiển thị: đúng nội dung, chính tả, nhất quán; chữ dài, chữ rỗng, chữ chưa dịch; số, ngày, tiền đúng định dạng.

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Đúng nội dung, chính tả, nhất quán |
| 02 | Chữ dài: xuống dòng, cắt, tràn |
| 03 | Chữ rỗng, chữ chưa có |
| 04 | Chữ theo ngôn ngữ |
| 05 | Số, ngày, đơn vị trong chữ |

## 01. Đúng nội dung, chính tả, nhất quán

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UTX-0101 | Chữ đúng bản thiết kế, tài liệu | Có bản thiết kế / tài liệu nội dung | 1. So chữ trên màn với thiết kế | Đúng từng chữ (tiêu đề, nhãn, nút, gợi ý) | P1 | Mọi | Tay | |
| UTX-0102 | Đúng chính tả, dấu câu | Màn có chữ | 1. Đọc toàn bộ chữ | Không sai chính tả, dấu câu, viết hoa; không thừa khoảng trắng | P2 | Mọi | Tay | |
| UTX-0103 | Từ ngữ nhất quán giữa các màn | Cùng khái niệm xuất hiện nhiều màn | 1. So tên gọi ở các màn | Cùng một khái niệm dùng cùng một từ (vd. luôn "Xoá", không lẫn "Gỡ") | P2 | Mọi | Tay | |
| UTX-0104 | Nhãn nút nói rõ việc | Nút hành động | 1. Đọc nhãn nút | Nhãn là động từ rõ việc (Lưu, Gửi), không mơ hồ (OK cho hành động huỷ) | P2 | Mọi | Tay | |
| UTX-0105 | Ngôn ngữ người dùng, không lộ chữ kỹ thuật | Màn có thông báo, nhãn | 1. Đọc chữ, kể cả thông báo lỗi | Không có mã lỗi thô, tên biến, chữ "null", "undefined", khoá dịch | P1 | Mọi | Tay | Liên quan UER |

## 02. Chữ dài: xuống dòng, cắt, tràn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UTX-0201 | Chữ dài xuống dòng hoặc cắt "…" | Dữ liệu chữ rất dài (tên, tiêu đề) | 1. Xem ở danh sách, chi tiết, nút | Không tràn khung, không đẩy vỡ bố cục; nội dung đầy đủ xem được ở màn chi tiết | P1 | Mọi | Tay, Widget | Liên quan ULY |
| UTX-0202 | Một từ rất dài không cách | Chuỗi dài không có khoảng trắng (URL, mã) | 1. Xem chuỗi | Cắt hoặc ngắt dòng hợp lý, không tràn ra ngoài | P2 | Mọi | Tay | |
| UTX-0203 | Nhãn nút dài | Nhãn nút dài (ngôn ngữ khác, chữ phóng to) | 1. Xem nút | Nút giãn / xuống dòng đúng thiết kế, chữ không bị cắt mất nghĩa | P1 | Mọi | Tay | Liên quan CLC, UAC |
| UTX-0204 | Xem đầy đủ chữ bị cắt | Chữ bị cắt "…" | 1. Tìm cách xem đủ (chạm, "Xem thêm", tooltip) | Có cách xem đủ khi chữ quan trọng (đúng thiết kế) | P3 | Mọi | Tay | |
| UTX-0205 | Chữ không chồng lên nhau | Hai khối chữ cạnh nhau | 1. Dùng dữ liệu dài cho cả hai | Không chồng; chữ có dấu tiếng Việt không bị cắt đầu / chân | P1 | Mọi | Tay | Liên quan UTY |

## 03. Chữ rỗng, chữ chưa có

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UTX-0301 | Trường rỗng không để lại khoảng trống lạ | Dữ liệu thiếu trường không bắt buộc | 1. Xem bản ghi thiếu trường | Ẩn dòng đó, hoặc hiện "Chưa có", đúng thiết kế; không để nhãn trơ trọi, không có "null"; dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm" | P1 | Mọi | Tay | Liên quan DNL |
| UTX-0302 | Chữ giữ chỗ (placeholder) đúng | Ô nhập trống | 1. Xem ô | Chữ gợi ý đúng, đủ tương phản, không bị nhầm là giá trị | P2 | Mọi | Tay | |
| UTX-0303 | Số 0, danh sách 0 mục | Bộ đếm lần lượt bằng 0, 1, 2 | 1. Xem bộ đếm ở từng giá trị | Bằng 0 thì hiện "0" hoặc ẩn, đúng thiết kế; số ít / số nhiều đúng (1 bình luận, 2 bình luận); dự án chưa ghi lựa chọn thì kết quả là "chưa kiểm" | P2 | Mọi | Tay | |

## 04. Chữ theo ngôn ngữ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UTX-0401 | Không còn chữ chưa dịch | App nhiều ngôn ngữ | 1. Đổi sang từng ngôn ngữ 2. Duyệt các màn | Mọi chữ đúng ngôn ngữ đang chọn; không lẫn ngôn ngữ khác, không lộ khoá dịch | P1 | Mọi | Tay, Widget | Liên quan CLC |
| UTX-0402 | Chữ từ máy chủ đúng ngôn ngữ | Thông báo, nội dung lấy từ máy chủ | 1. Đổi ngôn ngữ 2. Gây thông báo / lỗi từ máy chủ | Chữ theo ngôn ngữ người dùng (đúng thiết kế) | P2 | Mọi | Tay | |
| UTX-0403 | Chữ dịch dài không vỡ bố cục | Ngôn ngữ có chữ dài | 1. Đổi ngôn ngữ 2. Xem các màn chính | Không tràn, không cắt mất nghĩa, không đẩy vỡ bố cục | P1 | Mọi | Tay | |

## 05. Số, ngày, đơn vị trong chữ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| UTX-0501 | Số, tiền đúng định dạng | Màn có số lớn, tiền | 1. Xem số | Dấu phân cách nghìn và đơn vị tiền đều đúng định dạng của ngôn ngữ | P1 | Mọi | Tay | Liên quan DFM, CLC |
| UTX-0502 | Số rút gọn | Số rất lớn (lượt xem, thích) | 1. Xem số | Rút gọn đúng (1,2 N, 3,4 Tr) theo thiết kế, làm tròn đúng | P2 | Mọi | Tay | |
| UTX-0503 | Ngày giờ đúng định dạng, đúng múi giờ | Màn có ngày giờ | 1. Xem ngày giờ | Định dạng đúng ngôn ngữ, giờ theo múi giờ của máy; thời gian tương đối ("5 phút trước") đúng và cập nhật | P1 | Mọi | Tay | Liên quan DTZ |
