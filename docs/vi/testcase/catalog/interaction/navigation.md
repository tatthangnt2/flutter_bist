# Điều hướng (Navigation)

[English](../../../../testcase/catalog/interaction/navigation.md) · *Tiếng Việt*

Khía cạnh: Tương tác (I) · Mã: INV · Liên quan: IHW (nút Back cứng), ISG (cử chỉ hệ thống), IRP (mở màn lặp), FPU (mở từ thông báo), RRS (khôi phục trạng thái), SAZ (quyền)
Kiểm di chuyển giữa các màn: Back, chuyển tab, mở / đóng màn, deep link, link chia sẻ, điều hướng trên web (URL, nút lùi / tiến của trình duyệt).

Cột "Ưu tiên": P0 (chặn phát hành), P1 (quan trọng), P2 (nên có), P3 (hiếm gặp).
Cột "Nền tảng": Mọi, Android, iOS, Web, hoặc kèm phiên bản.
Cột "Cách kiểm": Tay, Tay-máy thật, Widget, BIST, Công cụ, Cần chuyên gia.

## Cụm

| Cụm | Tình huống |
|---|---|
| 01 | Back |
| 02 | Chuyển tab |
| 03 | Mở, đóng màn |
| 04 | Deep link, thông báo, link chia sẻ |
| 05 | Điều hướng trên web |
| 06 | Back, rời màn khi đang làm dở |

## 01. Back

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| INV-0101 | Nút quay lại trên màn về màn trước | Đang ở màn con | 1. Bấm nút quay lại trên màn | Về đúng màn trước, đúng trạng thái | P0 | Mọi | Tay, BIST | |
| INV-0102 | Back hệ thống về màn trước | Đang ở màn con | 1. Nút / cử chỉ Back của Android 2. Vuốt cạnh trái của iOS | Về đúng màn trước, đúng trạng thái; không thoát app khi chưa ở màn gốc | P0 | Android, iOS | Tay | Android Core app quality; liên quan ISG |
| INV-0103 | Back ở màn gốc | Đang ở màn chính | 1. Nhấn Back (Android) | Thoát app / về màn chính của máy / hỏi thoát, đúng thiết kế; không về màn đăng nhập | P1 | Android | Tay | |
| INV-0104 | Back đóng lớp trên cùng trước | Dialog / sheet / menu / bàn phím đang mở | 1. Nhấn Back | Chỉ đóng lớp trên cùng (chi tiết UDG-0203, IKB-0201) | P1 | Android, Web | Tay | |
| INV-0105 | Back khi có thay đổi chưa lưu | Đang sửa dở | 1. Nhấn Back | Hỏi bỏ / lưu nháp / tiếp tục, đúng thiết kế | P1 | Mọi | Tay | Liên quan IKB-0306 |
| INV-0106 | Back sau khi đăng xuất / hoàn tất luồng | Vừa đăng xuất / vừa đặt hàng xong | 1. Nhấn Back | Không quay về màn cần đăng nhập / màn đã gửi xong | P1 | Mọi | Tay | Liên quan SSS |
| INV-0107 | Nút Back hoạt động ở mọi màn | Các màn có nút quay lại | 1. Mở từng màn, bấm nút quay lại | Ở mọi màn, nút quay lại nhìn thấy được, không bị che và đưa về màn trước | P1 | Mọi | Tay | |
| INV-0108 | Back dự đoán xem trước đúng màn | Android 14+, bật Back dự đoán | 1. Vuốt Back chậm, chưa thả | Xem trước đúng màn sẽ về; huỷ được | P3 | Android 14+ | Tay-máy thật | |

## 02. Chuyển tab

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| INV-0201 | Chuyển tab đúng màn | Thanh tab dưới / trên | 1. Chạm từng tab | Mở đúng màn, tab sáng đúng | P0 | Mọi | Tay, BIST | |
| INV-0202 | Mỗi tab giữ trạng thái riêng | Đã đi sâu trong tab A | 1. Sang tab B 2. Về tab A | Tab A ở đúng màn, đúng vị trí cũ (đúng thiết kế) | P2 | Mọi | Tay | Liên quan ISC-0402 |
| INV-0203 | Chạm lại tab đang chọn | Đang ở màn con / đã cuộn trong tab | 1. Chạm lại tab đó | Về màn gốc của tab / cuộn về đầu, đúng thiết kế | P3 | Mọi | Tay | Liên quan ISC-0403 |
| INV-0204 | Back sau khi chuyển tab | Đã chuyển từ tab A sang B | 1. Nhấn Back (Android) 2. Nhấn Back lần nữa | Về tab A (tab đầu); nhấn Back lần nữa mới thoát app | P2 | Android | Tay | |

## 03. Mở, đóng màn

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| INV-0301 | Mở màn từ mọi lối vào | Màn có nhiều lối vào (menu, nút, danh sách) | 1. Mở từ từng lối | Tới đúng màn, đúng dữ liệu; Back về đúng chỗ đã mở | P1 | Mọi | Tay | Liên quan FIN |
| INV-0303 | Đóng màn sau khi lưu | Màn sửa | 1. Lưu | Về màn trước, dữ liệu trên màn trước cập nhật | P1 | Mọi | Tay | Liên quan FUP |
| INV-0304 | Chồng nhiều màn sâu | Mở liên tiếp nhiều màn (hồ sơ → bài → hồ sơ → …) | 1. Đi sâu 10 màn 2. Back về hết | Back đúng thứ tự, không lỗi, không chậm dần | P2 | Mọi | Tay | Liên quan PME |
| INV-0305 | Màn không có quyền | Mở màn cần quyền khi không có quyền | 1. Mở | Chặn / mời đăng nhập, đúng thiết kế | P1 | Mọi | Tay | Liên quan SAZ |

## 04. Deep link, thông báo, link chia sẻ

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| INV-0401 | Deep link khi app đang tắt | App tắt hẳn | 1. Mở link | App mở thẳng tới đúng màn; Back về màn chính của app, không thoát ra ngoài | P1 | Mọi | Tay-máy thật | Liên quan RIN |
| INV-0402 | Deep link khi app ở nền | App ở nền | 1. Mở link | Tới đúng màn | P1 | Mọi | Tay-máy thật | |
| INV-0403 | Deep link khi chưa đăng nhập | Chưa đăng nhập | 1. Mở link màn cần đăng nhập | Đăng nhập xong thì tới đúng màn của link | P2 | Mọi | Tay | |
| INV-0404 | Link tới nội dung đã xoá hoặc không có quyền xem | Link tới bản ghi đã xoá / không có quyền | 1. Mở link | Thông báo rõ, không màn trắng | P2 | Mọi | Tay | Liên quan FDT |
| INV-0405 | Link khi chưa cài app | Máy chưa cài app | 1. Mở link | Mở web / store, đúng thiết kế | P3 | Android, iOS | Tay-máy thật | Liên quan FSH |

## 05. Điều hướng trên web

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| INV-0501 | URL đúng màn | Web | 1. Chuyển qua các màn 2. Chép URL, mở ở tab mới | URL đổi theo màn; mở URL đó ở tab mới tới đúng màn | P1 | Web | Tay | |
| INV-0502 | Nút lùi / tiến của trình duyệt | Web, đã qua vài màn | 1. Bấm lùi 2. Bấm tiến | Đi đúng thứ tự như Back của app | P1 | Web | Tay | |
| INV-0503 | Tải lại trang giữ màn | Web, đang ở màn con | 1. Tải lại trang | Ở lại đúng màn (theo URL), không về màn chính | P2 | Web | Tay | Liên quan RRS |
| INV-0504 | Mở link trong tab mới | Web | 1. Nhấp chuột giữa / Ctrl+nhấp vào link | Mở tab mới đúng màn (đúng thiết kế) | P3 | Web | Tay | Liên quan IPT |

## 06. Back, rời màn khi đang làm dở

**Quy tắc chung:** Back về màn trước ngay, không hỏi.

**Ngoại lệ:** có thay đổi chưa lưu thì hỏi (INV-0105); đang có lớp mở, đang chọn nhiều mục, đang tìm trong màn, đang ở bước giữa của luồng nhiều bước thì Back lùi một nấc ngay trong màn đó, chưa rời màn.

| Mã | Tên | Điều kiện trước | Bước | Kết quả mong đợi | Ưu tiên | Nền tảng | Cách kiểm | Ghi chú |
|---|---|---|---|---|---|---|---|---|
| INV-0601 | Back khi đang chọn nhiều mục | Danh sách đang ở chế độ chọn nhiều | 1. Nhấn Back | Thoát chế độ chọn, vẫn ở màn đó; nhấn lần nữa mới về màn trước | P1 | Mọi | Tay, Widget | Ngoại lệ; liên quan ILP-0103 |
| INV-0602 | Back khi đang tìm trong màn | Ô tìm mở ngay trong màn danh sách, đã có từ khoá | 1. Nhấn Back (bàn phím đã ẩn) | Đóng tìm kiếm, danh sách về đầy đủ, vẫn ở màn đó | P2 | Mọi | Tay | Ngoại lệ; liên quan FSE-0303 |
| INV-0603 | Back ở giữa luồng nhiều bước | Đang ở bước 3, đã nhập bước 1, 2, 3 | 1. Nhấn Back 2. Đi tiếp lại | Lùi một bước, không thoát cả luồng; dữ liệu các bước đã nhập còn | P1 | Mọi | Tay | Ngoại lệ; liên quan FCA-0101 |
| INV-0604 | Back khi xem trang web trong app | Màn trang web trong app, đã đi qua vài trang | 1. Nhấn Back của hệ thống | Lùi trang web trước, hết trang mới đóng màn; nút ✕ thì đóng màn ngay | P2 | Android, iOS | Tay | Ngoại lệ; liên quan INU-0402 |
| INV-0605 | Mọi lối rời màn đều hỏi khi chưa lưu | Đang sửa dở | 1. Rời lần lượt bằng nút quay lại, Back hệ thống, vuốt cạnh, đổi tab, chạm thông báo, đóng tab trình duyệt | Lối nào cũng hỏi trước khi bỏ, hoặc mở lại thì còn bản nháp đủ dữ liệu; không lối nào làm mất dữ liệu | P1 | Mọi | Tay | Mọi biến thể; liên quan INV-0105, RRS-0302 |
| INV-0606 | Không còn gì chưa lưu thì Back không hỏi | Màn sửa | 1. Sửa rồi trả về đúng giá trị cũ, nhấn Back 2. Sửa, lưu xong, nhấn Back | Cả hai lần về màn trước ngay, không hỏi | P2 | Mọi | Tay, Widget | Giáp ngoại lệ; liên quan FCR-0302 |
| INV-0607 | Chọn Lưu lúc rời màn mà lưu lỗi | Đang sửa dở, mất mạng hoặc máy chủ lỗi | 1. Nhấn Back 2. Chọn Lưu | Ở lại màn, báo lỗi, dữ liệu còn; không rời màn như đã lưu xong | P1 | Mọi | Tay | Lặp, chậm, lỗi; liên quan DST-0104 |
